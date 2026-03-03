import uuid
from datetime import date, datetime, time, timezone

from sqlalchemy import select, func, and_, desc
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.blood_pressure import BloodPressureRecord


def evaluate_bp_level(systolic: int, diastolic: int) -> str:
    if systolic < 90 or diastolic < 60:
        return "偏低"
    elif systolic < 120 and diastolic < 80:
        return "正常"
    elif systolic < 140 and diastolic < 90:
        return "正常偏高"
    else:
        return "高血压"


def get_recommendation(level: str) -> str:
    recommendations = {
        "正常": "您的血压控制得很好，继续保持！",
        "正常偏高": "血压稍微有点偏高，注意休息和饮食哦",
        "高血压": "血压有些高，建议及时咨询医生",
        "偏低": "血压偏低，如有不适请及时就医",
    }
    return recommendations.get(level, "请定期监测血压")


async def create_record(
    db: AsyncSession,
    user_id: uuid.UUID,
    systolic: int,
    diastolic: int,
    heart_rate: int,
    measured_at: datetime,
    notes: str | None = None,
) -> BloodPressureRecord:
    if systolic <= diastolic:
        raise ValueError("收缩压应大于舒张压")

    record = BloodPressureRecord(
        user_id=user_id,
        systolic=systolic,
        diastolic=diastolic,
        heart_rate=heart_rate,
        measured_at=measured_at,
        notes=notes,
    )
    db.add(record)
    await db.flush()
    return record


async def get_records(
    db: AsyncSession,
    user_id: uuid.UUID,
    start_date: date | None = None,
    end_date: date | None = None,
    page: int = 1,
    page_size: int = 20,
) -> tuple[list[BloodPressureRecord], int]:
    conditions = [
        BloodPressureRecord.user_id == user_id,
        BloodPressureRecord.is_deleted == False,
    ]

    if start_date:
        conditions.append(BloodPressureRecord.measured_at >= datetime.combine(start_date, time.min, tzinfo=timezone.utc))
    if end_date:
        conditions.append(BloodPressureRecord.measured_at <= datetime.combine(end_date, time.max, tzinfo=timezone.utc))

    count_query = select(func.count()).select_from(BloodPressureRecord).where(and_(*conditions))
    total = (await db.execute(count_query)).scalar() or 0

    query = (
        select(BloodPressureRecord)
        .where(and_(*conditions))
        .order_by(desc(BloodPressureRecord.measured_at))
        .offset((page - 1) * page_size)
        .limit(page_size)
    )
    result = await db.execute(query)
    records = list(result.scalars().all())

    return records, total


async def get_record_by_id(db: AsyncSession, record_id: uuid.UUID, user_id: uuid.UUID) -> BloodPressureRecord | None:
    result = await db.execute(
        select(BloodPressureRecord).where(
            and_(
                BloodPressureRecord.id == record_id,
                BloodPressureRecord.user_id == user_id,
                BloodPressureRecord.is_deleted == False,
            )
        )
    )
    return result.scalar_one_or_none()


async def delete_record(db: AsyncSession, record_id: uuid.UUID, user_id: uuid.UUID) -> bool:
    record = await get_record_by_id(db, record_id, user_id)
    if not record:
        return False
    record.is_deleted = True
    await db.flush()
    return True


async def get_stats(
    db: AsyncSession,
    user_id: uuid.UUID,
    start_date: date,
    end_date: date,
) -> dict:
    conditions = [
        BloodPressureRecord.user_id == user_id,
        BloodPressureRecord.is_deleted == False,
        BloodPressureRecord.measured_at >= datetime.combine(start_date, time.min, tzinfo=timezone.utc),
        BloodPressureRecord.measured_at <= datetime.combine(end_date, time.max, tzinfo=timezone.utc),
    ]

    query = select(
        func.count().label("total"),
        func.avg(BloodPressureRecord.systolic).label("avg_systolic"),
        func.avg(BloodPressureRecord.diastolic).label("avg_diastolic"),
        func.avg(BloodPressureRecord.heart_rate).label("avg_heart_rate"),
        func.max(BloodPressureRecord.systolic).label("max_systolic"),
        func.min(BloodPressureRecord.systolic).label("min_systolic"),
        func.max(BloodPressureRecord.diastolic).label("max_diastolic"),
        func.min(BloodPressureRecord.diastolic).label("min_diastolic"),
        func.max(BloodPressureRecord.heart_rate).label("max_heart_rate"),
        func.min(BloodPressureRecord.heart_rate).label("min_heart_rate"),
    ).where(and_(*conditions))

    result = (await db.execute(query)).one()

    if result.total == 0:
        return {
            "period_start": start_date,
            "period_end": end_date,
            "total_records": 0,
            "avg_systolic": 0,
            "avg_diastolic": 0,
            "avg_heart_rate": 0,
            "max_systolic": 0,
            "min_systolic": 0,
            "max_diastolic": 0,
            "min_diastolic": 0,
            "max_heart_rate": 0,
            "min_heart_rate": 0,
            "trend": "无数据",
            "recommendation": "开始记录血压吧！",
        }

    avg_sys = round(float(result.avg_systolic), 1)
    avg_dia = round(float(result.avg_diastolic), 1)
    level = evaluate_bp_level(int(avg_sys), int(avg_dia))

    # Simple trend: compare first half vs second half
    mid_date = start_date + (end_date - start_date) / 2
    first_half = await db.execute(
        select(func.avg(BloodPressureRecord.systolic)).where(
            and_(*conditions, BloodPressureRecord.measured_at < datetime.combine(mid_date, time.min, tzinfo=timezone.utc))
        )
    )
    second_half = await db.execute(
        select(func.avg(BloodPressureRecord.systolic)).where(
            and_(*conditions, BloodPressureRecord.measured_at >= datetime.combine(mid_date, time.min, tzinfo=timezone.utc))
        )
    )
    first_avg = first_half.scalar()
    second_avg = second_half.scalar()

    if first_avg and second_avg:
        diff = float(second_avg) - float(first_avg)
        if diff > 5:
            trend = "上升趋势"
        elif diff < -5:
            trend = "下降趋势"
        else:
            trend = "保持平稳"
    else:
        trend = "数据不足"

    return {
        "period_start": start_date,
        "period_end": end_date,
        "total_records": result.total,
        "avg_systolic": avg_sys,
        "avg_diastolic": avg_dia,
        "avg_heart_rate": round(float(result.avg_heart_rate), 1),
        "max_systolic": result.max_systolic,
        "min_systolic": result.min_systolic,
        "max_diastolic": result.max_diastolic,
        "min_diastolic": result.min_diastolic,
        "max_heart_rate": result.max_heart_rate,
        "min_heart_rate": result.min_heart_rate,
        "trend": trend,
        "recommendation": get_recommendation(level),
    }

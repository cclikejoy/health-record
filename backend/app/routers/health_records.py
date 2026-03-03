from datetime import date, timedelta

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.ext.asyncio import AsyncSession
from uuid import UUID

from app.database import get_db
from app.dependencies import get_current_user
from app.models.user import User
from app.schemas.blood_pressure import (
    BloodPressureCreate,
    BloodPressureUpdate,
    BloodPressureResponse,
    BloodPressureListResponse,
    BloodPressureStatsResponse,
)
from app.services.health_service import (
    create_record,
    get_records,
    get_record_by_id,
    delete_record,
    get_stats,
    evaluate_bp_level,
)

router = APIRouter(prefix="/records", tags=["血压记录"])


@router.post("", response_model=BloodPressureResponse, status_code=status.HTTP_201_CREATED)
async def create_blood_pressure_record(
    request: BloodPressureCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    try:
        record = await create_record(
            db,
            user_id=current_user.id,
            systolic=request.systolic,
            diastolic=request.diastolic,
            heart_rate=request.heart_rate,
            measured_at=request.measured_at,
            notes=request.notes,
        )
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return BloodPressureResponse(
        id=record.id,
        systolic=record.systolic,
        diastolic=record.diastolic,
        heart_rate=record.heart_rate,
        measured_at=record.measured_at,
        notes=record.notes,
        level=evaluate_bp_level(record.systolic, record.diastolic),
        created_at=record.created_at,
    )


@router.get("", response_model=BloodPressureListResponse)
async def list_records(
    start_date: date | None = Query(None, description="开始日期"),
    end_date: date | None = Query(None, description="结束日期"),
    page: int = Query(1, ge=1, description="页码"),
    page_size: int = Query(20, ge=1, le=100, description="每页条数"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    records, total = await get_records(db, current_user.id, start_date, end_date, page, page_size)

    return BloodPressureListResponse(
        records=[
            BloodPressureResponse(
                id=r.id,
                systolic=r.systolic,
                diastolic=r.diastolic,
                heart_rate=r.heart_rate,
                measured_at=r.measured_at,
                notes=r.notes,
                level=evaluate_bp_level(r.systolic, r.diastolic),
                created_at=r.created_at,
            )
            for r in records
        ],
        total=total,
        page=page,
        page_size=page_size,
    )


@router.get("/stats", response_model=BloodPressureStatsResponse)
async def get_statistics(
    days: int = Query(7, ge=1, le=365, description="统计天数"),
    start_date: date | None = Query(None, description="自定义开始日期"),
    end_date: date | None = Query(None, description="自定义结束日期"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    if not end_date:
        end_date = date.today()
    if not start_date:
        start_date = end_date - timedelta(days=days - 1)

    stats = await get_stats(db, current_user.id, start_date, end_date)
    return BloodPressureStatsResponse(**stats)


@router.get("/{record_id}", response_model=BloodPressureResponse)
async def get_record(
    record_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    record = await get_record_by_id(db, record_id, current_user.id)
    if not record:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="记录不存在")

    return BloodPressureResponse(
        id=record.id,
        systolic=record.systolic,
        diastolic=record.diastolic,
        heart_rate=record.heart_rate,
        measured_at=record.measured_at,
        notes=record.notes,
        level=evaluate_bp_level(record.systolic, record.diastolic),
        created_at=record.created_at,
    )


@router.delete("/{record_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_record(
    record_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    success = await delete_record(db, record_id, current_user.id)
    if not success:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="记录不存在")

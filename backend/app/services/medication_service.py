import uuid
from datetime import datetime

from sqlalchemy import select, and_
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.models.medication import Medication, MedicationReminder


async def create_medication(
    db: AsyncSession,
    user_id: uuid.UUID,
    name: str,
    dosage: str,
    frequency: str = "daily",
    notes: str | None = None,
    reminders: list[dict] | None = None,
) -> Medication:
    medication = Medication(
        user_id=user_id,
        name=name,
        dosage=dosage,
        frequency=frequency,
        notes=notes,
    )
    db.add(medication)
    await db.flush()

    if reminders:
        for r in reminders:
            reminder = MedicationReminder(
                medication_id=medication.id,
                reminder_time=r["reminder_time"],
                is_enabled=r.get("is_enabled", True),
            )
            db.add(reminder)
        await db.flush()

    result = await db.execute(
        select(Medication)
        .options(selectinload(Medication.reminders))
        .where(Medication.id == medication.id)
    )
    return result.scalar_one()


async def get_medications(db: AsyncSession, user_id: uuid.UUID) -> list[Medication]:
    result = await db.execute(
        select(Medication)
        .options(selectinload(Medication.reminders))
        .where(
            and_(
                Medication.user_id == user_id,
                Medication.is_deleted == False,
            )
        )
        .order_by(Medication.created_at.desc())
    )
    return list(result.scalars().all())


async def get_medication_by_id(db: AsyncSession, med_id: uuid.UUID, user_id: uuid.UUID) -> Medication | None:
    result = await db.execute(
        select(Medication)
        .options(selectinload(Medication.reminders))
        .where(
            and_(
                Medication.id == med_id,
                Medication.user_id == user_id,
                Medication.is_deleted == False,
            )
        )
    )
    return result.scalar_one_or_none()


async def update_medication(
    db: AsyncSession,
    med_id: uuid.UUID,
    user_id: uuid.UUID,
    **kwargs,
) -> Medication | None:
    medication = await get_medication_by_id(db, med_id, user_id)
    if not medication:
        return None

    for key, value in kwargs.items():
        if value is not None and hasattr(medication, key):
            setattr(medication, key, value)

    await db.flush()
    return medication


async def delete_medication(db: AsyncSession, med_id: uuid.UUID, user_id: uuid.UUID) -> bool:
    medication = await get_medication_by_id(db, med_id, user_id)
    if not medication:
        return False
    medication.is_deleted = True
    await db.flush()
    return True


async def take_medication(db: AsyncSession, reminder_id: uuid.UUID, taken_at: datetime) -> bool:
    result = await db.execute(
        select(MedicationReminder).where(MedicationReminder.id == reminder_id)
    )
    reminder = result.scalar_one_or_none()
    if not reminder:
        return False
    reminder.last_taken_at = taken_at
    await db.flush()
    return True

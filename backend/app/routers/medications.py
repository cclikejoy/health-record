from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from uuid import UUID

from app.database import get_db
from app.dependencies import get_current_user
from app.models.user import User
from app.schemas.medication import (
    MedicationCreate,
    MedicationUpdate,
    MedicationResponse,
    TakeMedicationRequest,
)
from app.services.medication_service import (
    create_medication,
    get_medications,
    get_medication_by_id,
    update_medication,
    delete_medication,
    take_medication,
)

router = APIRouter(prefix="/medications", tags=["药物管理"])


@router.post("", response_model=MedicationResponse, status_code=status.HTTP_201_CREATED)
async def create_med(
    request: MedicationCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    reminders = [r.model_dump() for r in request.reminders] if request.reminders else None
    medication = await create_medication(
        db,
        user_id=current_user.id,
        name=request.name,
        dosage=request.dosage,
        frequency=request.frequency,
        notes=request.notes,
        reminders=reminders,
    )
    return medication


@router.get("", response_model=list[MedicationResponse])
async def list_medications(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    return await get_medications(db, current_user.id)


@router.get("/{med_id}", response_model=MedicationResponse)
async def get_med(
    med_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    medication = await get_medication_by_id(db, med_id, current_user.id)
    if not medication:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="药物不存在")
    return medication


@router.put("/{med_id}", response_model=MedicationResponse)
async def update_med(
    med_id: UUID,
    request: MedicationUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    update_data = request.model_dump(exclude_unset=True)
    medication = await update_medication(db, med_id, current_user.id, **update_data)
    if not medication:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="药物不存在")
    return medication


@router.delete("/{med_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_med(
    med_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    success = await delete_medication(db, med_id, current_user.id)
    if not success:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="药物不存在")


@router.post("/take", status_code=status.HTTP_200_OK)
async def take_med(
    request: TakeMedicationRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    success = await take_medication(db, request.reminder_id, request.taken_at)
    if not success:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="提醒不存在")
    return {"message": "服药记录成功"}

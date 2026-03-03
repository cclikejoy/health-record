from datetime import datetime, time
from uuid import UUID
from pydantic import BaseModel, Field


class MedicationReminderCreate(BaseModel):
    reminder_time: time = Field(..., description="提醒时间")
    is_enabled: bool = Field(True, description="是否启用")


class MedicationReminderResponse(BaseModel):
    id: UUID
    reminder_time: time
    is_enabled: bool
    last_taken_at: datetime | None

    model_config = {"from_attributes": True}


class MedicationCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=100, description="药物名称")
    dosage: str = Field(..., min_length=1, max_length=50, description="剂量")
    frequency: str = Field("daily", description="频次：daily/alternate/weekly")
    notes: str | None = Field(None, max_length=200, description="备注")
    reminders: list[MedicationReminderCreate] = Field(default_factory=list, description="提醒时间列表")


class MedicationUpdate(BaseModel):
    name: str | None = Field(None, max_length=100)
    dosage: str | None = Field(None, max_length=50)
    frequency: str | None = None
    notes: str | None = Field(None, max_length=200)
    is_active: bool | None = None


class MedicationResponse(BaseModel):
    id: UUID
    name: str
    dosage: str
    frequency: str
    notes: str | None
    is_active: bool
    reminders: list[MedicationReminderResponse]
    created_at: datetime

    model_config = {"from_attributes": True}


class TakeMedicationRequest(BaseModel):
    reminder_id: UUID = Field(..., description="提醒ID")
    taken_at: datetime = Field(..., description="服药时间")

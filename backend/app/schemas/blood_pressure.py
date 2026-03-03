from datetime import datetime, date
from uuid import UUID
from pydantic import BaseModel, Field


class BloodPressureCreate(BaseModel):
    systolic: int = Field(..., ge=60, le=260, description="收缩压 (mmHg)")
    diastolic: int = Field(..., ge=40, le=150, description="舒张压 (mmHg)")
    heart_rate: int = Field(..., ge=30, le=200, description="心率 (次/分)")
    measured_at: datetime = Field(..., description="测量时间")
    notes: str | None = Field(None, max_length=200, description="备注")


class BloodPressureUpdate(BaseModel):
    systolic: int | None = Field(None, ge=60, le=260)
    diastolic: int | None = Field(None, ge=40, le=150)
    heart_rate: int | None = Field(None, ge=30, le=200)
    measured_at: datetime | None = None
    notes: str | None = Field(None, max_length=200)


class BloodPressureResponse(BaseModel):
    id: UUID
    systolic: int
    diastolic: int
    heart_rate: int
    measured_at: datetime
    notes: str | None
    level: str
    created_at: datetime

    model_config = {"from_attributes": True}


class BloodPressureListResponse(BaseModel):
    records: list[BloodPressureResponse]
    total: int
    page: int
    page_size: int


class BloodPressureStatsResponse(BaseModel):
    period_start: date
    period_end: date
    total_records: int
    avg_systolic: float
    avg_diastolic: float
    avg_heart_rate: float
    max_systolic: int
    min_systolic: int
    max_diastolic: int
    min_diastolic: int
    max_heart_rate: int
    min_heart_rate: int
    trend: str
    recommendation: str

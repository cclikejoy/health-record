from datetime import datetime
from uuid import UUID
from pydantic import BaseModel, Field


class UserRegisterRequest(BaseModel):
    phone: str = Field(..., min_length=11, max_length=11, pattern=r"^1[3-9]\d{9}$", description="手机号")
    password: str = Field(..., min_length=6, max_length=32, description="密码")
    nickname: str | None = Field(None, max_length=50, description="昵称")


class UserLoginRequest(BaseModel):
    phone: str = Field(..., description="手机号")
    password: str = Field(..., description="密码")


class UserProfileUpdate(BaseModel):
    nickname: str | None = Field(None, max_length=50)
    age: int | None = Field(None, ge=1, le=150)
    gender: str | None = Field(None, pattern=r"^(男|女)$")
    height: float | None = Field(None, ge=50, le=250)
    weight: float | None = Field(None, ge=20, le=300)
    diseases: str | None = Field(None, max_length=500)
    allergies: str | None = Field(None, max_length=200)


class UserProfileResponse(BaseModel):
    id: UUID
    phone: str
    nickname: str | None
    age: int | None
    gender: str | None
    height: float | None
    weight: float | None
    diseases: str | None
    allergies: str | None
    created_at: datetime

    model_config = {"from_attributes": True}


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class RefreshTokenRequest(BaseModel):
    refresh_token: str

from __future__ import annotations

from datetime import date, datetime

from pydantic import BaseModel, ConfigDict, Field


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    username: str
    email: str


class LoginRequest(BaseModel):
    username: str = Field(..., min_length=2, max_length=80)
    password: str = Field(..., min_length=4, max_length=128)


class RegisterRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=80)
    username: str = Field(..., min_length=2, max_length=80)
    email: str = Field(..., min_length=5, max_length=180)
    password: str = Field(..., min_length=6, max_length=128)


class AuthResponse(BaseModel):
    access_token: str
    token_type: str
    user: UserOut


class VenueOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    location: str
    sport: str
    price_per_hour: float


class SlotOut(BaseModel):
    slot_id: int
    start_hour: int
    end_hour: int
    label: str
    status: str
    booking_id: int | None = None
    booked_by_user_id: int | None = None


class BookingCreate(BaseModel):
    venue_id: int = Field(..., gt=0)
    slot_id: int = Field(..., gt=0)
    booking_date: date


class BookingOut(BaseModel):
    id: int
    user_id: int
    venue_id: int
    venue_name: str
    slot_id: int
    slot_label: str
    booking_date: date
    created_at: datetime

from __future__ import annotations

from datetime import date
from typing import Annotated

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from app.api.dependencies import get_current_user, get_current_user_id
from app.database import get_db
from app.models import Venue
from app.schemas import (
    AuthResponse,
    BookingCreate,
    BookingOut,
    LoginRequest,
    RegisterRequest,
    SlotOut,
    UserOut,
    VenueOut,
)
from app.services.auth_service import login_user, register_user
from app.services.booking_service import (
    cancel_booking,
    create_booking,
    list_slots_for_date,
    list_user_bookings,
)

router = APIRouter()


@router.get("/health")
def health_check() -> dict[str, str]:
    return {"status": "ok"}


@router.post("/auth/register", response_model=AuthResponse, status_code=status.HTTP_201_CREATED)
def register(payload: RegisterRequest, db: Session = Depends(get_db)) -> AuthResponse:
    return register_user(
        db=db,
        name=payload.name,
        username=payload.username,
        email=payload.email,
        password=payload.password,
    )


@router.post("/auth/login", response_model=AuthResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> AuthResponse:
    return login_user(
        db=db,
        username=payload.username,
        password=payload.password,
    )


@router.get("/auth/me", response_model=UserOut)
def me(current_user: UserOut = Depends(get_current_user)) -> UserOut:
    return current_user


@router.post("/auth/logout")
def logout(current_user: UserOut = Depends(get_current_user)) -> dict[str, str]:
    _ = current_user
    return {"message": "Logged out successfully."}


@router.get("/venues", response_model=list[VenueOut])
def get_venues(
    current_user: UserOut = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[Venue]:
    _ = current_user
    return db.query(Venue).order_by(Venue.id).all()


@router.get("/venues/{venue_id}/slots", response_model=list[SlotOut])
def get_slots(
    venue_id: int,
    date_filter: Annotated[date, Query(alias="date")],
    current_user: UserOut = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[SlotOut]:
    _ = current_user
    return list_slots_for_date(db=db, venue_id=venue_id, date_filter=date_filter)


@router.post("/bookings", response_model=BookingOut, status_code=status.HTTP_201_CREATED)
def create_booking_route(
    payload: BookingCreate,
    user_id: int = Depends(get_current_user_id),
    db: Session = Depends(get_db),
) -> BookingOut:
    return create_booking(db=db, user_id=user_id, payload=payload)


@router.get("/users/{user_id}/bookings", response_model=list[BookingOut])
def get_user_bookings(
    user_id: int,
    current_user_id: int = Depends(get_current_user_id),
    db: Session = Depends(get_db),
) -> list[BookingOut]:
    return list_user_bookings(db=db, user_id=user_id, current_user_id=current_user_id)


@router.delete("/bookings/{booking_id}", status_code=status.HTTP_204_NO_CONTENT)
def cancel_booking_route(
    booking_id: int,
    user_id: int = Depends(get_current_user_id),
    db: Session = Depends(get_db),
) -> Response:
    cancel_booking(db=db, booking_id=booking_id, user_id=user_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)

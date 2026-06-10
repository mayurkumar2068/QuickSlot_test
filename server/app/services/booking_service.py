from __future__ import annotations

from datetime import date

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload

from app.models import Booking, User, Venue, VenueSlot
from app.schemas import BookingCreate, BookingOut, SlotOut


def slot_label(start_hour: int, end_hour: int) -> str:
    def to_12h(hour: int) -> str:
        suffix = "AM" if hour < 12 else "PM"
        mapped = hour if 1 <= hour <= 12 else (hour - 12 if hour > 12 else 12)
        return f"{mapped}:00 {suffix}"

    return f"{to_12h(start_hour)} - {to_12h(end_hour)}"


def ensure_user_exists(db: Session, user_id: int) -> None:
    user = db.get(User, user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid user.",
        )


def list_slots_for_date(db: Session, venue_id: int, date_filter: date) -> list[SlotOut]:
    venue = db.get(Venue, venue_id)
    if not venue:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Venue not found.",
        )

    slots = db.scalars(
        select(VenueSlot).where(VenueSlot.venue_id == venue_id).order_by(VenueSlot.start_hour),
    ).all()

    bookings = db.scalars(
        select(Booking).where(
            Booking.venue_id == venue_id,
            Booking.booking_date == date_filter,
        ),
    ).all()
    booked_by_slot_id = {booking.slot_id: booking for booking in bookings}

    return [
        SlotOut(
            slot_id=slot.id,
            start_hour=slot.start_hour,
            end_hour=slot.end_hour,
            label=slot_label(slot.start_hour, slot.end_hour),
            status="booked" if slot.id in booked_by_slot_id else "available",
            booking_id=booked_by_slot_id.get(slot.id).id if slot.id in booked_by_slot_id else None,
            booked_by_user_id=booked_by_slot_id.get(slot.id).user_id if slot.id in booked_by_slot_id else None,
        )
        for slot in slots
    ]


def create_booking(db: Session, user_id: int, payload: BookingCreate) -> BookingOut:
    ensure_user_exists(db, user_id)

    venue = db.get(Venue, payload.venue_id)
    if not venue:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Venue not found.",
        )

    slot = db.get(VenueSlot, payload.slot_id)
    if not slot or slot.venue_id != payload.venue_id:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="Invalid slot for this venue.",
        )

    booking = Booking(
        user_id=user_id,
        venue_id=payload.venue_id,
        slot_id=payload.slot_id,
        booking_date=payload.booking_date,
    )
    db.add(booking)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Slot already booked for this date.",
        ) from None

    db.refresh(booking)
    return BookingOut(
        id=booking.id,
        user_id=booking.user_id,
        venue_id=booking.venue_id,
        venue_name=venue.name,
        slot_id=booking.slot_id,
        slot_label=slot_label(slot.start_hour, slot.end_hour),
        booking_date=booking.booking_date,
        created_at=booking.created_at,
    )


def list_user_bookings(db: Session, user_id: int, current_user_id: int) -> list[BookingOut]:
    ensure_user_exists(db, current_user_id)
    if current_user_id != user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You can only view your own bookings.",
        )

    bookings = db.scalars(
        select(Booking)
        .where(Booking.user_id == user_id)
        .options(joinedload(Booking.venue), joinedload(Booking.slot))
        .order_by(Booking.booking_date.desc(), Booking.created_at.desc()),
    ).all()

    return [
        BookingOut(
            id=booking.id,
            user_id=booking.user_id,
            venue_id=booking.venue_id,
            venue_name=booking.venue.name,
            slot_id=booking.slot_id,
            slot_label=slot_label(booking.slot.start_hour, booking.slot.end_hour),
            booking_date=booking.booking_date,
            created_at=booking.created_at,
        )
        for booking in bookings
    ]


def cancel_booking(db: Session, booking_id: int, user_id: int) -> None:
    ensure_user_exists(db, user_id)
    booking = db.get(Booking, booking_id)
    if not booking:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Booking not found.",
        )
    if booking.user_id != user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You can cancel only your own booking.",
        )

    db.delete(booking)
    db.commit()

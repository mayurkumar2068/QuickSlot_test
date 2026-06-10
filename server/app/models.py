from __future__ import annotations

from datetime import date, datetime

from sqlalchemy import Date, DateTime, Float, ForeignKey, Integer, String, UniqueConstraint, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(80), nullable=False)

    bookings: Mapped[list["Booking"]] = relationship(back_populates="user")
    auth_account: Mapped["AuthAccount | None"] = relationship(
        back_populates="user",
        uselist=False,
    )


class AuthAccount(Base):
    __tablename__ = "auth_accounts"
    __table_args__ = (
        UniqueConstraint("username", name="uq_auth_username"),
        UniqueConstraint("email", name="uq_auth_email"),
        UniqueConstraint("user_id", name="uq_auth_user_id"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), nullable=False)
    username: Mapped[str] = mapped_column(String(80), nullable=False)
    email: Mapped[str] = mapped_column(String(180), nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime,
        nullable=False,
        server_default=func.now(),
    )

    user: Mapped[User] = relationship(back_populates="auth_account")


class Venue(Base):
    __tablename__ = "venues"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    location: Mapped[str] = mapped_column(String(180), nullable=False)
    sport: Mapped[str] = mapped_column(String(60), nullable=False)
    price_per_hour: Mapped[float] = mapped_column(Float, nullable=False)

    slots: Mapped[list["VenueSlot"]] = relationship(back_populates="venue")
    bookings: Mapped[list["Booking"]] = relationship(back_populates="venue")


class VenueSlot(Base):
    __tablename__ = "venue_slots"
    __table_args__ = (
        UniqueConstraint("venue_id", "start_hour", name="uq_venue_start_hour"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    venue_id: Mapped[int] = mapped_column(ForeignKey("venues.id"), nullable=False)
    start_hour: Mapped[int] = mapped_column(Integer, nullable=False)
    end_hour: Mapped[int] = mapped_column(Integer, nullable=False)

    venue: Mapped[Venue] = relationship(back_populates="slots")
    bookings: Mapped[list["Booking"]] = relationship(back_populates="slot")


class Booking(Base):
    __tablename__ = "bookings"
    __table_args__ = (
        UniqueConstraint("venue_id", "slot_id", "booking_date", name="uq_booking_slot_per_day"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), nullable=False)
    venue_id: Mapped[int] = mapped_column(ForeignKey("venues.id"), nullable=False)
    slot_id: Mapped[int] = mapped_column(ForeignKey("venue_slots.id"), nullable=False)
    booking_date: Mapped[date] = mapped_column(Date, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime,
        nullable=False,
        server_default=func.now(),
    )

    user: Mapped[User] = relationship(back_populates="bookings")
    venue: Mapped[Venue] = relationship(back_populates="bookings")
    slot: Mapped[VenueSlot] = relationship(back_populates="bookings")

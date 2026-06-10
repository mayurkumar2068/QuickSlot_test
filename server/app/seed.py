from __future__ import annotations

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models import AuthAccount, User, Venue, VenueSlot
from app.services.auth_service import hash_password

SEED_USERS = [
    {
        "name": "Aarav",
        "username": "aarav",
        "email": "aarav@quickslot.dev",
        "password": "aarav@123",
    },
    {
        "name": "Diya",
        "username": "diya",
        "email": "diya@quickslot.dev",
        "password": "diya@123",
    },
    {
        "name": "Rohan",
        "username": "rohan",
        "email": "rohan@quickslot.dev",
        "password": "rohan@123",
    },
]

SEED_VENUES = [
    {
        "name": "Neon Arena Badminton",
        "location": "Koramangala, Bengaluru",
        "sport": "Badminton",
        "price_per_hour": 599.0,
    },
    {
        "name": "SkyKick Turf",
        "location": "HSR Layout, Bengaluru",
        "sport": "Football",
        "price_per_hour": 1499.0,
    },
    {
        "name": "Quantum Court",
        "location": "Indiranagar, Bengaluru",
        "sport": "Pickleball",
        "price_per_hour": 899.0,
    },
]


def seed_data(db: Session) -> None:
    for user_data in SEED_USERS:
        existing_account = db.scalar(
            select(AuthAccount).where(AuthAccount.username == user_data["username"]),
        )
        if existing_account:
            continue

        existing_user = db.scalar(
            select(User).where(func.lower(User.name) == user_data["name"].lower()),
        )
        if not existing_user:
            existing_user = User(name=user_data["name"])
            db.add(existing_user)
            db.flush()

        db.add(
            AuthAccount(
                user_id=existing_user.id,
                username=user_data["username"],
                email=user_data["email"],
                password_hash=hash_password(user_data["password"]),
            ),
        )

    existing_venue = db.execute(select(Venue.id)).first()
    if not existing_venue:
        venues = [Venue(**venue_data) for venue_data in SEED_VENUES]
        db.add_all(venues)
        db.flush()

        venue_slots: list[VenueSlot] = []
        for venue in venues:
            for start_hour in range(6, 22):
                venue_slots.append(
                    VenueSlot(
                        venue_id=venue.id,
                        start_hour=start_hour,
                        end_hour=start_hour + 1,
                    )
                )
        db.add_all(venue_slots)

    db.commit()

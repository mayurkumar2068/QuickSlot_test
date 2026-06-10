from __future__ import annotations

import base64
from datetime import UTC, datetime, timedelta
import hashlib
import hmac
import secrets

from fastapi import HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

import jwt

from app.config import get_settings
from app.models import AuthAccount, User
from app.schemas import AuthResponse, UserOut

settings = get_settings()

_PBKDF2_ITERATIONS = 150000

def hash_password(plain_password: str) -> str:
    salt = secrets.token_bytes(16)
    derived_key = hashlib.pbkdf2_hmac(
        "sha256",
        plain_password.encode("utf-8"),
        salt,
        _PBKDF2_ITERATIONS,
    )
    encoded_salt = base64.b64encode(salt).decode("utf-8")
    encoded_hash = base64.b64encode(derived_key).decode("utf-8")
    return f"pbkdf2_sha256${_PBKDF2_ITERATIONS}${encoded_salt}${encoded_hash}"


def verify_password(plain_password: str, password_hash: str) -> bool:
    try:
        algorithm, iterations_raw, encoded_salt, encoded_hash = password_hash.split("$", 3)
        if algorithm != "pbkdf2_sha256":
            return False
        iterations = int(iterations_raw)
        salt = base64.b64decode(encoded_salt.encode("utf-8"))
        stored_hash = base64.b64decode(encoded_hash.encode("utf-8"))
    except (TypeError, ValueError):
        return False

    derived_key = hashlib.pbkdf2_hmac(
        "sha256",
        plain_password.encode("utf-8"),
        salt,
        iterations,
    )
    return hmac.compare_digest(derived_key, stored_hash)


def create_access_token(user_id: int, username: str) -> str:
    expire_at = datetime.now(UTC) + timedelta(minutes=settings.jwt_exp_minutes)
    payload = {
        "sub": str(user_id),
        "username": username,
        "exp": expire_at,
    }
    return jwt.encode(
        payload,
        settings.jwt_secret_key,
        algorithm=settings.jwt_algorithm,
    )


def parse_token(token: str) -> int:
    try:
        payload = jwt.decode(
            token,
            settings.jwt_secret_key,
            algorithms=[settings.jwt_algorithm],
        )
        user_id = int(payload["sub"])
    except (ValueError, KeyError, jwt.InvalidTokenError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token.",
        ) from None
    return user_id


def _to_user_out(user: User, account: AuthAccount) -> UserOut:
    return UserOut(
        id=user.id,
        name=user.name,
        username=account.username,
        email=account.email,
    )


def register_user(
    db: Session,
    *,
    name: str,
    username: str,
    email: str,
    password: str,
) -> AuthResponse:
    normalized_username = username.strip().lower()
    normalized_email = email.strip().lower()

    existing_username = db.scalar(
        select(AuthAccount).where(func.lower(AuthAccount.username) == normalized_username),
    )
    if existing_username:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Username already exists.",
        )

    existing_email = db.scalar(
        select(AuthAccount).where(func.lower(AuthAccount.email) == normalized_email),
    )
    if existing_email:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email already exists.",
        )

    user = User(name=name.strip())
    db.add(user)
    db.flush()

    account = AuthAccount(
        user_id=user.id,
        username=normalized_username,
        email=normalized_email,
        password_hash=hash_password(password),
    )
    db.add(account)
    db.commit()
    db.refresh(user)
    db.refresh(account)

    token = create_access_token(user_id=user.id, username=account.username)
    return AuthResponse(
        access_token=token,
        token_type="Bearer",
        user=_to_user_out(user, account),
    )


def login_user(db: Session, username: str, password: str) -> AuthResponse:
    normalized_username = username.strip().lower()
    account = db.scalar(
        select(AuthAccount).where(func.lower(AuthAccount.username) == normalized_username),
    )
    if not account:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid username or password.",
        )
    if not verify_password(password, account.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid username or password.",
        )

    user = db.get(User, account.user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid account state.",
        )

    token = create_access_token(user_id=user.id, username=account.username)
    return AuthResponse(
        access_token=token,
        token_type="Bearer",
        user=_to_user_out(user, account),
    )


def get_user_from_id(db: Session, user_id: int) -> UserOut:
    user = db.get(User, user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid user.",
        )
    account = db.scalar(
        select(AuthAccount).where(AuthAccount.user_id == user.id),
    )
    if not account:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid user account.",
        )
    return _to_user_out(user, account)

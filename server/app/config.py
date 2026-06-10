from __future__ import annotations

from functools import lru_cache

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    app_name: str = "QuickSlot API"
    app_version: str = "1.0.0"
    app_env: str = "development"
    log_level: str = "INFO"
    database_url: str = (
        "sqlite+pysqlite:///./quickslot_dev.db"
    )
    cors_origins: str = "*"
    host: str = "0.0.0.0"
    port: int = 8000
    jwt_secret_key: str = "change-me-in-production"
    jwt_algorithm: str = "HS256"
    jwt_exp_minutes: int = 120

    @field_validator("database_url")
    @classmethod
    def validate_database_url(cls, value: str) -> str:
        if not value:
            return "sqlite+pysqlite:///./quickslot_dev.db"
        return value

    @property
    def is_production(self) -> bool:
        return self.app_env.lower() == "production"

    @property
    def database_url_fallback(self) -> str:
        return "sqlite+pysqlite:///./quickslot_dev.db"

    @property
    def cors_origins_list(self) -> list[str]:
        if not self.cors_origins:
            return ["*"]
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()

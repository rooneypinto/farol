"""Runtime configuration read from environment variables."""

from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path

SERVICE_ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class Settings:
    database_path: Path
    cors_origins: tuple[str, ...] = ("*",)
    briefing_window_hours: int = 72
    retention_days: int = 30

    @classmethod
    def from_env(cls) -> Settings:
        default_db = SERVICE_ROOT / "data" / "farol.db"
        database_path = Path(os.getenv("FAROL_DB_PATH", str(default_db))).expanduser()
        origins = tuple(
            origin.strip()
            for origin in os.getenv("FAROL_CORS_ORIGINS", "*").split(",")
            if origin.strip()
        ) or ("*",)
        window = int(os.getenv("FAROL_BRIEFING_WINDOW_HOURS", "72"))
        return cls(
            database_path=database_path,
            cors_origins=origins,
            briefing_window_hours=max(1, window),
        )

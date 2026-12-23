from __future__ import annotations

from pathlib import Path

import pytest

from farol_api.config import Settings
from farol_api.db import Database

FIXTURES = Path(__file__).parent / "fixtures"


@pytest.fixture
def fixture_bytes():
    def read(name: str) -> bytes:
        return (FIXTURES / name).read_bytes()

    return read


@pytest.fixture
def database(tmp_path: Path) -> Database:
    db = Database(tmp_path / "farol-test.db")
    db.initialize()
    return db


@pytest.fixture
def settings(tmp_path: Path) -> Settings:
    return Settings(database_path=tmp_path / "api-test.db", cors_origins=("*",))

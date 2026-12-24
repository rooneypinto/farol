"""Pydantic response models. JSON uses camelCase to match the Flutter client."""

from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

RiskLevel = Literal["low", "uncertain", "high", "unassessed"]
FactCheckStatus = Literal["verified", "unverified", "disputed", "opinion"]


class APIModel(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)


class SourceOut(APIModel):
    id: str
    name: str
    domain: str
    country_code: str
    language: str
    homepage: str
    default_topics: list[str]
    reputation: int | None = None
    license_notes: str


class EvidenceOut(APIModel):
    label: str
    detail: str
    url: str | None = None


class VerificationOut(APIModel):
    risk: RiskLevel
    status: FactCheckStatus
    summary: str
    evidence: list[EvidenceOut]
    checked_at: datetime
    corroborating_sources: int
    fact_check_url: str | None = None


class StoryOut(APIModel):
    id: str
    title: str
    summary: str
    url: str
    source: SourceOut
    published_at: datetime
    topics: list[str]
    reading_minutes: int
    is_opinion: bool = False
    verification: VerificationOut


class BriefingOut(APIModel):
    generated_at: datetime
    is_demo: bool = False
    stories: list[StoryOut]


class HealthOut(APIModel):
    status: str
    stories: int


class SourceHealthOut(APIModel):
    source_id: str
    name: str
    last_fetched_at: datetime | None = None
    last_status: str
    last_error: str | None = None
    last_items: int = 0
    last_new: int = 0

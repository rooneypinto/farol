"""FastAPI application factory for the Farol reference API."""

from __future__ import annotations

from typing import Literal

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from . import __version__
from .briefing import get_briefing, get_story, list_sources, source_health
from .config import Settings
from .db import Database
from .schemas import (
    BriefingOut,
    HealthOut,
    SourceHealthOut,
    SourceOut,
    StoryOut,
)

LanguageCode = Literal["pt", "en", "fr", "es", "de", "lb"]
LANGUAGE_PATTERN = "^(pt|en|fr|es|de|lb)$"


def _split_csv(value: str | None) -> set[str]:
    if not value:
        return set()
    return {part.strip() for part in value.split(",") if part.strip()}


def create_app(settings: Settings | None = None) -> FastAPI:
    resolved = settings or Settings.from_env()
    db = Database(resolved.database_path)
    db.initialize()

    app = FastAPI(
        title="Farol API",
        version=__version__,
        description=(
            "Reference ingestion and briefing API for Farol. "
            "M1: real RSS stories, deduplication, ranking and honest "
            "'unassessed' trust metadata. No fake-news verdicts yet."
        ),
    )
    app.state.db = db
    app.state.settings = resolved

    origins = ["*"] if resolved.cors_origins == ("*",) else list(resolved.cors_origins)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins,
        allow_credentials=False,
        allow_methods=["GET"],
        allow_headers=["*"],
    )

    @app.get("/healthz", response_model=HealthOut, tags=["system"])
    def healthz() -> HealthOut:
        return HealthOut(status="ok", stories=db.story_count())

    @app.get("/v1/briefings/today", response_model=BriefingOut, tags=["briefing"])
    def today(
        topics: str | None = Query(
            default=None, description="Comma-separated topics, e.g. Economia,Tecnologia"
        ),
        exclude_sources: str | None = Query(
            default=None,
            alias="excludeSources",
            description="Comma-separated source ids to exclude",
        ),
        limit: int = Query(default=20, ge=1, le=100),
        language: str = Query(
            default="pt",
            pattern=LANGUAGE_PATTERN,
            description="Briefing language: pt, en, fr, es, de or lb (default pt).",
        ),
    ) -> BriefingOut:
        return get_briefing(
            db,
            topics=_split_csv(topics),
            exclude_sources=_split_csv(exclude_sources),
            limit=limit,
            window_hours=resolved.briefing_window_hours,
            language=language,
        )

    @app.get(
        "/v1/briefings/{language}/today",
        response_model=BriefingOut,
        tags=["briefing"],
    )
    def today_by_language(
        language: LanguageCode,
        topics: str | None = Query(
            default=None, description="Comma-separated topics, e.g. Mundo,Política"
        ),
        exclude_sources: str | None = Query(
            default=None,
            alias="excludeSources",
            description="Comma-separated source ids to exclude",
        ),
        limit: int = Query(default=20, ge=1, le=100),
    ) -> BriefingOut:
        return get_briefing(
            db,
            topics=_split_csv(topics),
            exclude_sources=_split_csv(exclude_sources),
            limit=limit,
            window_hours=resolved.briefing_window_hours,
            language=language,
        )

    @app.get(
        "/v1/stories/{story_id}",
        response_model=StoryOut,
        tags=["briefing"],
        responses={404: {"description": "Story not found"}},
    )
    def story(story_id: str) -> StoryOut:
        result = get_story(db, story_id)
        if result is None:
            raise HTTPException(status_code=404, detail="Story not found")
        return result

    @app.get("/v1/sources", response_model=list[SourceOut], tags=["sources"])
    def sources(
        language: str | None = Query(
            default=None,
            pattern=LANGUAGE_PATTERN,
            description="Filter sources by language code.",
        ),
    ) -> list[SourceOut]:
        return list_sources(language)

    @app.get(
        "/v1/health/sources",
        response_model=list[SourceHealthOut],
        tags=["system"],
    )
    def source_status() -> list[SourceHealthOut]:
        return source_health(db)

    return app

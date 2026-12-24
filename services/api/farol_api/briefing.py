"""Read side: ranking, JSON shaping and trust placeholders for M1."""

from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta
from typing import Any

from .db import Database, parse_dt
from .schemas import (
    BriefingOut,
    EvidenceOut,
    SourceHealthOut,
    SourceOut,
    StoryOut,
    VerificationOut,
)
from .sources import DEFAULT_SOURCES, SOURCE_BY_ID, SourceConfig, sources_for_language

UNVERIFIED_SUMMARY = (
    "Notícia recolhida automaticamente a partir do feed público do editor. "
    "Ainda não foi avaliada pelo Farol: a fonte, o domínio e a data ficam "
    "visíveis para que possa verificar por si."
)


def source_out(source: SourceConfig) -> SourceOut:
    return SourceOut(
        id=source.id,
        name=source.name,
        domain=source.domain,
        country_code=source.country_code,
        language=source.language,
        homepage=source.homepage,
        default_topics=list(source.default_topics),
        reputation=None,
        license_notes=source.license_notes,
    )


def list_sources(language: str | None = None) -> list[SourceOut]:
    return [source_out(source) for source in sources_for_language(language)]


def _topics(row: dict[str, Any]) -> list[str]:
    raw = row.get("topics") or "[]"
    try:
        value = json.loads(raw)
    except (TypeError, json.JSONDecodeError):
        return []
    return [str(topic) for topic in value] if isinstance(value, list) else []


def _score(row: dict[str, Any], selected_topics: set[str], now: datetime) -> float:
    topics = _topics(row)
    value = min(len(set(topics) & selected_topics), 3) * 2.0
    # M1 has no trust pipeline yet; every story is explicitly "unassessed"
    # and receives a neutral risk contribution (0.0). M2 will plug calibrated
    # risk weights in here.
    corroboration = int(row.get("corroborating_sources") or 0)
    value += min(corroboration, 8) * 0.25
    published = parse_dt(row.get("published_at")) or now
    hours_old = (now - published).total_seconds() / 3600.0
    hours_old = min(max(hours_old, 0.0), 24.0)
    value += (1.0 - hours_old / 24.0) * 1.5
    return value


def rank_rows(
    rows: list[dict[str, Any]],
    *,
    topics: set[str],
    exclude_sources: set[str],
    now: datetime,
    limit: int,
    language: str | None = None,
) -> list[dict[str, Any]]:
    language_code = language.split("-")[0].lower() if language else None
    filtered: list[dict[str, Any]] = []
    for row in rows:
        if row["source_id"] in exclude_sources:
            continue
        if language_code and (
            str(row.get("language") or "").split("-")[0].lower() != language_code
        ):
            continue
        if topics and not (set(_topics(row)) & topics):
            continue
        filtered.append(row)
    filtered.sort(
        key=lambda row: (
            _score(row, topics, now),
            parse_dt(row.get("published_at")) or now,
        ),
        reverse=True,
    )
    return filtered[:limit]


def build_story(row: dict[str, Any]) -> StoryOut | None:
    source = SOURCE_BY_ID.get(row["source_id"])
    if source is None:
        return None
    published = parse_dt(row.get("published_at"))
    fetched = parse_dt(row.get("fetched_at"))
    if published is None or fetched is None:
        return None
    corroboration = int(row.get("corroborating_sources") or 0)
    evidence = [
        EvidenceOut(
            label="Fonte identificada",
            detail=f"{source.name} ({source.domain}) · {source.language}",
        ),
        EvidenceOut(
            label="Sem verificação independente",
            detail=(
                "O Farol ainda não comparou esta notícia com fact-checks nem "
                "com outras fontes. O conteúdo do artigo pertence ao editor; "
                "esta página mostra apenas o resumo do feed."
            ),
        ),
    ]
    if corroboration > 1:
        evidence.append(
            EvidenceOut(
                label=f"{corroboration} fontes distintas",
                detail=(
                    "O mesmo acontecimento foi publicado por mais do que uma "
                    "fonte. Isso mostra cobertura, mas não substitui uma "
                    "verificação."
                ),
            )
        )
    return StoryOut(
        id=row["id"],
        title=row["title"],
        summary=row["summary"],
        url=row["canonical_url"],
        source=source_out(source),
        published_at=published,
        topics=_topics(row),
        reading_minutes=int(row.get("reading_minutes") or 1),
        is_opinion=False,
        verification=VerificationOut(
            risk="unassessed",
            status="unverified",
            summary=UNVERIFIED_SUMMARY,
            evidence=evidence,
            checked_at=fetched,
            corroborating_sources=corroboration,
            fact_check_url=None,
        ),
    )


def get_briefing(
    db: Database,
    *,
    topics: set[str] | None = None,
    exclude_sources: set[str] | None = None,
    limit: int = 20,
    window_hours: int = 72,
    now: datetime | None = None,
    language: str | None = None,
) -> BriefingOut:
    reference = now or datetime.now(UTC)
    rows = db.lead_rows(reference - timedelta(hours=window_hours))
    ranked = rank_rows(
        rows,
        topics=topics or set(),
        exclude_sources=exclude_sources or set(),
        now=reference,
        limit=limit,
        language=language,
    )
    stories = [story for row in ranked if (story := build_story(row)) is not None]
    return BriefingOut(generated_at=reference, is_demo=False, stories=stories)


def get_story(db: Database, story_id: str) -> StoryOut | None:
    row = db.story_row(story_id)
    return build_story(row) if row else None


def source_health(db: Database) -> list[SourceHealthOut]:
    stored = {row["source_id"]: row for row in db.source_health_rows()}
    result: list[SourceHealthOut] = []
    for source in DEFAULT_SOURCES:
        row = stored.get(source.id)
        last_fetched = parse_dt(row.get("last_fetched_at")) if row else None
        result.append(
            SourceHealthOut(
                source_id=source.id,
                name=source.name,
                last_fetched_at=last_fetched,
                last_status=row.get("last_status") if row else "never",
                last_error=row.get("last_error") if row else None,
                last_items=int(row.get("last_items") or 0) if row else 0,
                last_new=int(row.get("last_new") or 0) if row else 0,
            )
        )
    return result

from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta

from farol_api.briefing import rank_rows
from farol_api.sources import DEFAULT_SOURCES, LANGUAGE_CODES

NOW = datetime(2026, 12, 23, 16, 0, tzinfo=UTC)


def _row(
    *,
    source_id: str,
    topics: list[str],
    published: datetime,
    corroborating: int = 0,
    language: str = "pt-PT",
) -> dict:
    return {
        "source_id": source_id,
        "topics": json.dumps(topics),
        "published_at": published.isoformat(),
        "corroborating_sources": corroborating,
        "language": language,
    }


def test_rank_filters_by_topic_and_exclusions() -> None:
    rows = [
        _row(source_id="observador", topics=["Economia"], published=NOW),
        _row(source_id="pplware", topics=["Tecnologia"], published=NOW),
    ]
    ranked = rank_rows(rows, topics={"Economia"}, exclude_sources=set(), now=NOW, limit=10)
    assert [row["source_id"] for row in ranked] == ["observador"]

    ranked = rank_rows(rows, topics=set(), exclude_sources={"observador"}, now=NOW, limit=10)
    assert [row["source_id"] for row in ranked] == ["pplware"]


def test_rank_rewards_corroboration_and_freshness() -> None:
    rows = [
        _row(
            source_id="old",
            topics=["Economia"],
            published=NOW - timedelta(hours=20),
        ),
        _row(
            source_id="corroborated",
            topics=["Economia"],
            published=NOW - timedelta(hours=1),
            corroborating=5,
        ),
        _row(
            source_id="other-topic",
            topics=["Cultura"],
            published=NOW,
            corroborating=8,
        ),
    ]
    ranked = rank_rows(rows, topics={"Economia"}, exclude_sources=set(), now=NOW, limit=10)
    assert [row["source_id"] for row in ranked] == ["corroborated", "old"]
    assert (
        rank_rows(rows, topics=set(), exclude_sources=set(), now=NOW, limit=1)[0]["source_id"]
        == "other-topic"
    )


def test_rank_filters_stories_by_language() -> None:
    rows = [
        _row(source_id="observador", topics=["Mundo"], published=NOW),
        _row(source_id="lepoint", topics=["Mundo"], published=NOW, language="fr-FR"),
        _row(source_id="bbc", topics=["Mundo"], published=NOW, language="en-GB"),
    ]
    ranked = rank_rows(
        rows,
        topics=set(),
        exclude_sources=set(),
        now=NOW,
        limit=10,
        language="fr",
    )
    assert [row["source_id"] for row in ranked] == ["lepoint"]


def test_curated_source_catalog_is_unique_and_covers_all_six_languages() -> None:
    ids = [source.id for source in DEFAULT_SOURCES]
    assert len(ids) == len(set(ids))
    assert {source.language_code for source in DEFAULT_SOURCES} == set(LANGUAGE_CODES)
    for source in DEFAULT_SOURCES:
        assert source.feed_url.startswith("https://")
        assert source.domain
        assert source.default_topics

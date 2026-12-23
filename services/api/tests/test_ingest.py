from __future__ import annotations

from datetime import UTC, datetime

import httpx

from farol_api.ingest import (
    CANONICAL_TOPICS,
    FeedItem,
    canonicalize_url,
    classify_topics,
    estimate_reading_minutes,
    ingest_all,
    parse_feed,
    store_items,
    title_similarity,
)
from farol_api.sources import SourceConfig

NOW = datetime(2026, 12, 23, 16, 0, tzinfo=UTC)


def _source(
    source_id: str = "alpha",
    feed_url: str | None = None,
    language: str = "pt-PT",
) -> SourceConfig:
    return SourceConfig(
        id=source_id,
        name=f"Fonte {source_id}",
        domain=f"{source_id}.example",
        feed_url=feed_url or f"https://{source_id}.example/feed.xml",
        language=language,
        homepage=f"https://{source_id}.example",
        default_topics=("Sociedade",),
        license_notes="Teste",
    )


def test_canonicalize_url_removes_tracking_and_normalises_host() -> None:
    assert (
        canonicalize_url("https://www.alpha.example/energia?id=7&utm_source=x#top")
        == "https://alpha.example/energia?id=7"
    )
    assert (
        canonicalize_url("https://alpha.example/path/?b=2&a=1")
        == "https://alpha.example/path?a=1&b=2"
    )
    assert canonicalize_url("javascript:alert(1)") is None
    assert canonicalize_url("") is None


def test_parse_feed_cleans_html_dedupes_and_skips_old_items(fixture_bytes) -> None:
    items = parse_feed(fixture_bytes("feed_alpha.xml"), _source("alpha"), NOW)
    assert [item.title for item in items] == [
        "Governo aprova orçamento para a energia",
        "Estudo revela nova espécie de peixe no Algarve",
    ]
    first = items[0]
    assert first.canonical_url == "https://alpha.example/energia?id=7"
    assert "<" not in first.summary
    assert "governo aprovou" in first.summary
    # The richer content:encoded excerpt is preferred over the short teaser.
    assert len(first.summary) > 400
    assert len(first.summary) <= 700
    assert "parlamento" in first.summary
    assert {"Economia", "Política"} <= set(first.topics)
    assert len(first.topics) <= 4
    assert first.published_at == datetime(2026, 12, 23, 14, 0, tzinfo=UTC)
    assert items[1].topics == ("Ciência",)
    assert all(item.reading_minutes >= 1 for item in items)


def test_parse_feed_uses_now_when_date_is_missing(fixture_bytes) -> None:
    items = parse_feed(fixture_bytes("feed_legacy.xml"), _source("legacy"), NOW)
    assert len(items) == 1
    assert items[0].published_at == NOW


def test_shared_topic_taxonomy_has_seventeen_entries() -> None:
    assert len(CANONICAL_TOPICS) == 17
    assert {
        "Inteligência Artificial",
        "Saúde Mental",
        "Música",
        "Entretenimento",
        "Jogos",
        "História",
        "LGBTQ",
    } <= set(CANONICAL_TOPICS)


def test_classification_recognises_new_topics_in_other_languages() -> None:
    english = classify_topics(
        "Artificial intelligence and machine learning reshape work",
        "A new study looks at mental health and burnout.",
        "",
        (),
        _source("english", language="en-US"),
    )
    assert "Inteligência Artificial" in english
    assert "Saúde Mental" in english

    french = classify_topics(
        "Un nouveau jeu vidéo bat des records",
        "Le jeu vidéo le plus attendu de l'année sort cette semaine.",
        "",
        (),
        _source("french", language="fr-FR"),
    )
    assert "Jogos" in french

    german = classify_topics(
        "Neue Musik und Konzerte im Sommer",
        "Die Band spielt ein Album und geht auf Tournee.",
        "",
        (),
        _source("german", language="de-DE"),
    )
    assert "Música" in german


def test_classification_ignores_late_wordpress_tags() -> None:
    source = _source("observador")
    topics = classify_topics(
        "Lisboa. Decretados serviços mínimos de higiene urbana",
        "",
        "",
        ("Greve", "Economia", "Lisboa", "País", "Sociedade", "Ambiente", "Ciência"),
        source,
    )
    assert "Economia" in topics
    assert "Sociedade" in topics
    assert "Ciência" not in topics
    assert "Ambiente" not in topics


def test_classification_falls_back_to_source_default() -> None:
    topics = classify_topics("Título sem palavras-chave", "", "", (), _source("eco"))
    assert topics == ("Sociedade",)


def test_same_title_in_different_languages_does_not_merge_clusters(database) -> None:
    pt_source = _source("alpha")
    fr_source = _source("fr-source", language="fr-FR")

    def item(language: str) -> FeedItem:
        return FeedItem(
            canonical_url=f"https://{language}.example/energy",
            title="Europe agrees clean energy deal",
            summary="Summary.",
            published_at=NOW,
            topics=("Mundo",),
            reading_minutes=2,
            language=language,
        )

    store_items(database, pt_source, [item("en-GB")], NOW)
    store_items(database, fr_source, [item("fr-FR")], NOW)
    leads = database.lead_rows(NOW)
    assert len(leads) == 2
    assert {row["language"] for row in leads} == {"en-GB", "fr-FR"}


def test_title_similarity_clusters_same_event() -> None:
    same = title_similarity(
        "Governo aprova orçamento para a energia",
        "Governo aprova Orçamento para a energia e clima",
    )
    different = title_similarity(
        "Governo aprova orçamento para a energia",
        "Novo robô doméstico chega a Portugal",
    )
    assert same > 0.62
    assert different < 0.62


def test_estimate_reading_minutes_rounds_up() -> None:
    assert estimate_reading_minutes("uma duas") == 1
    assert estimate_reading_minutes("palavra " * 401) == 3


def test_ingest_all_clusters_sources_and_is_idempotent(database, fixture_bytes) -> None:
    alpha = _source("alpha")
    beta = _source("beta")
    alpha_bytes = fixture_bytes("feed_alpha.xml")
    beta_bytes = fixture_bytes("feed_beta.xml")

    def handler(request: httpx.Request) -> httpx.Response:
        url = str(request.url)
        if url == alpha.feed_url:
            return httpx.Response(
                200,
                content=alpha_bytes,
                headers={"etag": '"alpha-1"', "last-modified": "Wed, 23 Dec 2026 15:00:00 GMT"},
            )
        if url == beta.feed_url:
            return httpx.Response(
                200,
                content=beta_bytes,
                headers={"etag": '"beta-1"'},
            )
        return httpx.Response(404)

    with httpx.Client(transport=httpx.MockTransport(handler)) as client:
        report = ingest_all(
            database,
            sources=(alpha, beta),
            client=client,
            now=NOW,
            retries=0,
        )
        assert report.total_items == 4
        assert report.total_new == 4
        assert [source.status for source in report.sources] == ["ok", "ok"]

        leads = database.lead_rows(NOW.replace(hour=0))
        assert len(leads) == 3
        energy = next(row for row in leads if "energia" in row["title"].lower())
        assert energy["source_id"] == "beta"
        assert energy["corroborating_sources"] == 2
        assert database.story_count() == 4

        health = database.get_source_health("alpha")
        assert health is not None
        assert health["etag"] == '"alpha-1"'
        assert health["last_status"] == "ok"

    def handler_304(request: httpx.Request) -> httpx.Response:
        if request.headers.get("if-none-match") == '"alpha-1"':
            return httpx.Response(304)
        if request.headers.get("if-none-match") == '"beta-1"':
            return httpx.Response(304)
        return httpx.Response(500)

    with httpx.Client(transport=httpx.MockTransport(handler_304)) as client:
        second = ingest_all(
            database,
            sources=(alpha, beta),
            client=client,
            now=NOW,
            retries=0,
        )
    assert second.total_new == 0
    assert [source.status for source in second.sources] == ["not_modified", "not_modified"]
    assert database.story_count() == 4


def test_ingest_records_source_failure_without_stopping_others(database, fixture_bytes) -> None:
    good = _source("alpha")
    broken = _source("broken")

    def handler(request: httpx.Request) -> httpx.Response:
        if str(request.url) == good.feed_url:
            return httpx.Response(200, content=fixture_bytes("feed_beta.xml"))
        raise httpx.ConnectError("feed offline", request=request)

    with httpx.Client(transport=httpx.MockTransport(handler)) as client:
        report = ingest_all(
            database,
            sources=(broken, good),
            client=client,
            now=NOW,
            retries=0,
        )
    assert [source.status for source in report.sources] == ["error", "ok"]
    assert report.sources[0].error is not None
    health = database.get_source_health("broken")
    assert health is not None
    assert health["last_status"] == "error"
    assert "feed offline" in health["last_error"]
    assert database.story_count() == 2

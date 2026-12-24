from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta

from fastapi.testclient import TestClient

from farol_api.db import Database
from farol_api.ingest import CANONICAL_TOPICS, FeedItem, store_items
from farol_api.main import create_app
from farol_api.sources import DEFAULT_SOURCES, SOURCE_BY_ID, sources_for_language
from farol_api.static_export import export_briefing


def _item(
    title: str,
    url: str,
    topics: tuple[str, ...],
    published: datetime,
    language: str = "pt-PT",
) -> FeedItem:
    return FeedItem(
        canonical_url=url,
        title=title,
        summary="Resumo de teste para a API.",
        published_at=published,
        topics=topics,
        reading_minutes=3,
        language=language,
    )


def _seed(settings) -> datetime:
    db = Database(settings.database_path)
    db.initialize()
    now = datetime.now(UTC)
    store_items(
        db,
        SOURCE_BY_ID["observador"],
        [
            _item(
                "Acordo energético europeu avança",
                "https://observador.pt/energia",
                ("Mundo", "Economia"),
                now - timedelta(hours=2),
            )
        ],
        now,
    )
    store_items(
        db,
        SOURCE_BY_ID["rtp"],
        [
            _item(
                "Acordo energético europeu avança",
                "https://rtp.pt/energia",
                ("Mundo", "Economia"),
                now - timedelta(hours=2),
            )
        ],
        now,
    )
    store_items(
        db,
        SOURCE_BY_ID["publico"],
        [
            _item(
                "Novo robô doméstico chega a Portugal",
                "https://www.publico.pt/robo",
                ("Tecnologia",),
                now - timedelta(hours=1),
            )
        ],
        now,
    )
    store_items(
        db,
        SOURCE_BY_ID["lepoint"],
        [
            _item(
                "Nouveau parc technologique inauguré à Paris",
                "https://www.lepoint.fr/technologie/parc",
                ("Tecnologia",),
                now - timedelta(hours=1),
                language="fr-FR",
            )
        ],
        now,
    )
    store_items(
        db,
        SOURCE_BY_ID["eco"],
        [
            _item(
                "Notícia antiga fora da janela",
                "https://eco.sapo.pt/antiga",
                ("Economia",),
                now - timedelta(hours=80),
            )
        ],
        now,
    )
    return now


def test_briefing_api_returns_honest_unassessed_stories(settings) -> None:
    _seed(settings)
    app = create_app(settings)
    with TestClient(app) as client:
        response = client.get("/v1/briefings/today")
        assert response.status_code == 200
        body = response.json()
        assert body["isDemo"] is False
        assert [story["title"] for story in body["stories"]] == [
            "Acordo energético europeu avança",
            "Novo robô doméstico chega a Portugal",
        ]

        energy = body["stories"][0]
        assert energy["source"]["id"] == "observador"
        assert energy["source"]["name"] == "Observador"
        assert energy["source"]["reputation"] is None
        assert energy["verification"]["risk"] == "unassessed"
        assert energy["verification"]["status"] == "unverified"
        assert energy["verification"]["corroboratingSources"] == 2
        assert energy["verification"]["factCheckUrl"] is None
        labels = [item["label"] for item in energy["verification"]["evidence"]]
        assert "Fonte identificada" in labels
        assert "2 fontes distintas" in labels
        assert "publishedAt" in energy
        assert "topics" in energy

        filtered = client.get("/v1/briefings/today", params={"topics": "Tecnologia"})
        assert filtered.status_code == 200
        assert [story["title"] for story in filtered.json()["stories"]] == [
            "Novo robô doméstico chega a Portugal"
        ]

        excluded = client.get("/v1/briefings/today", params={"excludeSources": "publico"})
        assert [story["source"]["id"] for story in excluded.json()["stories"]] == ["observador"]

        limited = client.get("/v1/briefings/today", params={"limit": 1})
        assert len(limited.json()["stories"]) == 1

        invalid = client.get("/v1/briefings/today", params={"limit": 0})
        assert invalid.status_code == 422

        french = client.get("/v1/briefings/fr/today")
        assert french.status_code == 200
        assert [story["source"]["id"] for story in french.json()["stories"]] == ["lepoint"]
        assert french.json()["stories"][0]["source"]["language"] == "fr-FR"
        assert (
            client.get("/v1/briefings/today", params={"language": "fr"}).json()["stories"]
            == french.json()["stories"]
        )
        assert client.get("/v1/briefings/de/today").json()["stories"] == []
        assert client.get("/v1/briefings/zz/today").status_code == 422


def test_story_by_id_and_not_found(settings) -> None:
    _seed(settings)
    app = create_app(settings)
    with TestClient(app) as client:
        listing = client.get("/v1/briefings/today").json()["stories"]
        story_id = listing[0]["id"]
        response = client.get(f"/v1/stories/{story_id}")
        assert response.status_code == 200
        assert response.json()["id"] == story_id
        assert response.json()["title"] == "Acordo energético europeu avança"
        assert client.get("/v1/stories/does-not-exist").status_code == 404


def test_sources_and_health_endpoints(settings) -> None:
    _seed(settings)
    app = create_app(settings)
    with TestClient(app) as client:
        health = client.get("/healthz")
        assert health.status_code == 200
        assert health.json() == {"status": "ok", "stories": 5}

        sources = client.get("/v1/sources")
        assert sources.status_code == 200
        payload = sources.json()
        assert len(payload) == len(DEFAULT_SOURCES)
        by_id = {row["id"]: row for row in payload}
        assert by_id["observador"]["reputation"] is None
        assert by_id["observador"]["defaultTopics"] == ["Sociedade"]
        assert "licenseNotes" in by_id["observador"]
        assert by_id["rtl_national"]["language"] == "lb-LU"
        assert sources_for_language("fr") == tuple(
            source for source in DEFAULT_SOURCES if source.language_code == "fr"
        )

        french_sources = client.get("/v1/sources", params={"language": "fr"})
        assert french_sources.status_code == 200
        assert {row["id"] for row in french_sources.json()} == {
            "lemonde",
            "lefigaro",
            "lepoint",
            "france24",
            "euronews_fr",
            "rfi",
            "lexpress",
            "mediapart",
            "courrier_international",
            "lessentiel",
        }
        english_sources = client.get("/v1/sources", params={"language": "en"}).json()
        assert {row["id"] for row in english_sources} == {
            "guardian",
            "bbc",
            "ft",
            "economist",
            "nytimes",
            "washingtonpost",
            "politico",
            "atlantic",
            "wired",
            "nature",
            "npr",
            "aljazeera",
            "cnbc",
        }
        expected_counts = {
            "pt": 12,
            "en": 13,
            "fr": 10,
            "es": 8,
            "de": 13,
            "lb": 4,
        }
        assert {
            code: len(sources_for_language(code)) for code in expected_counts
        } == expected_counts
        assert all(
            set(source.default_topics) <= set(CANONICAL_TOPICS) for source in DEFAULT_SOURCES
        )
        assert all(source.country_code for source in DEFAULT_SOURCES)
        assert by_id["sic"]["countryCode"] == "PT"
        assert by_id["g1"]["countryCode"] == "BR"
        assert by_id["aljazeera"]["countryCode"] == "QA"
        assert by_id["lessentiel"]["countryCode"] == "LU"
        assert by_id["rtl_sport"]["countryCode"] == "LU"
        assert "pplware" not in by_id
        assert "dinheirovivo" not in by_id

        source_health = client.get("/v1/health/sources")
        assert source_health.status_code == 200
        statuses = {row["sourceId"]: row["lastStatus"] for row in source_health.json()}
        assert statuses["observador"] == "never"


def test_static_export_writes_briefing_json_for_the_pwa(settings, tmp_path) -> None:
    now = _seed(settings)
    output = tmp_path / "app" / "v1" / "briefings" / "today"
    count = export_briefing(
        Database(settings.database_path),
        output,
        window_hours=72,
        now=now,
        language="pt",
    )
    assert count == 2
    payload = json.loads(output.read_text(encoding="utf-8"))
    assert payload["isDemo"] is False
    assert len(payload["stories"]) == 2
    assert payload["stories"][0]["verification"]["risk"] == "unassessed"

    french_output = tmp_path / "app" / "v1" / "briefings" / "fr" / "today"
    assert (
        export_briefing(
            Database(settings.database_path),
            french_output,
            window_hours=72,
            now=now,
            language="fr",
        )
        == 1
    )
    assert (
        json.loads(french_output.read_text(encoding="utf-8"))["stories"][0]["source"]["language"]
        == "fr-FR"
    )

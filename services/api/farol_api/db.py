"""SQLite persistence for the M1 reference service.

Production deployments can replace this module with Postgres + pgvector; the
API surface and ranking stay the same. SQLite keeps local development and CI
dependency-free.
"""

from __future__ import annotations

import json
import sqlite3
from contextlib import closing
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

SCHEMA = """
CREATE TABLE IF NOT EXISTS source_health (
    source_id TEXT PRIMARY KEY,
    last_fetched_at TEXT,
    last_status TEXT NOT NULL DEFAULT 'never',
    last_error TEXT,
    etag TEXT,
    last_modified TEXT,
    last_items INTEGER NOT NULL DEFAULT 0,
    last_new INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS clusters (
    id TEXT PRIMARY KEY,
    lead_story_id TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS stories (
    id TEXT PRIMARY KEY,
    cluster_id TEXT NOT NULL REFERENCES clusters(id),
    source_id TEXT NOT NULL,
    canonical_url TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    summary TEXT NOT NULL,
    published_at TEXT NOT NULL,
    fetched_at TEXT NOT NULL,
    language TEXT NOT NULL,
    topics TEXT NOT NULL,
    reading_minutes INTEGER NOT NULL DEFAULT 1
);

CREATE INDEX IF NOT EXISTS idx_stories_published ON stories(published_at);
CREATE INDEX IF NOT EXISTS idx_stories_cluster ON stories(cluster_id);
CREATE INDEX IF NOT EXISTS idx_stories_source ON stories(source_id);
"""


def iso_utc(value: datetime) -> str:
    if value.tzinfo is None:
        value = value.replace(tzinfo=UTC)
    return value.astimezone(UTC).replace(microsecond=0).isoformat()


def parse_dt(value: str | None) -> datetime | None:
    if not value:
        return None
    parsed = datetime.fromisoformat(value)
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=UTC)
    return parsed


class Database:
    def __init__(self, path: str | Path) -> None:
        self.path = Path(path)

    def connect(self) -> sqlite3.Connection:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        connection = sqlite3.connect(self.path, timeout=15)
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys = ON")
        return connection

    def initialize(self) -> None:
        with closing(self.connect()) as connection:
            connection.executescript(SCHEMA)
            connection.commit()

    # --- source health -----------------------------------------------------

    def get_source_health(self, source_id: str) -> dict[str, Any] | None:
        with closing(self.connect()) as connection:
            row = connection.execute(
                "SELECT * FROM source_health WHERE source_id = ?", (source_id,)
            ).fetchone()
            return dict(row) if row else None

    def record_source_result(
        self,
        source_id: str,
        *,
        fetched_at: datetime,
        status: str,
        error: str | None = None,
        etag: str | None = None,
        last_modified: str | None = None,
        items: int = 0,
        new: int = 0,
    ) -> None:
        with closing(self.connect()) as connection:
            connection.execute(
                """
                INSERT INTO source_health (
                    source_id, last_fetched_at, last_status, last_error,
                    etag, last_modified, last_items, last_new
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ON CONFLICT(source_id) DO UPDATE SET
                    last_fetched_at = excluded.last_fetched_at,
                    last_status = excluded.last_status,
                    last_error = excluded.last_error,
                    etag = COALESCE(excluded.etag, source_health.etag),
                    last_modified = COALESCE(
                        excluded.last_modified, source_health.last_modified
                    ),
                    last_items = excluded.last_items,
                    last_new = excluded.last_new
                """,
                (
                    source_id,
                    iso_utc(fetched_at),
                    status,
                    error,
                    etag,
                    last_modified,
                    items,
                    new,
                ),
            )
            connection.commit()

    def source_health_rows(self) -> list[dict[str, Any]]:
        with closing(self.connect()) as connection:
            rows = connection.execute("SELECT * FROM source_health").fetchall()
            return [dict(row) for row in rows]

    # --- stories and clusters ---------------------------------------------

    def url_exists(self, canonical_url: str) -> bool:
        with closing(self.connect()) as connection:
            row = connection.execute(
                "SELECT 1 FROM stories WHERE canonical_url = ? LIMIT 1",
                (canonical_url,),
            ).fetchone()
            return row is not None

    def recent_titles(self, since: datetime) -> list[dict[str, Any]]:
        with closing(self.connect()) as connection:
            rows = connection.execute(
                """
                SELECT cluster_id, title, source_id, language
                FROM stories
                WHERE published_at >= ?
                ORDER BY published_at DESC
                LIMIT 5000
                """,
                (iso_utc(since),),
            ).fetchall()
            return [dict(row) for row in rows]

    def create_cluster_with_story(
        self, cluster_id: str, story: dict[str, Any], created_at: datetime
    ) -> bool:
        with closing(self.connect()) as connection:
            try:
                connection.execute("BEGIN")
                connection.execute(
                    "INSERT INTO clusters (id, lead_story_id, created_at) VALUES (?, ?, ?)",
                    (cluster_id, story["id"], iso_utc(created_at)),
                )
                self._insert_story(connection, cluster_id, story)
                connection.commit()
                return True
            except sqlite3.IntegrityError:
                connection.rollback()
                return False

    def insert_story(self, cluster_id: str, story: dict[str, Any]) -> bool:
        with closing(self.connect()) as connection:
            try:
                self._insert_story(connection, cluster_id, story)
                connection.commit()
                return True
            except sqlite3.IntegrityError:
                connection.rollback()
                return False

    def maybe_update_cluster_lead(self, cluster_id: str, story: dict[str, Any]) -> None:
        """Keep the earliest published story (then source id) as the cluster lead."""
        with closing(self.connect()) as connection:
            current = connection.execute(
                """
                SELECT s.published_at, s.source_id
                FROM clusters c
                JOIN stories s ON s.id = c.lead_story_id
                WHERE c.id = ?
                """,
                (cluster_id,),
            ).fetchone()
            if current is None:
                return
            if (story["published_at"], story["source_id"]) < (
                current["published_at"],
                current["source_id"],
            ):
                connection.execute(
                    "UPDATE clusters SET lead_story_id = ? WHERE id = ?",
                    (story["id"], cluster_id),
                )
                connection.commit()

    @staticmethod
    def _insert_story(
        connection: sqlite3.Connection, cluster_id: str, story: dict[str, Any]
    ) -> None:
        connection.execute(
            """
            INSERT INTO stories (
                id, cluster_id, source_id, canonical_url, title, summary,
                published_at, fetched_at, language, topics, reading_minutes
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                story["id"],
                cluster_id,
                story["source_id"],
                story["canonical_url"],
                story["title"],
                story["summary"],
                story["published_at"],
                story["fetched_at"],
                story["language"],
                json.dumps(story["topics"], ensure_ascii=False),
                story["reading_minutes"],
            ),
        )

    def story_count(self) -> int:
        with closing(self.connect()) as connection:
            row = connection.execute("SELECT COUNT(*) AS n FROM stories").fetchone()
            return int(row["n"]) if row else 0

    # --- read side ---------------------------------------------------------

    @staticmethod
    def _lead_select() -> str:
        return """
            SELECT
                s.id, s.cluster_id, s.source_id, s.canonical_url, s.title,
                s.summary, s.published_at, s.fetched_at, s.language,
                s.topics, s.reading_minutes,
                (
                    SELECT COUNT(DISTINCT s2.source_id)
                    FROM stories s2
                    WHERE s2.cluster_id = s.cluster_id
                ) AS corroborating_sources
            FROM clusters c
            JOIN stories s ON s.id = c.lead_story_id
        """

    def lead_rows(self, since: datetime) -> list[dict[str, Any]]:
        with closing(self.connect()) as connection:
            rows = connection.execute(
                self._lead_select() + " WHERE s.published_at >= ? ORDER BY s.published_at DESC",
                (iso_utc(since),),
            ).fetchall()
            return [dict(row) for row in rows]

    def story_row(self, story_id: str) -> dict[str, Any] | None:
        with closing(self.connect()) as connection:
            row = connection.execute(
                self._lead_select() + " WHERE s.id = ?",
                (story_id,),
            ).fetchone()
            if row is None:
                # The requested id may be a non-lead member of a cluster; open
                # the cluster's lead instead so links remain stable.
                member = connection.execute(
                    "SELECT cluster_id FROM stories WHERE id = ?", (story_id,)
                ).fetchone()
                if member is None:
                    return None
                row = connection.execute(
                    self._lead_select() + " WHERE s.cluster_id = ?",
                    (member["cluster_id"],),
                ).fetchone()
            return dict(row) if row else None

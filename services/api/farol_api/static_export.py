"""Export a static briefing JSON for the GitHub Pages PWA (M1).

The Flutter web client is built with an API base URL pointing at the Pages
site; this module writes the same BriefingOut payload the API serves so the
PWA can work without a hosted server. A scheduled Pages workflow refreshes it.
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path

from .briefing import get_briefing
from .config import Settings
from .db import Database


def export_briefing(
    db: Database,
    output: str | Path,
    *,
    limit: int = 100,
    window_hours: int = 72,
    now: datetime | None = None,
    language: str | None = None,
) -> int:
    briefing = get_briefing(
        db,
        limit=limit,
        window_hours=window_hours,
        now=now,
        language=language,
    )
    payload = briefing.model_dump(mode="json", by_alias=True)
    path = Path(output)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(payload, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    return len(briefing.stories)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="farol-export-static",
        description="Write the current briefing as static JSON for the web PWA.",
    )
    parser.add_argument("--output", required=True, help="Destination JSON file")
    parser.add_argument("--db", help="SQLite database path")
    parser.add_argument("--limit", type=int, default=100)
    parser.add_argument(
        "--language",
        choices=["pt", "en", "fr", "es", "de", "lb"],
        help="Briefing language (default: all languages combined, for debugging).",
    )
    args = parser.parse_args(argv)

    settings = Settings.from_env()
    db = Database(args.db or settings.database_path)
    db.initialize()
    count = export_briefing(
        db,
        args.output,
        limit=args.limit,
        window_hours=settings.briefing_window_hours,
        language=args.language,
    )
    print(json.dumps({"stories": count, "output": args.output}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

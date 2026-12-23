# Farol API — M1 reference service

Reference ingestion and briefing API for Farol. It turns **public publisher
RSS feeds** into the JSON consumed by the Flutter app:

- fetches public feeds with conditional requests (ETag / Last-Modified);
- normalises title, short summary, canonical URL, date, language and topics;
- deduplicates by canonical URL and clusters similar headlines;
- ranks stories with the same explainable rules as the app;
- exposes `unassessed` / `unverified` trust metadata — **no fake-news verdicts
  yet** (that is M2);
- is dependency-light: FastAPI + SQLite + `httpx` + `feedparser`.

This is an honest M1 reference implementation, not a production service. See
the root [roadmap](../../ROADMAP.md) for what comes next.

## Sources

Default sources are listed in [`farol_api/sources.py`](farol_api/sources.py):

| Id | Publisher | Language | Default topic |
|---|---|---|---|
| `observador` | Observador | pt-PT | Sociedade (fallback) |
| `rtp` | RTP Notícias | pt-PT | Sociedade (fallback) |
| `eco` | ECO | pt-PT | Economia (fallback) |
| `dinheirovivo` | Dinheiro Vivo | pt-PT | Economia (fallback) |
| `pplware` | Pplware | pt-PT | Tecnologia (fallback) |

Only public feeds are used. The service stores title, short summary, canonical
link and metadata; **full article bodies are never stored**. The article
remains on the publisher's site. Adding a source is a reviewed change: include
the feed URL, language, terms/licence notes and a test or manual evidence that
the feed is public and stable.

## Run locally

Requires **Python 3.11+**.

```bash
cd services/api
python3.11 -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"

# Fetch the current public feeds into the local SQLite DB
python -m farol_api.ingest

# Start the API (factory mode)
uvicorn farol_api.main:create_app --factory --host 127.0.0.1 --port 8000
```

Then:

```bash
curl http://127.0.0.1:8000/healthz
curl 'http://127.0.0.1:8000/v1/briefings/today?limit=10'
curl http://127.0.0.1:8000/v1/sources
curl http://127.0.0.1:8000/v1/health/sources
```

OpenAPI/Swagger is available at <http://127.0.0.1:8000/docs>.

### Environment

| Variable | Default | Purpose |
|---|---|---|
| `FAROL_DB_PATH` | `services/api/data/farol.db` | SQLite database file |
| `FAROL_CORS_ORIGINS` | `*` | Comma-separated allowed origins |
| `FAROL_BRIEFING_WINDOW_HOURS` | `72` | Briefing freshness window |

### Scheduling ingestion

Run the ingest command from cron / a scheduler every 15–30 minutes, e.g.:

```cron
*/30 * * * * cd /srv/farol/services/api && .venv/bin/python -m farol_api.ingest >> /var/log/farol-ingest.log 2>&1
```

The command is idempotent: existing canonical URLs are skipped, conditional
requests avoid re-downloading unchanged feeds, and the source health table is
updated on every run. A failing source never stops the other sources.

### Static briefing for the hosted PWA

The GitHub Pages workflow builds the web app and calls the exporter so the
site can serve the current briefing without a hosted API:

```bash
python -m farol_api.ingest
python -m farol_api.static_export --output _site/app/v1/briefings/today
```

The output is the same camelCase `BriefingOut` payload as
`GET /v1/briefings/today?limit=100`, written as JSON. The Pages workflow runs
this on every deployment and on a three-hourly schedule. The web app uses
`https://rooneypinto.github.io/farol/app/` as its base URL.

## API

| Method | Path | Description |
|---|---|---|
| `GET` | `/healthz` | Liveness + number of stored stories |
| `GET` | `/v1/briefings/today?topics=&excludeSources=&limit=` | Ranked stories from the last 72 hours |
| `GET` | `/v1/stories/{id}` | A story with provenance and evidence |
| `GET` | `/v1/sources` | Curated sources, default topics and licence notes |
| `GET` | `/v1/health/sources` | Last status, error, item/new counts and ETag freshness per source |

Query parameters:

- `topics` — comma-separated, e.g. `Economia,Tecnologia`.
- `excludeSources` — comma-separated source ids.
- `limit` — 1..100, default 20.

All responses use camelCase to match the Flutter client. Datetimes are UTC
ISO 8601. Example story payload:

```json
{
  "id": "2426040b3c2eb04c",
  "title": "…",
  "summary": "…",
  "url": "https://publisher.example/article",
  "source": {
    "id": "observador",
    "name": "Observador",
    "domain": "observador.pt",
    "reputation": null
  },
  "publishedAt": "2026-12-23T10:54:33+00:00",
  "topics": ["Economia"],
  "readingMinutes": 4,
  "isOpinion": false,
  "verification": {
    "risk": "unassessed",
    "status": "unverified",
    "summary": "Notícia recolhida automaticamente …",
    "evidence": [
      {"label": "Fonte identificada", "detail": "Observador (observador.pt) · pt-PT"}
    ],
    "checkedAt": "2026-12-23T15:19:22+00:00",
    "corroboratingSources": 5,
    "factCheckUrl": null
  }
}
```

`risk: "unassessed"` is deliberate: M1 has no trust pipeline, so the app must
show a neutral "Não avaliado" label instead of implying a judgement. Story
clusters count distinct sources for `corroboratingSources`; that is coverage,
not a fact-check.

## How ingestion works

1. **Fetch** each source with a descriptive User-Agent and conditional headers.
2. **Normalise** entries with `feedparser`: strip HTML, truncate summaries,
   canonicalise links (lowercase host, remove `www.` and tracking parameters,
   drop fragments, sort query), parse UTC dates, ignore entries older than
   `MAX_AGE_DAYS` (14 by default).
3. **Classify topics** from the first two feed categories plus a small
   Portuguese keyword dictionary, falling back to the source's default topic.
   This deliberately ignores late WordPress tags: feeds such as Observador
   attach many tags, and treating all of them as sections produced noise.
4. **Cluster** by title similarity (Jaccard on tokens + SequenceMatcher) over
   a 72-hour window. The earliest published story (then source id) is the
   cluster lead; its outlet is shown as the representative source and the
   cluster records how many independent sources covered the event.
5. **Persist** idempotently to SQLite. Duplicate canonical URLs are skipped.

The clustering here is lexical, local and explainable — not semantic
embeddings. The production path (Postgres + pgvector, embedding clusters and
fact-check corroboration) is in [docs/ARCHITECTURE.md](../../docs/ARCHITECTURE.md).

## Tests and quality

```bash
cd services/api
ruff check .
ruff format --check .
python -m pytest
```

15 tests cover link canonicalisation, HTML cleaning, topic classification,
date handling, clustering, ETag/304 idempotency, source failures, ranking,
API response shape, source health, 404s and the static briefing export. Live
network calls are mocked in CI; the maintainer also ran a real ingestion
against the five feeds during development.

## Known limitations (M1)

- SQLite, not Postgres/pgvector; no horizontal scale or vector search yet.
- Lexical clustering can group similar headlines across outlets and will
  occasionally miss or over-merge; human review and embeddings come in M2.
- Muting a source in the app filters the representative story; alternate
  sources inside the same cluster are not yet selectable in the client.
- Topic classification is keyword/category based, not semantic.
- No trust scoring, fact-check matching, notifications, accounts or full-text
  article reading.
- Sources are code-configured and should be reviewed before any public
  deployment; respect each publisher's terms and robots policy.

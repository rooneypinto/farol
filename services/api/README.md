# Farol API — M1 reference service

Reference ingestion and briefing API for Farol. It turns **public publisher
RSS feeds** into the JSON consumed by the Flutter app:

- fetches public feeds with conditional requests (ETag / Last-Modified);
- normalises title, feed excerpt (up to 700 characters), canonical URL, date,
  language and 17 shared topics;
- deduplicates by canonical URL and clusters similar headlines;
- ranks stories with the same explainable rules as the app;
- exposes `unassessed` / `unverified` trust metadata — **no fake-news verdicts
  yet** (that is M2);
- is dependency-light: FastAPI + SQLite + `httpx` + `feedparser`.

This is an honest M1 reference implementation, not a production service. See
the root [roadmap](../../ROADMAP.md) for what comes next.

## Sources

The reviewed catalog contains **60 curated public feeds across six languages**.
The full list, selection principles and licence notes are in
[`docs/SOURCES.md`](../../docs/SOURCES.md); the code is
[`farol_api/sources.py`](farol_api/sources.py).

| Code | Publications |
|---|---|
| `pt` | Público, Expresso, Observador, RTP Notícias, ECO, Jornal de Negócios, BBC Brasil, SIC Notícias, Estadão, G1 (Globo), Folha de S.Paulo, CNN Brasil |
| `en` | The Guardian, BBC News, Financial Times, The Economist, The New York Times, The Washington Post, Politico, The Atlantic, WIRED, Nature, NPR, Al Jazeera English, CNBC |
| `fr` | Le Monde, Le Figaro, Le Point, France 24, Euronews France, RFI, L'Express, Mediapart, Courrier international, L'essentiel |
| `es` | El País, El Mundo, La Vanguardia, elDiario.es, ABC, El Confidencial, El Español, infoLibre |
| `de` | DER SPIEGEL, DIE ZEIT, FAZ, Süddeutsche Zeitung, tagesschau, WELT, n-tv, STERN, Frankfurter Rundschau, heise online, Tageblatt, Luxemburger Wort, Reporter.lu |
| `lb` | RTL Lëtzebuerg · National, International, Headlines and Sport |

The list replaced the original Pplware and Dinheiro Vivo feeds. Source
selection is human curation and is not a truth score; the M1 trust signal
stays `unassessed`.

Every source row includes a `countryCode` (ISO 3166-1 alpha-2) for the
publisher's editorial country. The app renders it beside the source name,
for example “SIC Notícias - Portugal” and “G1 (Globo) - Brasil”.

Only public feeds are used. The service stores title, feed excerpt, canonical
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
curl 'http://127.0.0.1:8000/v1/briefings/fr/today?limit=10'
curl 'http://127.0.0.1:8000/v1/sources?language=fr'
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
python -m farol_api.static_export --language pt --output _site/app/v1/briefings/today
python -m farol_api.static_export --language fr --output _site/app/v1/briefings/fr/today
```

The output is the same camelCase `BriefingOut` payload as
`GET /v1/briefings/{language}/today?limit=100`, written as JSON. The Pages
workflow writes one file for each of the six languages and the legacy
`v1/briefings/today` (pt) file, on every deployment and on an hourly schedule.
The web and native release apps use
`https://rooneypinto.github.io/farol/app/` as their base URL.

## API

| Method | Path | Description |
|---|---|---|
| `GET` | `/healthz` | Liveness + number of stored stories |
| `GET` | `/v1/briefings/{language}/today?topics=&excludeSources=&limit=` | Ranked stories from the last 72 hours, filtered by language |
| `GET` | `/v1/briefings/today?language=&topics=&excludeSources=&limit=` | Legacy route; `language` defaults to `pt` |
| `GET` | `/v1/stories/{id}` | A story with provenance and evidence |
| `GET` | `/v1/sources?language=` | Curated sources for a language, default topics and licence notes |
| `GET` | `/v1/health/sources` | Last status, error, item/new counts and ETag freshness per source |

Query parameters:

- `topics` — comma-separated, e.g. `Economia,Tecnologia`.
- `excludeSources` — comma-separated source ids.
- `limit` — 1..100, default 20.
- `language` — `pt`, `en`, `fr`, `es`, `de` or `lb`. Path routes are the
  canonical form; the legacy query defaults to `pt`.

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

20 tests cover link canonicalisation, HTML cleaning, topic classification,
date handling, same-language clustering, ETag/304 idempotency, source
failures, ranking, language filters, the source catalogue, API response shape,
source health, 404s and the static briefing export. Live
network calls are mocked in CI; the maintainer also ran a real ingestion
against all 60 curated feeds during development.

## Known limitations (M1)

- SQLite, not Postgres/pgvector; no horizontal scale or vector search yet.
- Lexical clustering can group similar headlines across outlets in the same
  language and will occasionally miss or over-merge; human review and
  embeddings come in M2.
- Muting a source in the app filters the representative story; alternate
  sources inside the same cluster are not yet selectable in the client.
- Topic classification is keyword/category based, not semantic.
- No trust scoring, fact-check matching, notifications, accounts or full-text
  article reading.
- Sources are code-configured and should be reviewed before any public
  deployment; respect each publisher's terms and robots policy.

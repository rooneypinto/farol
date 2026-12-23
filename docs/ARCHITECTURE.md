# Architecture

This document describes what is implemented today and the target shape of the
system. The repository currently contains the **Flutter client (M0)** and a
**reference RSS ingestion + briefing API (M1)**.

## Current implementation (M0 + M1)

```
Flutter widgets
   │  ListenableBuilder
   ▼
FarolAppState  (ChangeNotifier)
   ├── BriefingRank            pure domain ranking + diversity cap (20)
   ├── BriefingRepository      ApiBriefingRepository
   │                             └── FallbackBriefingRepository → Demo
   ├── PreferencesStore        SharedPreferencesStore / MemoryPreferencesStore
   └── SpeechService           DeviceSpeechService → flutter_tts native engines
                                     │
                                     │ GET /v1/briefings/today (when built with
                                     │ FAROL_API_BASE_URL), JSON camelCase
                                     ▼
                         services/api — FastAPI reference
   RSS feeds → httpx/feedparser → normalise → canonical URL → clusters
   → SQLite → ranking → BriefingOut with risk=unassessed / status=unverified
```

### Client

- **Presentation**: `lib/ui/` — `BriefingPage`, `ArticlePage`/`StoryDetail`,
  `PreferencesPage`, shared widgets. Conditional `DEMO` pills and disclaimers
  distinguish bundled demo content from live data.
- **State**: `lib/state/app_state.dart` exposes preferences, ranking, speech
  controls, persistence and link launching. `isDemoMode` comes from
  `BriefingSnapshot`; the displayed briefing is capped at 20 stories.
- **Domain**: `lib/domain/` has no rendering dependency except `ThemeMode` in
  `UserPreferences`; models, ranking, JSON parsing and repository ports are
  reusable. `RiskLevel` includes `unassessed` (neutral) for M1 live stories.
- **Data**:
  - `DemoBriefingRepository` returns clearly fictional stories and
    `isDemo: true`;
  - `ApiBriefingRepository` calls `GET /v1/briefings/today?limit=100` using
    `package:http` and parses camelCase JSON (`Story.fromJson`);
  - `FallbackBriefingRepository` returns demo content only when the API call
    fails, and the UI shows the `DEMO` label again;
  - `SharedPreferencesStore` serialises preferences as JSON under
    `farol.preferences.v1`; `MemoryPreferencesStore` is used in tests.
- **Services**: `DeviceSpeechService` wraps `flutter_tts` and falls back from
  `pt-PT` to `pt-BR` when the language probe fails. The original text is kept
  so `resume()` can restart the current utterance (the plugin has no native
  resume on all platforms).
- **Platform networking**: Android has the `INTERNET` permission and allows
  local cleartext only in debug; macOS has the network-client entitlement;
  iOS allows local networking with ATS left enabled for the internet.

### Reference API (`services/api`)

- **FastAPI** application factory (`farol_api.main:create_app`) with
  OpenAPI docs, CORS and read-only endpoints.
- **Ingestion** (`farol_api.ingest`): `httpx` conditional GET with
  ETag/Last-Modified, `feedparser` parsing, HTML stripping, canonical URL
  normalisation, topic classification from the first two feed categories plus
  a small Portuguese keyword dictionary, and title-similarity clustering.
- **Storage**: SQLite tables `source_health`, `clusters`, `stories`. Canonical
  URL is unique, giving idempotent upserts. Cluster leads are chosen by
  earliest publication time, then source id, to avoid ingestion-order bias.
- **Ranking** (`farol_api.briefing`): topic affinity, corroboration count and
  freshness, mirroring `BriefingRank`. The client receives the full ranked
  set (up to 100) and applies its local preferences and 20-story cap.
- **Trust metadata**: every M1 story is `risk: "unassessed"`,
  `status: "unverified"` with evidence explaining provenance and the absence
  of independent verification. **No fake-news verdicts exist yet.**
- **Source health**: `/v1/health/sources` exposes last fetch status, error,
  item/new counts; the CLI is idempotent and suitable for cron.

See [services/api/README.md](../services/api/README.md) for commands,
sources, endpoints and M1 limitations.

### Why Flutter

One codebase for iOS, Android, macOS and Windows, native rendering, a mature
TTS plugin across all target platforms and first-class desktop support. The
trade-off is that platform-specific polish (share sheet, widgets, background
audio) needs explicit work later.

### Responsive rules

- Width `< 1080`: bottom `NavigationBar`, single scrolling feed, stories open
  a full-screen reading route.
- Width `>= 1080`: sidebar navigation plus two panes — scrollable feed on the
  left (440 px) and the selected story on the right.

## Target production architecture

```
Publisher RSS / licensed content APIs / GDELT / public fact-check APIs
                              │
                              ▼
                    Ingestion workers (scheduled)
   fetch → normalise → language detect → dedupe embeddings → cluster
                              │
                              ▼
              Trust pipeline (versioned methodology)
   fact-check match │ corroboration │ source reputation │ heuristics │ ML
                              │
                              ▼
                     Postgres + pgvector
                              │
                              ▼
                  API (auth optional, cached)
                              │
            ┌─────────────────┴─────────────────┐
            ▼                                   ▼
      Flutter clients                   Daily briefing job
  (API repository now, demo fallback)   push + audio cache (optional)
```

The M1 reference service already implements the shape of the ingest → store →
API path with SQLite and lexical clustering. Production hardening will:

- move storage to **Postgres + pgvector** with migrations and backups;
- replace title similarity with **multilingual embeddings** for clusters and
  record independent-domain corroboration;
- add licensed content APIs and explicit source-licence records;
- add a hosted source-health dashboard and alerting;
- keep the public API contract stable while adding auth for preferences.

### API endpoints (implemented in M1 except auth/feedback)

```
GET /healthz
GET /v1/briefings/today?topics=...&excludeSources=...&limit=...
GET /v1/stories/:id
GET /v1/sources
GET /v1/health/sources
```

Future: `PUT /v1/preferences` (authenticated, optional) and
`POST /v1/feedback` (corrections, opt-in telemetry). These would typically sit
behind a Supabase/Postgres deployment and not inside the Flutter binary.

`Story` response shape (aligned with `lib/domain/models.dart`; M1 emits
`risk: "unassessed"` and `reputation: null`):

```json
{
  "id": "story-id",
  "title": "…",
  "summary": "…",
  "url": "https://publisher.example/article",
  "source": {"id": "observador", "name": "Observador", "domain": "observador.pt", "reputation": null},
  "publishedAt": "2026-12-23T09:00:00+00:00",
  "topics": ["Economia"],
  "readingMinutes": 3,
  "isOpinion": false,
  "verification": {
    "risk": "unassessed",
    "status": "unverified",
    "summary": "…",
    "evidence": [{"label": "Fonte identificada", "detail": "…", "url": null}],
    "checkedAt": "2026-12-23T10:00:00+00:00",
    "corroboratingSources": 2,
    "factCheckUrl": null
  }
}
```

### Deduplication and story clusters

Current M1 implementation:

1. Canonicalise links: lowercase host, strip `www.` and tracking params, drop
   fragments, sort query parameters; hash canonical URL into a stable id.
2. Strip HTML, truncate summaries, parse UTC dates, ignore entries older than
   14 days.
3. Within a 72-hour window, compare titles using Jaccard on stop-word-filtered
   tokens plus `SequenceMatcher`; cluster above 0.62.
4. Keep the earliest published story as the cluster lead and count distinct
   sources for corroboration. No article bodies are stored.

Target: multilingual sentence embeddings and a diversity pass over topics and
sources. Respect publisher licensing: metadata only, always link to originals.

### Security and privacy

- Keep secrets server-side; never place SDK keys for ingestion or fact-check
  APIs in the Flutter binary.
- Validate URLs before opening; use the OS external browser.
- Main Android manifest requests only `INTERNET`; debug builds can reach a
  local HTTP API, release builds do not allow arbitrary cleartext.
- Dependency review and Dependabot are enabled in the repository.
- See [PRIVACY.md](PRIVACY.md) for data mapping and the local-first stance.

## Testing strategy

- **Flutter**: 20 tests — domain ranking, preferences JSON, app state, API
  repository parsing/fallback, mobile reading path (feed → detail → TTS), live
  API data hiding demo labels, and the desktop two-pane layout.
- **API**: 14 pytest tests — URL canonicalisation, HTML cleaning, topic
  classification, date handling, clustering, ETag/304 idempotency, source
  failure isolation, ranking, response shape, source health and 404s. Network
  calls are mocked with `httpx.MockTransport`; the maintainer also ran a real
  ingestion against the five public feeds.
- **CI**: three jobs (Flutter, Python/API and language consistency) run
  formatting, lint/analyze, tests and `tools/check_language.py` on every
  push/PR.
- **Manual verification**: the demo was visually checked in a 430×932 mobile
  viewport and a 1280×800 desktop viewport via a temporary web build
  (screenshots in `docs/assets/`).

## Repository conventions

- Source of truth: this repository. The Flutter app lives in `app/`; the
  reference API lives in `services/api/`.
- Documentation is in English with a Portuguese README. User-facing app copy is
  in European Portuguese (pt-PT) and lives in `lib/core/labels.dart`, the demo
  repository and the API's trust copy. Internationalisation is a roadmap item.
- Spelling, terminology and mandatory Demo Data Notice rules are documented in
  `docs/LANGUAGE_GUIDE.md` and guarded by `tools/check_language.py`.
- Design tokens live in `lib/core/theme.dart`; brand icons are generated by
  `tools/generate_brand_icons.py` and consumed by `flutter_launcher_icons`.
- The public showcase website lives in `docs/index.html` and is deployed from
  `main` / `docs` with GitHub Pages.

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
  └── SpeechService           DeviceSpeechService → flutter_tts
                               WebSpeechService → browser SpeechSynthesis API
                                     │
                                     │ GET /v1/briefings/{language}/today
                                     │ (when built with FAROL_API_BASE_URL)
                                     │ JSON camelCase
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
  - `ApiBriefingRepository` calls
    `GET /v1/briefings/{language}/today?limit=100` using `package:http` and
    parses camelCase JSON (`Story.fromJson`);
  - `FallbackBriefingRepository` returns demo content only when the API call
    fails, and the UI shows the `DEMO` label again;
  - `SharedPreferencesStore` serialises preferences as JSON under
    `farol.preferences.v1`; `MemoryPreferencesStore` is used in tests.
- **Localization**: `lib/l10n/` holds six-language UI maps
  (`translations.dart`), translated fictional demo content
  (`demo_translations.dart`), the `FarolStrings` lookup/formatting helpers and
  the Material/Widgets/Cupertino delegates. `UserPreferences.languageCode`
  stores an explicit choice; a null value follows the device among the six
  supported codes and defaults to pt-PT. The language switch lives in
  Preferences (first card) and in the briefing language menu; it re-fetches the
  live briefing from the matching language path and updates sources, demo
  content and voice. Flutter has no
  Luxembourgish framework strings, so the delegates load English framework
  copy for `lb`; Farol's own copy comes from the six maps.
- **Services**: `DeviceSpeechService` wraps `flutter_tts` and applies the
  selected language (`pt-PT`, `en-GB`, `fr-FR`, `es-ES`, `de-DE`, `lb-LU`),
  then a regional or German fallback when a voice is missing. It enumerates
  local voices, prefers the highest platform quality (premium/enhanced/high)
  and applies the user's saved voice choice. The preference is a 1.0-based
  speed multiplier; the native engine receives the 0.5-based value its plugin
  expects. The original text is kept so `resume()` can restart the current
  utterance (the plugin has no native resume on all platforms). On the web,
  `WebSpeechService` (chosen through a conditional import) calls the browser
  SpeechSynthesis API directly instead of the flutter_tts web adapter:
  pause/stop are never gated by the adapter's stale state, pause falls back to
  cancel if an engine ignores it, and resume restarts when mid-utterance
  resume is unavailable. Its local voices are ranked by name quality hints and
  it filters remote voices to keep the on-device promise.
- **Platform networking**: Android has the `INTERNET` permission and allows
  local cleartext only in debug; macOS has the network-client entitlement;
  iOS allows local networking with ATS left enabled for the internet.
- **Web/PWA**: `app/web/` holds the PWA shell, manifest, maskable icons and
  web bootstrap. The same client builds for the web and reads the same
  camelCase API contract. On GitHub Pages the base URL points at
  `/farol/app/`, where `farol-export-static` writes the same briefing JSON as
  the reference API, keeping the hosted app usable without a server. The Pages
  workflow writes a snapshot for each language path and refreshes them hourly.
  Native release builds pass the same hosted base URL, so Android, Windows and
  macOS read the live curated snapshot too. Flutter's legacy
  auto-generated service worker is deprecated and unregisters itself, so the
  shell registers the small custom `web/sw.js` (fetch handler, network-first
  cache fallback, core-shell pre-cache) through a custom
  `web/flutter_bootstrap.js`. App assets are self-hosted, including
  CanvasKit, rather than fetched from a CDN.

### Reference API (`services/api`)

- **FastAPI** application factory (`farol_api.main:create_app`) with
  OpenAPI docs, CORS and read-only endpoints.
- **Ingestion** (`farol_api.ingest`): `httpx` conditional GET with
  ETag/Last-Modified, `feedparser` parsing, HTML stripping, canonical URL
  normalisation, feed excerpts up to 700 characters (preferring the fuller
  `content:encoded` when present), topic classification from the first two
  feed categories plus six-language keyword sets for 17 shared topics, and
  title-similarity clustering restricted to the same language.
- **Curated sources**: 60 public feeds across PT, EN, FR, ES, DE and LB, each
  with a language group, default topics, country code and licence note; the
  country code is returned by `/v1/sources` and shown with source names in the
  app. See
  [SOURCES.md](SOURCES.md) for the reviewed list and selection policy. Source
  selection is human curation, not a trust verdict.
- **Storage**: SQLite tables `source_health`, `clusters`, `stories`. Canonical
  URL is unique, giving idempotent upserts. Cluster leads are chosen by
  earliest publication time, then source id, to avoid ingestion-order bias.
- **Ranking** (`farol_api.briefing`): topic affinity, corroboration count and
  freshness, mirroring `BriefingRank`. The client receives the full ranked
  set (up to 100) and applies its local preferences and 20-story cap.
  `GET /v1/briefings/{language}/today` filters leads to that language;
  `GET /v1/sources?language=fr` lists only that group. The legacy
  `/v1/briefings/today` defaults to `pt` and accepts `?language=`.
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
GET /v1/briefings/{language}/today?topics=...&excludeSources=...&limit=...
GET /v1/briefings/today?language=...&topics=...&excludeSources=...&limit=...
GET /v1/stories/:id
GET /v1/sources?language=...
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

### Weather panel (v0.6)

`OpenMeteoWeatherService` performs a city-level IP geolocation (with three
fallback providers), then requests Open-Meteo forecast and air-quality data.
It stores the parsed `WeatherReport` in `FarolAppState`; no coordinates are
persisted. Air-quality/pollen values and a few derived event indicators are
shown in a detail sheet opened from the sidebar card. The risk flags are
explicitly labelled as forecast-derived, not official warnings; see
[WEATHER.md](WEATHER.md). The service is injected into the app state, so all
tests run against a deterministic fake.

## Testing strategy

- **Flutter**: 38 tests — domain ranking, preferences JSON and migrations,
  app state, language switch and localized demo/TTS, six-language
  key/placeholder parity, shared 17-topic labels, voice selection and the
  inline article voice/speed picker, weather service parsing and fallbacks,
  weather sidebar/detail sheet, source-country labels, API repository
  parsing/fallback, mobile reading path (feed → detail → TTS),
  briefing pause/stop, direct language menu, live API data hiding demo labels,
  and the desktop two-pane layout.
- **API**: 20 pytest tests — URL canonicalisation, HTML cleaning, topic
  classification in other languages and new topics, date handling, clustering,
  ETag/304 idempotency, source failure isolation, ranking, language filter,
  source catalogue coverage, cross-language clustering isolation, response
  shape, source health, 404s and static briefing export. Network calls are
  mocked with `httpx.MockTransport`; the maintainer also ran a real ingestion
  against all 60 curated feeds.
- **CI**: three jobs (Flutter, Python/API and language consistency) run
  formatting, lint/analyze, tests and `tools/check_language.py` on every
  push/PR. The Pages workflow additionally builds the PWA, ingests the current
  public RSS feeds and deploys the site; the Release workflow builds the
  Android APK, Windows x64 ZIP and macOS universal ZIP and attaches them with
  `SHA256SUMS.txt` on tags.
- **Manual verification**: the demo was visually checked in a 430×932 mobile
  viewport and a 1280×800 desktop viewport via a temporary web build
  (screenshots in `docs/assets/`).

## Repository conventions

- Source of truth: this repository. The Flutter app lives in `app/`; the
  reference API lives in `services/api/`.
- Documentation is in English with a Portuguese README. User-facing app copy is
  in six languages and lives in `lib/l10n/`; the translated demo repository
  reads those maps. Live M1 trust copy is localized from structured fields in
  the client; real RSS text stays with the publisher. The website is available
  in the same six languages (Portuguese source copy in `docs/index.html` plus
  the five dictionaries in `docs/i18n.js`), with automatic browser-language
  detection, a persisted language picker and a light/dark/system theme picker.
- Spelling, terminology and mandatory Demo Data Notice rules are documented in
  `docs/LANGUAGE_GUIDE.md` and guarded by `tools/check_language.py`.
- Design tokens live in `lib/core/theme.dart`; brand icons are generated by
  `tools/generate_brand_icons.py` and consumed by `flutter_launcher_icons`.
- The public showcase website lives in `docs/index.html`, with its six-language
  dictionary in `docs/i18n.js` and the installation guide in
  `docs/INSTALL.md`. GitHub Pages deploys from the
  Actions workflow: `docs/` is the site root and the built PWA is served under
  `/farol/app/`. The workflow runs on pushes, manual dispatch and an
  hourly schedule that refreshes the static briefing snapshot.

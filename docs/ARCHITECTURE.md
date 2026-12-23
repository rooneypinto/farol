# Architecture

This document describes what is implemented today and the target shape of the
system. The current repository is the **client prototype** (M0).

## Current implementation (M0)

```
Flutter widgets
   │  ListenableBuilder
   ▼
FarolAppState  (ChangeNotifier)
   ├── BriefingRank        pure domain ranking
   ├── BriefingRepository  DemoBriefingRepository (offline, fictional)
   ├── PreferencesStore    SharedPreferencesStore / MemoryPreferencesStore
   └── SpeechService       DeviceSpeechService → flutter_tts native engines
```

- **Presentation**: `lib/ui/` — `BriefingPage`, `ArticlePage`/`StoryDetail`,
  `PreferencesPage`, shared widgets.
- **State**: `lib/state/app_state.dart` exposes preferences, ranking, speech
  controls, persistence and link launching. It is deliberately small.
- **Domain**: `lib/domain/` has no Flutter dependency except `ThemeMode` in
  `UserPreferences`; models, ranking and repository interface are reusable
  from a future API client.
- **Data**: `DemoBriefingRepository` returns fictional stories with dates
  relative to now. `SharedPreferencesStore` serialises preferences as JSON
  under `farol.preferences.v1`; `MemoryPreferencesStore` is used in tests.
- **Services**: `DeviceSpeechService` wraps `flutter_tts` and falls back from
  `pt-PT` to `pt-BR` when the language probe fails. The original text is kept
  so `resume()` can restart the current utterance (the plugin has no native
  resume on all platforms).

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
                    Ingestion worker (cron)
   fetch → normalize → language detect → dedupe embeddings → cluster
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
  (inline demo now; API later)          push + audio cache (optional)
```

### Recommended backend

- **Postgres + pgvector** for stories, sources, embeddings, story clusters,
  trust assessments and user preferences.
- **Scheduled worker** (Supabase Edge Functions/Cron, Fly Machines, Render
  cron or a small FastAPI service). The worker must be idempotent and
  observable: retries, per-source health, stale-feed alerts.
- **An API layer** that returns only what the client needs; no raw third-party
  article bodies. Store title, short summary, canonical URL, author, dates,
  language, topics and trust metadata.
- **TTS**: on-device first. Cloud voices only as an opt-in premium path with
  cached audio keyed by story id + voice + version; never send audio during
  on-device reading.

### Proposed API contract (not implemented yet)

```
GET /v1/briefings/today?topics=...&excludeSources=...&language=pt
GET /v1/stories/:id
GET /v1/sources
PUT /v1/preferences              (authenticated, optional later)
POST /v1/feedback                (correction reports, telemetry opt-in)
```

`Story` response shape (aligned with `lib/domain/models.dart`):

```json
{
  "id": "story-id",
  "title": "…",
  "summary": "…",
  "url": "https://publisher.example/article",
  "source": {"id": "…", "name": "…", "domain": "…", "reputation": 82},
  "publishedAt": "2026-12-23T09:00:00Z",
  "topics": ["Economia"],
  "readingMinutes": 3,
  "verification": {
    "risk": "low",
    "status": "verified",
    "summary": "…",
    "evidence": [{"label": "…", "detail": "…", "url": "…"}],
    "checkedAt": "2026-12-23T10:00:00Z",
    "corroboratingSources": 4,
    "factCheckUrl": "…"
  }
}
```

Ranking stays explainable on the server and mirrors the current rules:
topic affinity, risk/corroboration, freshness, with a diversity pass over
topics/sources so one outlet cannot fill the briefing.

### Deduplication and story clusters

1. Extract title + lede + publication time + canonical URL.
2. Generate a multilingual sentence embedding (e.g. a multilingual MiniLM or
   E5 model) and compute cosine similarity against a rolling window.
3. Cluster stories with a threshold, keep the canonical source per cluster
   and record independent domains. The independent domain count feeds both
   the "coverage" UI and the corroboration signal.
4. Respect publisher licensing: cluster metadata only, link to originals.

### Security and privacy

- Keep secrets server-side; never place SDK keys for ingestion or fact-check
  APIs in the Flutter binary.
- Validate URLs before opening; use the OS external browser.
- Dependency review and Dependabot are enabled in the repository.
- See [PRIVACY.md](PRIVACY.md) for data mapping and the local-first stance.

## Testing strategy

- Pure unit tests for ranking, preferences JSON and state use cases.
- Widget tests for the mobile reading path (feed → detail → TTS) and the
  desktop two-pane layout.
- Fakes for `SpeechService`; an in-memory preferences store.
- CI runs format, analyze and tests on every push/PR.
- Manual verification: `flutter run` on each target; the prototype was
  visually checked in a 430×932 mobile viewport and a 1280×800 desktop
  viewport via a temporary web build (screenshots in `docs/assets/`).

## Repository conventions

- Source of truth: this repository. The Flutter app lives in `app/`.
- Docs are in English; user-facing copy is Portuguese and lives in
  `lib/core/labels.dart` and the demo repository. Internationalisation is a
  roadmap item.
- Design tokens live in `lib/core/theme.dart`; brand icons are generated by
  `tools/generate_brand_icons.py` and consumed by `flutter_launcher_icons`.

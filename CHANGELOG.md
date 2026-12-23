# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.2.1] - 2026-12-23

### Changed

- Language quality pass across the project: European Portuguese (pt-PT) copy
  in the app, website, demo data and Portuguese README; en-GB spelling in the
  English documentation.
- Replaced unnecessary anglicisms and pt-BR forms in Portuguese-facing text
  (for example “rastreio”, “síntese de voz”, “site”, “implementação em
  produção”, formal address and “notícias credíveis”).
- Added a dedicated **Demo Data Notice** section to both READMEs, the trust
  model and the project website, clarifying that demo content is fictional
  and uses `.example` domains, while live M1 stories are “Não avaliado”.
- Updated the security policy for the M1 reference API and added an explicit
  `http`/`https` external-link check in the Flutter client.
- README, website and contributor docs now reference the language guide and
  reflect 20 Flutter tests + 14 API tests (34 total).

### Added

- `docs/LANGUAGE_GUIDE.md`: language matrix, pt-PT vocabulary, en-GB spelling,
  trust wording rules, Demo Data Notice rules and review checklist.
- `tools/check_language.py`: dependency-free check for pt-BR/anglicism
  regressions, en-GB spelling and mandatory notice markers, running as a
  third CI job.
- External-link scheme validation test (Flutter).

## [0.2.0] - 2026-12-23

### Added

- Reference M1 backend in `services/api`: FastAPI + SQLite + httpx +
  feedparser ingestion of five public pt-PT RSS feeds.
- Idempotent ingestion CLI with conditional requests (ETag/Last-Modified),
  canonical URL deduplication, lexical story clusters, topic classification,
  72-hour briefing window, ranking and per-source health state.
- API endpoints: `/healthz`, `/v1/briefings/today`, `/v1/stories/{id}`,
  `/v1/sources`, `/v1/health/sources` with camelCase JSON.
- Flutter `ApiBriefingRepository` and `FallbackBriefingRepository`; build with
  `--dart-define=FAROL_API_BASE_URL=...` to use real stories, with automatic
  fallback to labelled demo content.
- Neutral `RiskLevel.unassessed` ("Não avaliado") for live M1 stories, with
  `status: unverified` and evidence explaining the lack of verification.
- Source reputation is nullable for unassessed live outlets.
- 14 Python API tests and 19 Flutter tests; CI now runs Flutter and API jobs.
- Android INTERNET permission, debug-only cleartext for local API testing,
  macOS network-client entitlement and iOS local-networking ATS allowance.
- Roadmap, architecture, trust model, privacy and API documentation updated
  with honest M1 status and remaining production work.
- Project website in `docs/index.html` (GitHub Pages): responsive landing
  page with interactive explainable-trust examples, app screenshots, lightbox,
  light/dark themes, copyable quick-start commands and accessibility support.
- Brand assets: README hero banner (`assets/preview.svg`), logo
  (`assets/logo.svg`), 1280×640 social preview PNG and its generator script.
- Root `ROADMAP.md`, `.gitattributes`, bilingual README badges, project
  website and repository layout aligned with the other public repositories.

### Notes

- No trust scoring, fact-check matching or LLM classification yet (M2).
- M1 clustering is lexical, not semantic embeddings; storage is SQLite rather
  than Postgres/pgvector. Both are explicit roadmap items.

## [0.1.0] - 2026-12-23

### Added

- Initial open-source release of the Farol client prototype.
- Flutter app targeting iOS, Android, macOS and Windows.
- Daily briefing screen with editorial design, ranked stories and a
  listen-to-briefing action.
- Story detail with provenance, explainable trust panel, evidence list,
  original-source link, and on-device text-to-speech dock.
- Preferences for topics, muted sources, speech rate and appearance,
  persisted locally with `shared_preferences`.
- Seven fictional demo stories and seven fictional sources, marked `DEMO`.
- Light, dark and system themes with Newsreader/Inter typography.
- Original brand icon and generated native launcher icons.
- 14 tests covering ranking, preferences, app state, mobile reading flow
  and desktop two-pane layout.
- GitHub CI, issue/PR templates, contributing guide, code of conduct,
  security policy, privacy notes and roadmap.
- Documentation of the explainable trust model and future architecture.

### Known limitations

- No live feeds, backend, accounts or notifications yet.
- Trust labels are based on bundled fictional data.
- TTS pause/resume restarts the current utterance on platforms where
  `flutter_tts` does not expose a native resume.
- Interface copy is Portuguese-only; internationalisation is planned.

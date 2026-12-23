# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.3.0] - 2026-12-23

### Added

- Six interface languages: **Português (pt-PT), English (en-GB), Français,
  Español, Deutsch and Lëtzebuergesch (lb)**. The app follows a supported
  system language, falls back to European Portuguese, and remembers an
  explicit choice in **Preferences → Language**.
- Complete translations for navigation, trust labels and evidence, dates and
  relative times, preferences, voice scripts and every fictional demo story
  with its fact-check evidence. UI keys, placeholders and demo keys are
  checked for parity across all six languages.
- Speech follows the selected language (`pt-PT`, `en-GB`, `fr-FR`, `es-ES`,
  `de-DE`, `lb-LU`) with regional and German fallbacks. A note in the privacy
  and language docs explains the on-device voice behaviour.
- A small custom service worker (`app/web/sw.js`) with a fetch handler and
  network-first cache fallback, registered from `web/index.html`. A custom
  `web/flutter_bootstrap.js` avoids Flutter's deprecated self-unregistering
  worker.
- Installable **web app (PWA)** at
  <https://rooneypinto.github.io/farol/app/>: branded manifest, maskable
  icons, self-hosted assets and standalone launch. A GitHub Pages workflow
  builds the Flutter web app, refreshes a static M1 briefing every three hours
  and deploys the showcase plus the app together.
- Direct-install native artifacts attached to releases by GitHub Actions:
  `Farol-android.apk`, `Farol-windows-x64.zip`, `Farol-macos-universal.zip`
  and `SHA256SUMS.txt`. These builds are unsigned and are not store releases.
- `farol-export-static` CLI (`farol_api.static_export`) that writes the
  `/v1/briefings/today` payload for the hosted PWA, with an API test.
- `docs/INSTALL.md` with one-step routes for Web/PWA, Android, Windows, macOS
  and iPhone/iPad, plus installation help on the project website and in both
  READMEs.

### Changed

- The Windows desktop executable is now named `Farol.exe`.
- Android tooling aligned with the current Flutter stable template: Gradle
  9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20.
- The website now leads with **Abrir app**, has an installation section,
  platform download links, a language highlight and a link to the web app.
- App version advanced to `0.3.0+4`; the test badge now reads 26 Flutter +
  15 API tests (41 total), including a widget test that switches language
  through the Preferences chips.

### Fixed

- Added Material, Widgets and Cupertino localization delegates, including
  English framework-string fallbacks for Luxembourgish where Flutter does not
  ship a framework translation.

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

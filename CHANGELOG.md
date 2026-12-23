# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.4.0] - 2026-12-23

### Added

- **Curated quality-source catalog, 28 public feeds across six languages.** PT:
  Público, Expresso, Observador, RTP Notícias, ECO, Jornal de Negócios. EN:
  The Guardian, BBC News, Financial Times, The Economist, The New York Times.
  FR: Le Monde, Le Figaro, Le Point, France 24, Euronews France, RFI. ES: El
  País, El Mundo, La Vanguardia, elDiario.es. DE: DER SPIEGEL, DIE ZEIT, FAZ,
  Süddeutsche Zeitung, tagesschau. LB: RTL Lëtzebuerg · National and
  International. Removed Pplware and Dinheiro Vivo from the catalog.
- `docs/SOURCES.md` documents the review principles, full feed list, RTL
  licence note, limitations and how to suggest a source. All 28 feeds were
  verified with the production ingestion code.
- Choosing a language now changes the briefing and source set:
  `GET /v1/briefings/{language}/today`, `GET /v1/sources?language=`,
  per-language static snapshot files and Flutter's language-specific fetch.
  Titles are clustered only inside one language so a same-titled story cannot
  hide another language's lead.
- The language selector is now the first Preferences card and also appears as
  a direct language menu on the briefing header (mobile) and sidebar
  (desktop). A language switch stops speech, shows a loading state and fetches
  the new language's sources.
- Native release builds (Android, Windows, macOS) now pass the hosted curated
  snapshot base URL to Flutter, so installed builds receive live RSS stories
  instead of only demo data. The Pages workflow refreshes snapshots hourly
  (previously every three hours).
- New website "Fontes curadas" section with all six source sets and a footer
  link to the source policy.

### Fixed

- **Web reading controls:** a new `WebSpeechService` calls the browser
  SpeechSynthesis API directly instead of the flutter_tts web adapter, whose
  state guards could leave pause/stop as no-ops. Pause, resume and stop now
  work on the PWA; when an engine ignores pause, Farol cancels and restarts on
  resume. The briefing hero now also exposes a Pause/Resume button alongside
  Stop. The service worker cache was bumped to `farol-shell-v2`.
- A stale or visually hidden language selector: Preferences now puts Language
  first, and the home screen has its own language menu with the selected
  language name.
- Language switches no longer leave the old language's stories visible while
  the new briefing is loading.

### Changed

- Six-language copy for the curated-sources note, language subtitles and the
  source list; source entries now show "curated source" alongside the neutral
  reputation-not-scored label.
- App version advanced to `0.4.0+5`; the test badge now reads 28 Flutter + 18
  API tests (46 total), including briefing pause/stop, direct language-menu
  switching, language API filtering and cross-language clustering tests.
- Privacy and architecture docs describe browser TTS (some browser voices may
  be cloud-backed), hourly snapshots, per-language source routing and the web
  speech implementation.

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

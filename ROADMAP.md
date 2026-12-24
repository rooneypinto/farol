# Roadmap

Status as of the M1 reference implementation. Each milestone lists concrete
deliverables and acceptance criteria. Nothing here is a promise of a date;
this is an open-source project and priorities are discussed in issues.

## M0 — Open-source prototype ✅

**Delivered**

- Flutter app for iOS, Android, macOS and Windows (generated native shells,
  original launcher icons, light/dark themes).
- Daily briefing UI using clearly fictional demo data.
- Story detail with provenance, trust panel, evidence, original-source link
  and on-device TTS.
- Preferences (17 shared topics, muted sources, voice speed, local voice choice,
  appearance) stored locally.
- Six-language interface and translated demo content (pt-PT, en-GB, fr, es,
  de, lb), language preference and matching on-device voice scripts.
- Responsive mobile and desktop layouts.
- Installable PWA shell with manifest, icons and service worker.
- Unit, state and widget tests plus CI and documentation (38 Flutter tests
  after the M1 integration).

**Acceptance**: `flutter analyze` clean, `flutter test` green, app runs on a
supported local target and shows the demo end to end.

## M1 — Real content, still no trust claims 🟡 reference implementation

**Delivered**

- Reference API in `services/api` (FastAPI + SQLite + httpx + feedparser) with
  an idempotent CLI worker and scheduled-run documentation.
- Ingestion of 60 curated public RSS feeds across PT, EN, FR, ES, DE and LB
  (12 PT, 13 EN, 10 FR, 8 ES, 13 DE, 4 LB). The source set includes Brazilian
  Portuguese publications and Luxembourg’s French- and German-language
  outlets. The reviewed list and selection principles are in
  `docs/SOURCES.md`; licence notes are recorded per source in
  `farol_api/sources.py`.
- Normalisation into the `Story` model: title, feed-provided excerpt (up to
  700 characters, preferring the fuller content), canonical URL, dates,
  language, 17 shared topics and estimated reading minutes.
- Dedupe by canonical URL and lexical title-similarity clustering within the
  same language (72 h window, earliest-publication cluster lead,
  distinct-source corroboration).
- `GET /v1/briefings/{language}/today` and `/v1/briefings/today?language=`
  with topics/excludeSources/limit filters and ranking; `/v1/stories/:id`,
  `/v1/sources?language=`, `/v1/health/sources` and `/healthz`.
- Flutter `ApiBriefingRepository` behind `BriefingRepository`, demo fallback
  with an honest `isDemoMode` flag, and `RiskLevel.unassessed` shown as
  "Não avaliado".
- Source health state (last status/error/items/new, ETag/Last-Modified
  conditional requests) and per-source failure isolation.
- 20 API tests plus 38 Flutter tests; CI has Flutter, Python and language
  jobs. The website is available in the same six languages.
- Static M1 briefing export (`farol-export-static --language`) consumed by
  the hosted PWA and native release builds; GitHub Pages workflow refreshes
  one snapshot per language every hour.
- Six-language marketing site with auto-detection, persisted language and
  theme controls, and translations of the interactive trust demo.
- Weather sidebar and detail sheet using approximate IP location and
  Open-Meteo: current conditions, feels-like, five-day forecast, barometer,
  wind, humidity, air quality, pollen, fire-weather risk and derived hazard
  indicators; °C/°F is persisted locally.
- Source country codes and country labels shown beside source names.

**Remaining for production**

- Postgres + pgvector adapter, migrations, backups and scaling beyond SQLite.
- One licensed news API integration and explicit source-licence records in
  the database.
- Multilingual sentence embeddings and a diversity pass in ranking.
- Hosted source-health dashboard and alerting (the API endpoint exists).
- Operations: retention/job monitoring, rate limits, deployment docs.

**Acceptance**: the app loads a real briefing for one locale; no article body
is stored; attribution and links are present for every story. The first
three conditions are met by the reference service; production storage,
embedding clusters and deployment remain.

## M2 — Explainable trust layer

- Claim extraction and fact-check matching (Google Fact Check Tools and
  licensed sources).
- Story clusters used for corroboration counts.
- Curated source reputation with versioned entries.
- Risk/status fields computed by a rubric with evidence items.
- "Methodology" screen and a public evaluation report.
- "Reportar erro" feedback path and a human review queue.
- Legal review of label wording and data licences.

**Acceptance**: every displayed risk label has at least one evidence item,
a method version and a timestamp; precision/false-positive targets are defined
and measured before real-world deployment.

## M3 — Audio, briefing and retention features

- Daily local notification with the briefing (one per day, opt-in).
- Audio briefing as a queue of top stories; true background playback and
  lock-screen controls via `audio_service`.
- Saved stories/offline reading.
- Optional higher-quality cloud voices with cached audio and clear consent.

**Acceptance**: background audio keeps playing with screen locked; voice
settings persist; offline demo and saved stories work; no autoplay.

## M4 — Release and governance

- iOS App Store / Android Play packaging, macOS notarised DMG, Windows
  installer/MSIX with signing.
- Accessibility audit (screen readers, dynamic type, contrast, reduced
  motion).
- Privacy impact assessment, security review and Dependabot policy.
- Public methodology, incident/correction policy and monthly metrics.
- Community governance: maintainers, review paths, release checklist.

**Available now (pre-release):** installable PWA at
<https://rooneypinto.github.io/farol/app/>, plus unsigned
`Farol-android.apk`, `Farol-windows-x64.zip` and
`Farol-macos-universal.zip` with `SHA256SUMS.txt` from the Release workflow.
Signed store builds and notarised installers remain the remaining M4 work.

**Acceptance**: signed builds for all four platforms, store policies met,
privacy docs updated, release notes published.

## Good first issues

- Add per-language pluralisation edge-case tests for larger counts.
- Improve TTS pause/resume fidelity with a platform channel wrapper.
- Add a widget test for the empty state and dark theme.
- Migrate the custom six-language string tables to ARB/`gen_l10n` while
  keeping the key/placeholder parity test.
- Add a "copy source link" action and keyboard shortcuts on desktop.
- Improve icon generator or add SVG brand marks.
- Write an ADR for the future trust API.

## Non-goals

- Building a general social network or comment section.
- Publishing full articles or bypassing paywalls.
- Automatic production labelling of outlets as "fake".
- Tracking users or selling data.

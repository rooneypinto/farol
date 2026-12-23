<p align="center">
  <img src="./assets/preview.svg" alt="Farol — O seu briefing diário, com procedência, contexto e voz." width="100%" />
</p>

# Farol — Your daily briefing, with provenance, context and voice

> **A free, open-source, privacy-first daily news briefing app** for iOS,
> Android, macOS and Windows. Real RSS stories, provenance at a glance,
> explainable trust signals, on-device text-to-speech and a calm interface —
> with no account, ads or tracking.

[![CI](https://github.com/rooneypinto/farol/actions/workflows/ci.yml/badge.svg)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Release v0.2.1](https://img.shields.io/badge/Release-v0.2.1-10b981.svg)](https://github.com/rooneypinto/farol/releases/latest)
[![Website](https://img.shields.io/badge/Website-Interactive%20showcase-8b5cf6?logo=githubpages&logoColor=white)](https://rooneypinto.github.io/farol/)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Windows-5eead4.svg)](#quick-start)
[![Flutter](https://img.shields.io/badge/Built%20with-Flutter-0D5C55?logo=flutter&logoColor=white)](https://flutter.dev)
[![Privacy: local-first](https://img.shields.io/badge/Privacy-local--first-34d399.svg)](docs/PRIVACY.md)
[![Tests: 34](https://img.shields.io/badge/Tests-20%20Flutter%20%2B%2014%20API-0D5C55)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Stars](https://img.shields.io/github/stars/rooneypinto/farol?style=social)](https://github.com/rooneypinto/farol/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

> *Made using AI agents, supervised by [Rooney Pinto](https://github.com/rooneypinto).*

**Website & interactive showcase:** [`https://rooneypinto.github.io/farol/`](https://rooneypinto.github.io/farol/) · **Source:** [`docs/index.html`](./docs/index.html) · **Português:** [`README.pt.md`](./README.pt.md) · **Documentation:** [Product](docs/PRODUCT.md) · [Architecture](docs/ARCHITECTURE.md) · [Trust model](docs/TRUST_MODEL.md) · [Language guide](docs/LANGUAGE_GUIDE.md) · [Roadmap](ROADMAP.md)

Farol is an open-source daily news briefing app: it selects a calm, personal
briefing for the day, shows where each story comes from, explains the evidence
behind a risk signal instead of pretending to issue truth verdicts, and reads
the briefing aloud with the device's native voice.

One Flutter codebase targets **iOS, Android, macOS and Windows**.

> [!IMPORTANT]
> **Honest status.** The repository now ships two things: a polished Flutter
> client (M0) and a **reference RSS ingestion + briefing API** (M1). The app
> runs on bundled fictional demo content, or on real stories when built with
> `--dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000`. Live stories are
> explicitly labelled **"Não avaliado"**: the trust pipeline (fact-check
> matching, calibrated risk) is still M2. There is no production deployment
> yet. Every demo source, story and fact-check is fictional and uses reserved
> `.example` domains. See the [roadmap](ROADMAP.md).

## App views

![Farol on desktop with live RSS stories](docs/assets/screenshots/desktop-live.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile-live.png" width="360" alt="Farol on a phone with live RSS stories" />
</p>

## Why Farol?

Feeds optimise for attention. "Fake news detectors" often reduce trust to an
opaque score. Farol takes a different route:

- **A briefing, not a feed.** A small set of stories chosen for your topics,
  ordered by relevance, freshness and corroboration.
- **Provenance by default.** Outlet, domain and publication date are always visible
  and the original article is one tap away.
- **Evidence over verdict.** Each story carries an explainable risk signal:
  `low`, `uncertain`, `high` or `unassessed`, with the facts we know, the
  facts we do not know, and the date of the assessment. It is never presented
  as a truth machine.
- **Audio is first-class.** Listen to the daily summary or a single article
  using on-device text-to-speech, with speed control. No audio leaves the
  device.
- **Calm and private by default.** No account, no ads, no tracking. Your
  preferences live on your device.

## What works today

| | Status |
|---|---|
| Responsive mobile and desktop UI (two-pane desktop layout) | ✅ |
| Daily briefing with ranked stories and a summary hero | ✅ |
| Provenance: source, domain, recency, reading time, source link | ✅ |
| Explainable trust panel: status, risk level, evidence, method warning | ✅ |
| Preferences: topics, muted sources, voice speed, light/dark/system theme | ✅ (stored locally) |
| On-device text-to-speech: briefing, article playback, pause/resume/stop | ✅ (`flutter_tts`) |
| Bundled demo stories, outlets and fact-checks, clearly marked as fictional | ✅ |
| Live RSS ingestion from 5 public pt-PT feeds, canonical-URL dedupe and lexical story clusters | ✅ reference API |
| FastAPI service: ranked briefing, story detail, sources, source health, `unassessed` trust metadata | ✅ 14 API tests |
| Flutter HTTP repository with automatic fallback to labelled demo content | ✅ (`--dart-define=FAROL_API_BASE_URL=…`) |
| Automated Flutter tests (domain, state, API parsing, mobile + desktop widget tests) | ✅ 20 tests |
| Branding: original icon, editorial typography, light/dark themes | ✅ |
| Real trust pipeline (fact-check matching, calibrated risk), accounts, notifications | ⏳ [Roadmap](ROADMAP.md) |
| Store/installer releases | ⏳ [Roadmap](ROADMAP.md) |

## Quick start

Requirements: a recent stable **Flutter SDK** (the app currently declares Dart
`^3.12.2`). Use the platform toolchains for the targets you want:

- iOS/macOS: macOS with Xcode and CocoaPods
- Android: Android Studio / Android SDK
- Windows: Visual Studio 2022 with "Desktop development with C++"
- Tests and the demo itself run on any supported host.

```bash
git clone https://github.com/rooneypinto/farol.git
cd farol/app

flutter pub get
flutter run          # choose a connected device, or -d macos / -d ios / -d android / -d windows
```

Checks used by CI:

```bash
cd farol/app
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Try the **Ouvir briefing** button in the hero, or open a story and use the
**Ouvir** dock. The demo feed, sources and fact-checks are fictional; the
`DEMO` pill is visible throughout.

### Run with real stories (M1 reference API)

Requires Python 3.11+. See [services/api/README.md](services/api/README.md)
for source notes, scheduling and API details.

```bash
# Terminal 1 — fetch the public RSS feeds and start the API
cd services/api
python3.11 -m venv .venv && source .venv/bin/activate
pip install -e ".[dev]"
python -m farol_api.ingest
uvicorn farol_api.main:create_app --factory --host 127.0.0.1 --port 8000

# Terminal 2 — point the Flutter app at it
cd app
flutter run --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

The Android emulator reaches the host at `http://10.0.2.2:8000`; use a LAN
address or an HTTPS tunnel for physical devices. Local HTTP is allowed only
in debug builds. Without the dart-define the app runs on demo content; if a
configured API is unreachable it falls back to demo content and keeps the
`DEMO` label visible.

API checks:

```bash
cd services/api
ruff check .
ruff format --check .
python -m pytest
```

## Architecture at a glance

```
┌──────────────────────────── Flutter app ───────────────────────────┐
│  Presentation   briefing · story detail · preferences              │
│  State          FarolAppState (ChangeNotifier)                     │
│  Domain         models · ranking rules · preferences               │
│  Data           BriefingRepository → API repo → demo fallback      │
│  Services       SpeechService → native TTS · shared_preferences    │
└────────────────────────────────────────────────────────────────────┘
                         │ GET /v1/briefings/today
                         ▼
┌──────────────── services/api — M1 reference ────────────────────────┐
│  FastAPI · SQLite · httpx · feedparser                             │
│  public RSS feeds → normalise → canonical-URL dedupe → clusters    │
│  ranking by topics, freshness and corroboration                    │
│  trust metadata: unassessed / unverified (M2 pipeline pending)     │
└────────────────────────────────────────────────────────────────────┘
```

The client is deliberately built behind boundaries (`BriefingRepository`,
`PreferencesStore`, `SpeechService`), which is how the M1 HTTP repository and
the demo fallback coexist without UI changes. See
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full target picture,
including the proposed production API contract.

### Project layout

```
farol/
├── app/                      Flutter application (all four platforms)
│   ├── lib/
│   │   ├── core/             theme, labels and dates
│   │   ├── data/             API + demo repositories, preferences store
│   │   ├── domain/           models, ranking, preferences, repository ports
│   │   ├── services/         native TTS service
│   │   ├── state/            application state and use cases
│   │   └── ui/               briefing, article, preferences, widgets
│   ├── assets/               fonts (OFL), brand icons
│   └── test/                 unit + widget tests
├── assets/                   README hero, logo and social preview
├── docs/                     product, architecture, trust model, privacy, website
├── services/api/             reference RSS ingestion + FastAPI service (M1)
├── tools/                    brand/social image generators and language checks
├── ROADMAP.md                milestones, acceptance criteria and non-goals
└── .github/                  CI, issue and PR templates
```

## The trust model in one minute

Farol does **not** output "this is 73% fake". The app already shows how the
assessment is presented:

| Risk signal | Meaning in the product | Demo example |
|---|---|---|
| `Não avaliado` | Real M1 story with no trust assessment yet — neutral, never a judgement | live RSS stories |
| `Risco baixo` | Central facts are corroborated by multiple independent outlets and/or official documents | EU energy agreement |
| `Incerto` | Source exists but independent verification is missing, or the story is a rumour/preprint | AI summarisation app claims |
| `Risco elevado` | A central claim is disputed by fact-checkers, or the story relies on anonymous social posts and sensational framing | viral Arctic ice video |

Each assessment includes an explicit status (`Factos corroborados`, `Sem
verificação independente`, `Contestado por fact-checkers`, `Opinião`), the
evidence list, the time of the check and the warning that it is an automatic,
explicable indicator — not a verdict. Read the full policy, evaluation plan
and ethics in [docs/TRUST_MODEL.md](docs/TRUST_MODEL.md).

## Roadmap

- **M0 — Open-source prototype** ✅: demo app across mobile and desktop,
  provenance, trust panel, preferences, TTS, tests, CI and documentation.
- **M1 — Real feeds and reference API** 🟡: public RSS ingestion from 5 pt-PT
  sources, normalisation, canonical-URL deduplication, lexical story clusters,
  ranking, source health, Flutter HTTP repository with fallback, 14 API tests.
  Remaining: Postgres/pgvector adapter, licensed news API, health dashboard UI
  and production hardening.
- **M2 — Trust layer**: fact-check matching, corroboration, reputation lists,
  human review and published methodology.
- **M3 — Audio & briefing**: daily push notification, audio briefing queue,
  offline saved stories, cloud voice option with cached audio.
- **M4 — Release**: store packaging, desktop installers, accessibility audit,
  privacy review.

Details, acceptance criteria and non-goals are in
[ROADMAP.md](ROADMAP.md).

## Contributing

Ideas, bug reports and pull requests are welcome — especially from people who
care about trustworthy news, explainable AI, accessibility and design. Start
with [CONTRIBUTING.md](CONTRIBUTING.md), our
[Code of Conduct](CODE_OF_CONDUCT.md) and the
[good first issues](https://github.com/rooneypinto/farol/labels/good%20first%20issue).

If you are changing the trust model, remember the project rule: **never ship
an unexplained news label**. Evidence first, verdict never.

## Licence, content and acknowledgements

The source code is released under the [MIT License](LICENSE). Fonts are
**Newsreader** and **Inter**, licensed under the SIL Open Font License (see
`app/assets/fonts/*-OFL.txt`). The Farol name, icon and original demo content
were created for this project. Third-party feeds, images and fact-checks keep
their own licences and must be used with permission.

## Demo Data Notice

> [!WARNING]
> All sample stories, outlets and fact-checks in the repository are fictional
> and use `.example` domains. They exist to exercise the UI and the trust
> model — not to report real events or judge real outlets. Live RSS stories
> come from public publisher feeds and are shown as **"Não avaliado"** until
> the M2 trust pipeline exists.

---

**If Farol helps you stay informed, consider giving it a ⭐ on GitHub — and
open an issue with an idea, a source or an accessibility improvement.**

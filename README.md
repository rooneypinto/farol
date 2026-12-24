<p align="center">
  <img src="./assets/preview.svg" alt="Farol — your daily briefing, with provenance, context and voice." width="100%" />
</p>

# Farol — Your daily briefing, with provenance, context and voice

> **A free, open-source, privacy-first daily news briefing app** for iOS,
> Android, macOS, Windows and the web. Real RSS stories, provenance at a
> glance, explainable trust signals, text-to-speech and a calm
> interface — with no account, ads or tracking. Interface in **PT, EN, FR,
> ES, DE and LB**.

[![CI](https://github.com/rooneypinto/farol/actions/workflows/ci.yml/badge.svg)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Release v0.6.1](https://img.shields.io/badge/Release-v0.6.1-10b981.svg)](https://github.com/rooneypinto/farol/releases/latest)
[![Website](https://img.shields.io/badge/Website-Interactive%20showcase-8b5cf6?logo=githubpages&logoColor=white)](https://rooneypinto.github.io/farol/)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Windows-5eead4.svg)](#quick-start)
[![Languages](https://img.shields.io/badge/Languages-PT%20%7C%20EN%20%7C%20FR%20%7C%20ES%20%7C%20DE%20%7C%20LB-a78bfa.svg)](#languages)
[![Flutter](https://img.shields.io/badge/Built%20with-Flutter-0D5C55?logo=flutter&logoColor=white)](https://flutter.dev)
[![Privacy: local-first](https://img.shields.io/badge/Privacy-local--first-34d399.svg)](docs/PRIVACY.md)
[![Tests: 58](https://img.shields.io/badge/Tests-38%20Flutter%20%2B%2020%20API-0D5C55)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Stars](https://img.shields.io/github/stars/rooneypinto/farol?style=social)](https://github.com/rooneypinto/farol/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**Install the app:** [`https://rooneypinto.github.io/farol/app/`](https://rooneypinto.github.io/farol/app/) · **Website:** [`https://rooneypinto.github.io/farol/`](https://rooneypinto.github.io/farol/) · **Source:** [`docs/index.html`](./docs/index.html) · **Português:** [`README.pt.md`](./README.pt.md) · **Documentation:** [Install guide](docs/INSTALL.md) · [Curated sources](docs/SOURCES.md) · [Product](docs/PRODUCT.md) · [Architecture](docs/ARCHITECTURE.md) · [Trust model](docs/TRUST_MODEL.md) · [Language guide](docs/LANGUAGE_GUIDE.md) · [Weather](docs/WEATHER.md) · [Roadmap](ROADMAP.md)

Farol is an open-source daily news briefing app: it selects a calm, personal
briefing for the day, shows where each story comes from, explains the evidence
behind a risk signal instead of pretending to issue truth verdicts, and reads
the briefing aloud with the device's native voice.

One Flutter codebase targets **iOS, Android, macOS, Windows and the web**.

> [!IMPORTANT]
> **Honest status.** The repository ships a polished Flutter client (M0), a
> **reference RSS ingestion + briefing API** (M1), an **installable web app
> (PWA)** on GitHub Pages, and unsigned Android, Windows and macOS builds
> produced by GitHub Actions. The app runs on bundled fictional demo content,
> or on real stories when built with
> `--dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000`. The hosted PWA
> reads a static M1 snapshot refreshed every hour. The briefing is sourced from
> **60 curated public feeds across six languages**; choosing a language selects
> that language's source set. Native release builds point at the same hosted
> snapshot, so they also get live curated stories. Live stories are
> explicitly labelled **"Não avaliado"**: the trust pipeline (fact-check
> matching, calibrated risk) is still M2. There is no hosted API or signed
> store release yet. Every demo source, story and fact-check is fictional and
> uses reserved `.example` domains. See the [roadmap](ROADMAP.md).

## App views

![Farol on desktop with live RSS stories](docs/assets/screenshots/desktop-live.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile-live.png" width="360" alt="Farol on a phone with live RSS stories" />
</p>

## Install in seconds

The **installable web app (PWA)** is the fastest route: open
<https://rooneypinto.github.io/farol/app/> and choose **Install app** (Chrome
or Edge), **Add to Dock** (Safari on macOS), **Install app** from the browser
menu (Android) or **Share → Add to Home Screen** (iPhone/iPad). It also works
on desktop Linux. No build tools, account or store are needed.

| Platform | One-step download | Notes |
|---|---|---|
| **Web / PWA** | [Open the web app](https://rooneypinto.github.io/farol/app/) | Works on iOS, Android, macOS, Windows, Linux |
| **Android** | [Farol-android.apk](https://github.com/rooneypinto/farol/releases/latest/download/Farol-android.apk) | Open the APK; allow installation from unknown apps if asked |
| **Windows x64** | [Farol-windows-x64.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-windows-x64.zip) | Extract the ZIP and run `Farol.exe` |
| **macOS universal** | [Farol-macos-universal.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-macos-universal.zip) | Apple Silicon + Intel; choose **Open** if macOS warns |
| **iPhone / iPad** | [Open the web app](https://rooneypinto.github.io/farol/app/) → Share → Add to Home Screen | Native App Store release is on the roadmap |

The native builds are generated from source by GitHub Actions on each release
and are **unsigned**: Android may ask for permission and macOS may show a
Gatekeeper warning. Verify them against the
[`SHA256SUMS.txt`](https://github.com/rooneypinto/farol/releases/latest/download/SHA256SUMS.txt)
published with the release. Step-by-step instructions for every platform are
in [docs/INSTALL.md](docs/INSTALL.md).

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
  using native text-to-speech on mobile/desktop or the browser's built-in
  voices on the web, with speed control. Farol does not send audio to a server.
- **Calm and private by default.** No account, no ads, no tracking. Your
  preferences live on your device.

## What works today

| | Status |
|---|---|
| Responsive mobile and desktop UI (two-pane desktop layout) | ✅ |
| Daily briefing with ranked stories and a summary hero | ✅ |
| Provenance: source, domain, recency, reading time, source link | ✅ |
| Explainable trust panel: status, risk level, evidence, method warning | ✅ |
| Preferences: 17 shared topics, muted sources, voice speed (0.75×–2×), saved local voice, language, light/dark/system theme | ✅ (stored locally) |
| Six interface languages: PT, EN, FR, ES, DE, LB — system detection and in-app switch | ✅ (demo content translated too) |
| Shared 17-topic taxonomy in every language, including AI, mental health, music, entertainment & TV, gaming, history and LGBTQ+ | ✅ fixed/canonical list |
| Website in the same six languages: auto-detect, persisted picker, localized demo and docs copy, light/dark/system theme | ✅ |
| Text-to-speech: briefing, article playback, pause/resume/stop, saved speed and best local voice choice; the article dock opens **Voz e velocidade** inline | ✅ native `flutter_tts` + web SpeechSynthesis service |
| Bundled demo stories, outlets and fact-checks, clearly marked as fictional | ✅ |
| Weather sidebar: current conditions, feels-like, today + four-day forecast, wind/gusts, barometer, humidity, air quality, pollen, fire risk and derived hazard indicators | ✅ Open-Meteo (see [WEATHER.md](docs/WEATHER.md)) |
| Source country shown next to every source label (e.g. SIC Notícias - Portugal, G1 (Globo) - Brasil) | ✅ API `countryCode` |
| Curated quality sources: 60 public feeds in PT, EN, FR, ES, DE and LB; language-specific source sets | ✅ [source list](docs/SOURCES.md) |
| Live RSS ingestion, language-aware clustering, canonical-URL dedupe | ✅ reference API |
| FastAPI service: ranked briefing, language routes, sources, source health, `unassessed` trust metadata | ✅ 20 API tests |
| Flutter HTTP repository with automatic fallback to labelled demo content | ✅ (`--dart-define=FAROL_API_BASE_URL=…`) |
| Automated Flutter tests (domain, state, API parsing, localization parity, mobile + desktop widget tests) | ✅ 38 tests |
| Installable web app (PWA) on GitHub Pages; static M1 briefing refreshed hourly | ✅ [Open app](https://rooneypinto.github.io/farol/app/) |
| Unsigned direct downloads: Android APK, Windows x64 ZIP, macOS universal ZIP, SHA256SUMS | ✅ [Latest release](https://github.com/rooneypinto/farol/releases/latest) |
| Branding: original icon, editorial typography, light/dark themes; app footer with licence, local-first note and AI attribution | ✅ |
| Real trust pipeline (fact-check matching, calibrated risk), accounts, notifications | ⏳ [Roadmap](ROADMAP.md) |
| Signed App Store / Play Store releases and notarized installers | ⏳ [Roadmap](ROADMAP.md) |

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

### Web build

The same Flutter code builds the PWA served at `/farol/app/`:

```bash
cd app
flutter run -d chrome
flutter build web --release --no-web-resources-cdn --base-href=/farol/app/ \
  --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

Point the base URL at a local API while developing; the Pages workflow refreshes
a static briefing JSON into the deployed app every hour. Release builds pass
the hosted app base URL so Android, Windows and macOS installs use the same
curated snapshot. See [docs/INSTALL.md](docs/INSTALL.md) for the installation
routes.

## Languages

Farol speaks the same six languages as the rest of the project family:

| Code | Language | Interface | Demo data | Voice |
|---|---|---|---|---|
| `pt` | Português (pt-PT) | ✅ | ✅ | `pt-PT`, with `pt-BR` fallback |
| `en` | English (en-GB) | ✅ | ✅ | `en-GB`, with `en-US` fallback |
| `fr` | Français | ✅ | ✅ | `fr-FR`, with `fr-CA` fallback |
| `es` | Español | ✅ | ✅ | `es-ES`, with `es-MX` fallback |
| `de` | Deutsch | ✅ | ✅ | `de-DE`, with `de-AT` fallback |
| `lb` | Lëtzebuergesch | ✅ | ✅ | `lb-LU`, with `de-DE` fallback |

The language follows the device when it is one of the six, and European
Portuguese otherwise. You can switch at any time in **Preferences → Language**;
or from the language menu on the briefing screen. The choice is stored locally.
Choosing a language also switches the source set: navigation, trust labels,
dates, relative times, preferences, the demo stories and their fact-check
evidence are all translated, and the text-to-speech voice and briefing script
follow the selected language. Real RSS headlines and summaries stay in the
publisher's language.

| Language | Curated sources |
|---|---|
| PT | Público, Expresso, Observador, RTP Notícias, ECO, Jornal de Negócios, BBC Brasil, SIC Notícias, Estadão, G1 (Globo), Folha de S.Paulo, CNN Brasil |
| EN | The Guardian, BBC News, Financial Times, The Economist, The New York Times, The Washington Post, Politico, The Atlantic, WIRED, Nature, NPR, Al Jazeera English, CNBC |
| FR | Le Monde, Le Figaro, Le Point, France 24, Euronews France, RFI, L'Express, Mediapart, Courrier international, L'essentiel |
| ES | El País, El Mundo, La Vanguardia, elDiario.es, ABC, El Confidencial, El Español, infoLibre |
| DE | DER SPIEGEL, DIE ZEIT, FAZ, Süddeutsche Zeitung, tagesschau, WELT, n-tv, STERN, Frankfurter Rundschau, heise online, Tageblatt, Luxemburger Wort, Reporter.lu |
| LB | RTL Lëtzebuerg · National, International, Headlines and Sport |

The six groups contain 60 feeds: 12 PT, 13 EN, 10 FR, 8 ES, 13 DE and 4 LB. The PT group includes Brazilian Portuguese publications; the FR and DE groups include Luxembourg outlets publishing in French or German.

The list is reviewed in [docs/SOURCES.md](docs/SOURCES.md); all 60 feeds were
verified against the production ingestion code. There is no arbitrary web
search or unvetted publisher: the app fetches the online public feeds of this
curated list, and each briefing never mixes languages.

Flutter does not bundle Luxembourgish framework strings, so the rare system Material
labels use the English fallback while Farol's own copy is in Lëtzebuergesch.
The six maps are checked for key and placeholder parity in
`app/test/l10n_test.dart`. See [docs/LANGUAGE_GUIDE.md](docs/LANGUAGE_GUIDE.md).

## Architecture at a glance

```
┌──────────────────────────── Flutter app ───────────────────────────┐
│  Presentation   briefing · story detail · preferences              │
│  State          FarolAppState (ChangeNotifier)                     │
│  Domain         models · ranking rules · preferences               │
│  Data           BriefingRepository → API repo → demo fallback      │
│  Services       SpeechService → native TTS · shared_preferences    │
└────────────────────────────────────────────────────────────────────┘
                         │ GET /v1/briefings/{language}/today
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
│   │   ├── core/             theme and compatible Material imports
│   │   ├── data/             API + demo repositories, preferences store
│   │   ├── domain/           models, ranking, preferences, repository ports
│   │   ├── l10n/             six-language string tables + delegates
│   │   ├── services/         native TTS service
│   │   ├── state/            application state and use cases
│   │   └── ui/               briefing, article, preferences, widgets
│   ├── assets/               fonts (OFL), brand icons
│   ├── web/                  PWA shell, manifest and icons
│   └── test/                 unit + widget tests
├── assets/                   README hero, logo and social preview
├── docs/                     product, architecture, trust model, privacy, website
├── services/api/             reference RSS ingestion + FastAPI service (M1)
├── tools/                    brand/social image generators and language checks
├── ROADMAP.md                milestones, acceptance criteria and non-goals
└── .github/                  CI, Pages, release workflows, issue/PR templates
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
- **M1 — Real feeds and reference API** 🟡: public RSS ingestion from 60 curated
  sources across six languages, language filtering, language-aware lexical
  story clusters, ranking, source health, Flutter HTTP repository with
  fallback, 20 API tests.
  Remaining: Postgres/pgvector adapter, licensed news API, health dashboard UI
  and production hardening.
- **M2 — Trust layer**: fact-check matching, corroboration, reputation lists,
  human review and published methodology.
- **M3 — Audio & briefing**: daily push notification, audio briefing queue,
  offline saved stories, cloud voice option with cached audio.
- **M4 — Release**: signed store packaging and notarized installers,
  accessibility audit, privacy review. (Installable PWA and unsigned Android,
  Windows and macOS builds are available now.)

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

## License, content and acknowledgements

The source code is released under the [MIT License](LICENSE). Fonts are
**Newsreader** and **Inter**, licensed under the SIL Open Font License (see
`app/assets/fonts/*-OFL.txt`). The Farol name, icon and original demo content
were created for this project. Third-party feeds, images and fact-checks keep
their own licences and must be used with permission.

*Made using AI agents, supervised by [Rooney Pinto](https://github.com/rooneypinto).*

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

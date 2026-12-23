<div align="center">

<img src="docs/assets/icon.png" width="104" alt="Farol app icon" />

# Farol

**Your daily briefing, with provenance, context and voice.**

[Português](README.pt.md) · [Product](docs/PRODUCT.md) · [Architecture](docs/ARCHITECTURE.md) · [Trust model](docs/TRUST_MODEL.md) · [Roadmap](docs/ROADMAP.md)

[![License: MIT](https://img.shields.io/badge/license-MIT-0D5C55)](LICENSE)
[![Flutter](https://img.shields.io/badge/built%20with-Flutter-0D5C55)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platforms-iOS%20%C2%B7%20Android%20%C2%B7%20macOS%20%C2%B7%20Windows-0D5C55)](#quick-start)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-C87F27)](CONTRIBUTING.md)

</div>

Farol is an open-source daily news briefing app: it selects a calm, personal
briefing for the day, shows where each story comes from, explains the evidence
behind a risk signal instead of pretending to issue truth verdicts, and reads
the briefing aloud with the device's native voice.

One Flutter codebase targets **iOS, Android, macOS and Windows**.

> [!IMPORTANT]
> **Honest status.** This repository is a polished, fully testable **product
> prototype** that runs offline with clearly labelled demo content. It has no
> live news ingestion, no real fact-checking and no production backend yet.
> Every source, story and fact-check in the demo is fictional and uses
> reserved `.example` domains. The next milestones are described in the
> [roadmap](docs/ROADMAP.md).

![Farol on desktop](docs/assets/screenshots/desktop.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile.png" width="360" alt="Farol on a phone" />
</p>

## Why Farol?

Feeds optimise for attention. "Fake news detectors" often reduce trust to an
opaque score. Farol takes a different route:

- **A briefing, not a feed.** A small set of stories chosen for your topics,
  ordered by relevance, freshness and corroboration.
- **Provenance by default.** Outlet, domain, author/date are always visible
  and the original article is one tap away.
- **Evidence over verdict.** Each story carries an explainable risk signal:
  `low`, `uncertain` or `high`, with the facts we know, the facts we do not
  know, and the date of the assessment. It is never presented as a truth
  machine.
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
| Demo content repository, clearly marked as fictional | ✅ |
| Automated tests (domain, state, mobile + desktop widget tests) | ✅ 14 tests |
| Branding: original icon, editorial typography, light/dark themes | ✅ |
| Live news ingestion, accounts, notifications, real trust pipeline | ⏳ [Roadmap](docs/ROADMAP.md) |
| Store/installer releases | ⏳ [Roadmap](docs/ROADMAP.md) |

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

## Architecture at a glance

```
┌────────────────────────── Flutter app ───────────────────────────┐
│  Presentation   briefing · story detail · preferences             │
│  State          FarolAppState (ChangeNotifier)                   │
│  Domain         models · ranking rules · preferences             │
│  Data           BriefingRepository → demo repo (future API)      │
│  Services       SpeechService → native TTS · shared_preferences  │
└───────────────────────────────────────────────────────────────────┘
                              │ future
                              ▼
        Ingestion workers → dedupe / story clusters
        Trust pipeline (fact-check APIs, corroboration, reputation)
        API + Postgres/pgvector → daily briefing per user
```

The client was deliberately built behind boundaries (`BriefingRepository`,
`PreferencesStore`, `SpeechService`) so real feeds and a hosted trust
pipeline can be plugged in without rewriting the UI. See
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full picture, including
the proposed API contract.

### Project layout

```
farol/
├── app/                      Flutter application (all four platforms)
│   ├── lib/
│   │   ├── core/             theme, labels and dates
│   │   ├── data/             demo repository, preferences store
│   │   ├── domain/           models, ranking, preferences, repository ports
│   │   ├── services/         native TTS service
│   │   ├── state/            application state and use cases
│   │   └── ui/               briefing, article, preferences, widgets
│   ├── assets/               fonts (OFL), brand icons
│   └── test/                 unit + widget tests
├── docs/                     product, architecture, trust model, privacy, roadmap
├── tools/                    brand icon generator
└── .github/                  CI, issue and PR templates
```

## The trust model in one minute

Farol does **not** output "this is 73% fake". The prototype already renders
the shape of the eventual assessment:

| Risk signal | Meaning in the product | Demo example |
|---|---|---|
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
- **M1 — Real feeds**: licensed ingestion, normalization, deduplication and
  story clusters.
- **M2 — Trust layer**: fact-check matching, corroboration, reputation lists,
  human review and published methodology.
- **M3 — Audio & briefing**: daily push notification, audio briefing queue,
  offline saved stories, cloud voice option with cached audio.
- **M4 — Release**: store packaging, desktop installers, accessibility audit,
  privacy review.

Details, acceptance criteria and non-goals are in
[docs/ROADMAP.md](docs/ROADMAP.md).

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
their own licenses and must be used with permission.

> **Demo data notice:** all sample stories, outlets and fact-checks in the
> repository are fictional and use `.example` domains. They exist to exercise
> the UI and the trust model, not to report real events or judge real outlets.

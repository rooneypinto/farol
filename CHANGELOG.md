# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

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

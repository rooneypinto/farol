# Roadmap

Status as of the initial public release. Each milestone lists concrete
deliverables and acceptance criteria. Nothing here is a promise of a date;
this is an open-source project and priorities are discussed in issues.

## M0 — Open-source prototype ✅

**Delivered**

- Flutter app for iOS, Android, macOS and Windows (generated native shells,
  original launcher icons, light/dark themes).
- Daily briefing UI using clearly fictional demo data.
- Story detail with provenance, trust panel, evidence, original-source link
  and on-device TTS.
- Preferences (topics, muted sources, voice rate, appearance) stored locally.
- Responsive mobile and desktop layouts.
- Unit, state and widget tests (14 tests) plus CI and documentation.

**Acceptance**: `flutter analyze` clean, `flutter test` green, app runs on a
supported local target and shows the demo end to end.

## M1 — Real content, still no trust claims

- Ingestion worker for publisher RSS and at least one licensed/news API.
- Normalize into the `Story` model: title, snippet, canonical URL, author,
  dates, language, topics.
- Dedupe by URL/hash and semantic clustering with embeddings.
- Store in Postgres + pgvector; expose `GET /v1/briefings/today`.
- Replace the demo repository with an HTTP repository behind the existing
  `BriefingRepository` interface; keep a "demo mode" switch.
- Source health dashboard and idempotent retries.
- Data licences recorded per source.

**Acceptance**: the app loads a real briefing for one locale; no article body
is stored; attribution and links are present for every story.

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
- Internationalisation (Portuguese variants, French, German, English).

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

**Acceptance**: signed builds for all four platforms, store policies met,
privacy docs updated, release notes published.

## Good first issues

- Add Portuguese pluralisation/date formatting tests.
- Improve TTS pause/resume fidelity with a platform channel wrapper.
- Add a widget test for the empty state and dark theme.
- Localise UI strings into a proper ARB/`gen_l10n` setup.
- Add a "copy source link" action and keyboard shortcuts on desktop.
- Improve icon generator or add SVG brand marks.
- Write an ADR for the future trust API.

## Non-goals

- Building a general social network or comment section.
- Publishing full articles or bypassing paywalls.
- Automatic production labelling of outlets as "fake".
- Tracking users or selling data.

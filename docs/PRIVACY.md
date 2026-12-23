# Privacy

## Current prototype (M0)

- **No account, no analytics, no ads, no tracking.**
- Preferences (topics, muted sources, speech rate, theme) are stored locally
  with `shared_preferences` under the key `farol.preferences.v1`.
- Text-to-speech runs on the device through the platform engine. No audio is
  sent to a server.
- The demo content is bundled offline. Opening a story link launches the
  system browser with an external URL; that browser has its own privacy
  policy.
- The app does not request location, contacts, microphone or notifications
  in this prototype.

To erase local data: clear the app's storage (mobile) or uninstall it, or
remove the preferences key via a developer build.

## When the production backend is added (M1+)

Data map:

| Data | Why | Where | Retention |
|---|---|---|---|
| Preferences (topics, muted sources, language, audio speed) | Personalised briefing | Device first; optionally synced to account | Until deleted |
| Reading/listening history | Optional continuity and recommendations | Only if analytics/account enabled | Configurable, default off |
| Device push token | Daily briefing notification | Server if notifications enabled | Until disabled |
| Feedback reports | Corrections and quality | Server | 24 months, content may include a story id only |
| Story metadata | Briefing | Server cache | Per publisher licence; default 30 days |
| Server logs | Security and reliability | Server | 30 days, IP minimised |

Principles:

- **Opt-in**: analytics, crash reporting and notifications are off until
  explicitly enabled; the app must remain usable without them.
- **Data minimisation**: no precise location, no contacts, no advertising id.
- **User controls**: export and delete account/data in-app; preferences can
  stay device-only.
- **Lawful basis (GDPR)**: contract for the service; consent for optional
  analytics and notifications; legitimate interest for security logs with
  minimisation.
- **Processors**: list subprocessors publicly before launch; use EU hosting
  where practical.
- **Security**: secrets server-side, least privilege, dependency scanning,
  encrypted transport, no third-party keys in the client.
- **TTS**: on-device by default. If a cloud voice is offered, show clearly
  that the article text is sent to the provider, and make it opt-in.
- **Children**: not directed at children under 16; no behavioural profiling.

This document is a product policy, not legal advice. A DPIA and legal review
are planned before any hosted release (M4).

Questions or requests: open a public issue for general questions, or use the
repository's private vulnerability reporting for security matters (see
[SECURITY.md](../SECURITY.md)).

# Privacy

## Current app and reference API (M0 + M1)

- **No account, no analytics, no ads, no tracking.**
- Preferences (topics, muted sources, speech rate, theme) are stored locally
  with `shared_preferences` under the key `farol.preferences.v1`.
- Text-to-speech runs on the device through the platform engine. No audio is
  sent to a server.
- Demo content is bundled offline when the app is built without an API URL.
  Opening a story link launches the system browser with an external URL; that
  browser has its own privacy policy.
- The app does not request location, contacts, microphone or notifications in
  this version.

To erase local data: clear the app's storage (mobile) or uninstall it, or
remove the preferences key via a developer build.

## Reference API (M1) and future production backend

The M1 reference service stores public story metadata (title, short summary,
canonical URL, dates, language, topics, estimated reading minutes), cluster
ids, ids of distinct source outlets per cluster and source-health rows
(HTTP status, ETag/Last-Modified, error text, item counts). It stores **no
article bodies, no user accounts, no preferences and no device identifiers**.
When the Flutter app points at a configured API it sends only a GET request
with `limit`; preferences continue to be processed and stored on the device.
If the API is unreachable the app falls back to bundled demo content.

The data map below describes the target once accounts, notifications and a
hosted production service are added:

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

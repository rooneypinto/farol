# Privacy

## Current app and reference API (M0 + M1)

- **No account, no analytics, no ads, no tracking.**
- Preferences (topics, muted sources, speech speed, saved local voice name and
  locale, theme and interface language) are stored locally with
  `shared_preferences` under the key `farol.preferences.v1`.
- Text-to-speech runs through the platform engine on native builds and the
  browser SpeechSynthesis API on the web. Farol does not send audio to a
  server. It lists local system/browser voices, prefers the best local quality
  for the selected interface language (`pt-PT`, `en-GB`, `fr-FR`, `es-ES`,
  `de-DE`, then `lb-LU` with regional or German fallbacks) and lets the user
  choose another local voice. Some browsers might use a provider cloud voice
  only as a system fallback when no local voice exists; the app itself passes
  text only to the browser speech API and never records or uploads audio.
- The installable web app (PWA) is served as static files from GitHub Pages.
  Preferences are stored in browser local storage through
  `shared_preferences`. A small first-party service worker (`sw.js`) caches
  same-origin app files and the public briefing JSON using a network-first
  fallback so the app can reopen offline; there is no third-party service. The
  app fetches
  the public briefing JSON for the selected language from the same Pages site
  and GitHub Actions refreshes the snapshots hourly. There is no hosted application
  server, account or analytics service. If the fetch fails, the app shows
  labelled demo content.
- **Weather is online and approximate.** Production builds request a
  city-level location derived from the public IP address, then ask
  Open-Meteo for the forecast, air quality and pollen. The app does not
  request GPS or device-location permission, does not store the coordinates
  or city, and keeps them only for the current session. The IP-location
  providers (`ipapi.co`, `get.geojs.io`, `ipinfo.io`, `ipwho.is`) and
  Open-Meteo receive the IP address or coordinates as part of that request.
  The sidebar offers a retry if all providers fail; no weather values are
  invented. The temperature-unit preference is stored locally with the other
  preferences. See [WEATHER.md](WEATHER.md) for the indicators and limits.
- Demo content is bundled offline when the app is built without an API URL.
  Opening a story link launches the system browser with an external URL; that
  browser has its own privacy policy.
- The app does not request device-location permission, contacts, microphone
  or notifications in this version. Weather uses an approximate IP-derived
  city, as described above.

To erase local data: clear the app's storage (mobile) or uninstall it, or
remove the preferences key via a developer build.

## Reference API (M1) and future production backend

The M1 reference service stores public story metadata (title, feed-provided excerpt,
canonical URL, dates, language, topics, estimated reading minutes), cluster
ids, ids of distinct source outlets per cluster and source-health rows
(HTTP status, ETag/Last-Modified, error text, item counts). It stores **no
article bodies, no user accounts, no preferences and no device identifiers**.
When the Flutter app points at a configured API it sends only a GET request
with `limit` and `Accept-Language`; preferences continue to be processed and
stored on the device.
If the API is unreachable the app falls back to bundled demo content.

The data map below describes the target once accounts, notifications and a
hosted production service are added:

Data map:

| Data | Why | Where | Retention |
|---|---|---|---|
| Preferences (topics, muted sources, language, audio speed, local voice) | Personalised briefing | Device first; optionally synced to account | Until deleted |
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

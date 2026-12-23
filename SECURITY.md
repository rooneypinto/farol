# Security policy

## Supported versions

The repository is currently at `0.2.x` (M0 Flutter client + M1 reference API).
Security fixes are applied to the `main` branch and the latest release only.

## Reporting a vulnerability

Please **do not open a public issue** for security problems.

Use GitHub's private vulnerability reporting:
<https://github.com/rooneypinto/farol/security/advisories/new>

Include:

- a description of the issue and its impact;
- steps to reproduce, affected platform/version;
- any proof of concept (avoid including real user data);
- your preferred contact method.

We aim to acknowledge within 5 working days and will coordinate a fix and
disclosure timeline with you. Credit is given unless you prefer otherwise.

## Scope

In scope:

- the Flutter app in `app/`;
- the reference API in `services/api/`;
- the brand icon and social preview generators in `tools/` (local tooling);
- dependency and supply-chain issues affecting the released app.

Out of scope today: production backend (does not exist yet), third-party
services, social engineering, denial-of-service testing, and reports that only
affect developer machines without impacting users.

## Current threat notes

- The Flutter client has no accounts and stores only preferences locally.
  On-device text-to-speech does not send audio to a server.
- When built with `FAROL_API_BASE_URL`, the client makes read-only `GET`
  requests to that API. It sends no preferences or device identifiers.
- The M1 reference API stores public story metadata and source-health rows in
  SQLite. It has no authentication and is intended for local/reference use;
  do not expose it publicly without HTTPS, rate limiting, restricted CORS and
  the production hardening listed in the roadmap.
- External story and fact-check links are opened in the system browser. The
  client accepts only `http`/`https` URLs; domain verification and allowlisting
  remain production tasks.
- No API keys or secrets belong in the Flutter binary. Future ingestion and
  fact-check credentials must stay server-side.

## Dependencies

Dependabot is configured for GitHub Actions and Dart/Flutter packages under
`app/`. Python dependencies for the reference API are declared in
`services/api/pyproject.toml`. Please keep the dependency surface small.

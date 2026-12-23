# Security policy

## Supported versions

The repository is currently in prototype stage (`0.1.x`). Security fixes are
applied to the `main` branch and the latest release only.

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

In scope for the current prototype:

- the Flutter app in `app/`;
- the brand icon generator in `tools/` (local tooling);
- dependency and supply-chain issues affecting the released app.

Out of scope today: production backend (does not exist yet), third-party
services, social engineering, denial-of-service testing, and reports that only
affect developer machines without impacting users.

## Current threat notes

- The demo app is offline, has no accounts and no server; it stores only
  preferences locally.
- The app opens external story/fact-check URLs in the system browser. URL
  allowlisting and domain verification will be required before live feeds
  are added.
- No API keys or secrets belong in the Flutter binary. Future ingestion and
  fact-check credentials must stay server-side.

## Dependencies

Dependabot is configured for GitHub Actions and Dart/Flutter packages under
`app/`. Please keep the dependency surface small.

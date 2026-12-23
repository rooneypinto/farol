# Contributing to Farol

Thank you for considering a contribution. Farol is an open-source project
and every improvement matters — code, design, translations, documentation,
accessibility, source suggestions and constructive criticism.

By participating you agree to the [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to help

- **Report a bug** with the bug template, steps to reproduce and platform.
- **Propose a feature** with the feature template; explain the user problem
  before the solution.
- **Pick a good first issue** — see the
  [label](https://github.com/rooneypinto/farol/labels/good%20first%20issue).
- **Review a translation** of the UI or docs. The six app languages live in
  `app/lib/l10n/translations.dart` and `demo_translations.dart`; see the
  [language guide](docs/LANGUAGE_GUIDE.md) before editing copy.
- **Review the trust model** — methodology, sources, evaluation.
- **Improve the design** — screenshots and suggestions welcome in issues.

## Development setup

Requirements are listed in the README (`Quick start`). Then:

```bash
cd app
flutter pub get
flutter run
```

Before opening a pull request:

```bash
cd app
dart format lib test
flutter analyze
flutter test
```

The same commands run in CI. A PR that changes behaviours should include a
test that fails before and passes after the change.

Backend (reference API):

```bash
cd services/api
python3.11 -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"
ruff check .
ruff format --check .
python -m pytest
```

See `services/api/README.md` for ingestion, source rules and API endpoints.

Language and style checks:

```bash
python tools/check_language.py
```

## Good pull requests

1. **Small and focused.** One problem per PR; explain the why.
2. **Tested.** Unit tests for domain/state, widget tests for UI changes.
3. **Respectful of the trust rules.** Never add an unexplained trust label.
   Changes to ranking or trust semantics must update the relevant doc:
   [docs/TRUST_MODEL.md](docs/TRUST_MODEL.md) or
   [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
4. **Demo data stays fictional.** Do not attribute invented stories,
   fact-checks or risk labels to real outlets. Use `.example` domains.
5. **Accessible.** Keep contrast, semantic labels, keyboard focus and minimum
   touch targets. Test dark mode.
6. **Licensed properly.** Fonts, images and data must be compatible with MIT
   or clearly attributed. Do not copy proprietary content.

## Language and style

Read the [language and style guide](docs/LANGUAGE_GUIDE.md) before changing
user-facing text. In short:

- the source product copy, website and demo copy use **European Portuguese
  (pt-PT)**; the app additionally ships the same six languages as the sibling
  projects — **pt, en, fr, es, de and lb**. New app copy must be added to all
  six tables in `app/lib/l10n/`; `app/test/l10n_test.dart` checks keys and
  placeholders;
- technical docs use **en-GB** spelling;
- never ship a trust label without its evidence, and keep the **Demo Data
  Notice** visible wherever fictional demo content appears;
- run `python tools/check_language.py` before opening a PR.

## Commit messages

Short imperative summary, optionally with a scope:

```
feat(briefing): add source diversity to ranking
fix(tts): fall back to pt-BR when pt-PT is unavailable
docs: clarify trust label status
```

## Project structure quick reference

| Area | Path |
|---|---|
| Flutter app | `app/lib/` |
| Tests | `app/test/` |
| Theme | `app/lib/core/` |
| Six-language tables | `app/lib/l10n/` |
| Demo data | `app/lib/data/demo_briefing_repository.dart` |
| Ranking rules | `app/lib/domain/briefing_rank.dart` |
| TTS service | `app/lib/services/speech_service.dart` |
| Reference API | `services/api/farol_api/` |
| API tests | `services/api/tests/` |
| Product/architecture docs | `docs/` |
| CI | `.github/workflows/ci.yml` |
| Pages / PWA | `.github/workflows/pages.yml`, `app/web/` |
| Native releases | `.github/workflows/release.yml` |

## Adding a news source

This needs a licensed or public feed, a clear attribution policy and a
respect for `robots.txt` and terms. Open an issue with the source name,
language, URL, licence/terms and the preferred retrieval method. Do not
scrape paywalled or login-protected pages.

## Design contributions

- Brand palette: deep teal `#0D5C55`, paper `#FAF7F1`, ink `#18212A`,
  beacon `#C87F27`.
- Typography: **Newsreader** for editorial headings, **Inter** for UI.
- Tokens live in `app/lib/core/theme.dart`; keep light and dark in sync.
- Screenshots used in the README live in `docs/assets/screenshots/`.

## Code of conduct in one line

Be kind. Critique ideas, not people. Assume good faith. See the full
[Code of Conduct](CODE_OF_CONDUCT.md).

## Licence

By contributing you agree that your work is released under the project's
[MIT License](LICENSE), unless explicitly stated otherwise.

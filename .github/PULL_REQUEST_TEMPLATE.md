## Summary

<!-- What does this change and why? -->

## Type of change

- [ ] Bug fix
- [ ] Feature / product improvement
- [ ] Design or branding
- [ ] Documentation
- [ ] Tests / tooling / CI

## How it was tested

<!-- Commands, devices/emulators, screenshots. -->

```bash
cd app
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
cd ..
python tools/check_language.py
```

## Checklist

- [ ] I read [CONTRIBUTING.md](../CONTRIBUTING.md) and the [Code of Conduct](../CODE_OF_CONDUCT.md).
- [ ] Tests were added or updated where behaviour changed.
- [ ] Demo data remains clearly fictional and uses `.example` domains.
- [ ] No unexplained news/trust labels were introduced.
- [ ] If trust semantics, ranking or architecture changed, the relevant doc in `docs/` was updated.
- [ ] No secrets, API keys or personal data are included.
- [ ] Copy follows the [language and style guide](../docs/LANGUAGE_GUIDE.md); pt-PT text and Demo Data Notice markers pass `tools/check_language.py`.
- [ ] Screenshots (if UI changed) show the dark theme as well, or the change is theme-independent.

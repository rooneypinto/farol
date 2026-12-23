# Farol app

The Flutter client for [Farol](../README.md). It targets iOS, Android, macOS
and Windows from one codebase.

```bash
flutter pub get
flutter run
```

To use real stories from the reference API instead of the demo:

```bash
flutter run --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

Without the dart-define the app runs on fictional demo content. If a
configured API is unreachable, it falls back to demo content and keeps the
`DEMO` labels.

Useful checks:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Project-wide docs:

- [Product brief](../docs/PRODUCT.md)
- [Architecture](../docs/ARCHITECTURE.md)
- [Trust model](../docs/TRUST_MODEL.md)
- [Roadmap](../docs/ROADMAP.md)

All demo stories, sources and fact-checks are fictional and use `.example`
domains. See the root README for the full status and licence information.

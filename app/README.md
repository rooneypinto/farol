# Farol app

The Flutter client for [Farol](../README.md). It targets iOS, Android, macOS,
Windows and the web from one codebase, and its interface is available in
Portuguese, English, French, Spanish, German and Luxembourgish.
Selecting a language also selects the curated quality-source set for that
language; see [docs/SOURCES.md](../docs/SOURCES.md).

```bash
flutter pub get
flutter run
```

To run the web app or build the installable PWA:

```bash
flutter run -d chrome
flutter build web --release --no-web-resources-cdn --base-href=/farol/app/
```

To use real stories from the reference API instead of the demo:

```bash
flutter run --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

Without the dart-define the app runs on fictional demo content. If a
configured API is unreachable, it falls back to demo content and keeps the
`DEMO` labels.

The web build uses a browser SpeechSynthesis implementation (`WebSpeechService`)
so pause, resume and stop work in the PWA; native builds use `flutter_tts`.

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
- [Install guide](../docs/INSTALL.md)
- [Language guide](../docs/LANGUAGE_GUIDE.md)
- [Roadmap](../ROADMAP.md)

All demo stories, sources and fact-checks are fictional and use `.example`
domains. See the root README for the full status and licence information.

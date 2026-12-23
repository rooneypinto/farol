# Install Farol

Farol can be installed in seconds on every major platform. The easiest route
is the **installable web app (PWA)**; native builds are also attached to every
release for Android, Windows and macOS.

## Choose your route

| You use | Easiest route | Download |
|---|---|---|
| iPhone, iPad | Web app → Share → **Add to Home Screen** | [Open the web app](https://rooneypinto.github.io/farol/app/) |
| Android | PWA, or install the APK | [Web app](https://rooneypinto.github.io/farol/app/) · [Farol-android.apk](https://github.com/rooneypinto/farol/releases/latest/download/Farol-android.apk) |
| Windows | PWA, or extract the ZIP and run `Farol.exe` | [Web app](https://rooneypinto.github.io/farol/app/) · [Farol-windows-x64.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-windows-x64.zip) |
| macOS | PWA, or open the universal app | [Web app](https://rooneypinto.github.io/farol/app/) · [Farol-macos-universal.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-macos-universal.zip) |
| Linux | Web app in Chrome, Chromium or Edge | [Open the web app](https://rooneypinto.github.io/farol/app/) |

All routes give you the same six-language interface, voice reading and demo
data. The web app and native release builds receive real public-RSS stories
from a static M1 snapshot refreshed hourly by GitHub Actions. Choosing a
language changes the source set: only curated publications in that language
are used.

## Option 1 — Install the web app (recommended)

1. Open <https://rooneypinto.github.io/farol/app/>.
2. Install it:
   - **iPhone or iPad (Safari):** Share → **Add to Home Screen**.
   - **Android (Chrome):** browser menu → **Install app** or **Add to Home
     screen**.
   - **macOS (Safari 17 or later):** File → **Add to Dock**.
   - **macOS, Windows or Linux (Chrome or Edge):** the install icon in the
     address bar, or browser menu → **Install app**.
3. Launch **Farol** from your home screen, Dock or applications launcher.

No Flutter SDK, account or store is required. The app opens in its own window
without browser chrome, supports light and dark themes, and keeps preferences
on the device.

Choose the language from the menu on the briefing screen or the first card in
**Preferences**. Changing language switches both the interface and the curated
source set for that language. The full reviewed list is in [SOURCES.md](SOURCES.md).

The first launch needs a network connection to fetch the latest briefing
snapshot. If that request fails, Farol stays honest and falls back to its
clearly labelled fictional demo content. A small service worker (`web/sw.js`)
registers for installability and caches the shell with a network-first
fallback, so an already-loaded app can still reopen offline. Offline saved
articles and guaranteed offline updates are on the roadmap. App assets are
self-hosted (CanvasKit included, no CDN).

## Option 2 — Android APK

1. On your phone, open
   [Farol-android.apk](https://github.com/rooneypinto/farol/releases/latest/download/Farol-android.apk).
2. When Android asks, allow installation from this source (Settings → Apps →
   Special app access → Install unknown apps → your browser → Allow).
3. Open the downloaded file and tap **Install**. If Play Protect shows a
   warning about an unknown developer, choose **Install anyway**.

The APK is built from source by GitHub Actions and signed with the Android
debug key so it can be installed directly. It is not a Play Store release yet;
the Play Store and a proper release signing key are on the roadmap. Uninstall
it like any other Android app (long-press the icon → App info → Uninstall).

## Option 3 — Windows

1. Download
   [Farol-windows-x64.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-windows-x64.zip).
2. Right-click the ZIP → **Extract All**. Keep the whole folder together.
3. Open the folder and run **Farol.exe** (not the files inside `data`).
4. If Windows SmartScreen appears, choose **More info → Run anyway**.

There is no installer and no registry change: uninstalling is deleting the
extracted folder. To pin Farol, right-click `Farol.exe` → **Pin to Start** or
**Send to desktop (create shortcut)**.

## Option 4 — macOS

1. Download
   [Farol-macos-universal.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-macos-universal.zip).
2. Double-click the ZIP to extract it, then open **Farol.app**.
3. On first launch, if macOS offers to open the app downloaded from the
   internet, confirm **Open**. If the app is blocked, open **System Settings →
   Privacy & Security → Open Anyway**, or right-click `Farol.app` and choose
   **Open**.
4. Optionally drag `Farol.app` into **Applications**.

The app is a universal build for Apple Silicon and Intel Macs. It is unsigned,
which is why Gatekeeper asks for confirmation on first launch. A notarized
build and App Store distribution are on the roadmap.

## How does installation differ from the website?

The [project website](https://rooneypinto.github.io/farol/) is an interactive
showcase. The **app** lives at
<https://rooneypinto.github.io/farol/app/> and is the installable PWA. The
website has an **Abrir app** button for it. Like the app, the website is
available in PT, EN, FR, ES, DE and LB; the header picker detects your browser
language and remembers your choice. The header also offers light, dark and
system themes.

## Verify a download

Every release publishes a `SHA256SUMS.txt` file next to the artifacts:

- **Linux:** `sha256sum Farol-android.apk` (or the ZIP you downloaded), then
  compare with the matching line in
  [SHA256SUMS.txt](https://github.com/rooneypinto/farol/releases/latest/download/SHA256SUMS.txt).
- **macOS:** `shasum -a 256 Farol-macos-universal.zip`.
- **Windows PowerShell:** `Get-FileHash .\Farol-windows-x64.zip -Algorithm SHA256`.

All artifacts are produced from source in the public GitHub Actions workflow
`.github/workflows/release.yml`. They are unsigned direct-install builds, not
vendor-signed store releases. Android debug-signing and macOS/Windows unsigned
builds are intentional for this stage and are explained in the
[security policy](https://github.com/rooneypinto/farol/blob/main/SECURITY.md).

## Uninstall

- **PWA:** open the installed Farol window and use the browser menu → Uninstall,
  or remove the web app from your home screen / Dock / launcher.
- **Android:** long-press the icon → App info → Uninstall.
- **Windows:** delete the extracted Farol folder.
- **macOS:** move `Farol.app` to the Trash.

Preferences are stored locally per installation and are removed with the app
data.

## Build or run from source

If you prefer, the full source and developer commands are in the
[README](../README.md#quick-start). The app requires a recent stable Flutter
SDK; `flutter run` works on the native targets you have installed and
`flutter run -d chrome` runs the web target. Release artifacts use
`flutter build apk --release`, `flutter build windows --release`,
`flutter build macos --release` and
`flutter build web --release --no-web-resources-cdn --base-href=/farol/app/`.

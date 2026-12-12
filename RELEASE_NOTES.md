## Euphony v1.0.5 — Playback Restoration, Dynamic Client Self-Healing & Mid-Stream Recovery

### What's New & Improvements
- **Playback Restoration Across All Platforms** — Replaced broken stream clients (`ANDROID`, `IOS`, and 1 MB-capped `ANDROID_VR`/`androidSdkless` endpoints) with resilient YouTube playback clients (`VISIONOS` & `IOS_PRODUCER`) and automatic visitor-ID refreshing, restoring reliable full-length streaming across Android and desktop.
- **Dynamic Remote Client Self-Healing** — Added remote `player_clients.json` configuration with 12-hour local caching and automatic fallback refresh on playback failures, so future YouTube client rotations can heal automatically without waiting for a full app update.
- **Mid-Stream Recovery & StreamProxy Hardening** — Matched `StreamProxy` and offline download `User-Agent` headers to each resolved stream's client tag, added `HEAD` probe support for range streaming, fixed `InnertubeClient` closed-`Dio` errors after settings/region changes, and added automatic mid-track recovery if a stream hits an unexpected `403`.
- **Liquid Glass Design Alignment** — Aligned remaining architectural documentation and comments with the Liquid Glass visual language.

### Downloads & Platform Binaries

| Platform | Direct Download | Install Instructions |
| :--- | :--- | :--- |
| 📱 Android (recommended) | [app-arm64-v8a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/app-arm64-v8a-release.apk) | Modern 64-bit phones (2017+) |
| 📱 Android (legacy) | [app-armeabi-v7a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/app-armeabi-v7a-release.apk) | Older 32-bit devices |
| 📱 Android (x86) | [app-x86_64-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/app-x86_64-release.apk) | Emulators / Chromebooks |
| 📦 Android (F-Droid) | [F-Droid Repository](https://f-droid.org/en/packages/com.mhdni.euphony/) | Open-source app store with automatic background updates |
| 🪟 Windows | [euphony-windows-setup.exe](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/euphony-windows-setup.exe) | Run installer |
| 🐧 Linux (Debian / Ubuntu / Mint) | [euphony-linux-amd64.deb](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/euphony-linux-amd64.deb) | Double-click or `sudo apt install ./euphony-linux-amd64.deb` |
| 🐧 Linux (Universal AppImage) | [euphony-linux-x86_64.AppImage](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/euphony-linux-x86_64.AppImage) | `chmod +x` then run |
| 🍏 macOS | [euphony-macos.dmg](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/euphony-macos.dmg) | Open, drag to Applications |
| 🍎 iOS | [euphony-ios.ipa](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.5/euphony-ios.ipa) | Sideload (AltStore / Sideloadly) |

---

Euphony is free, open source, and built by the community.

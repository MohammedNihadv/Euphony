## Euphony v1.0.7 — Continuous YouTube Streaming & Mid-Track Skip Fix

### What's New & Improvements
- **Continuous StreamProxy Delivery (No More 30s Cutoffs)** — Upgraded the local loopback `StreamProxy` to deliver full continuous `200 OK` / seek `206 Partial Content` streams to ExoPlayer and libmpv while keeping upstream `googlevideo` requests bounded to `<= 512 KB` chunks with sticky `403` User-Agent fallback and transient retry recovery.
- **Updated YouTube Client Priority (`IOS_PRODUCER` → `VISIONOS`)** — Prioritized `IOS_PRODUCER` ahead of `VISIONOS` (in both built-in client profiles and remote dynamic config) and updated `STANDARD` quality selection to prefer reliable `itag=140` AAC streams, preventing YouTube CDN `403` rejections mid-track.
- **Premature Completion Guard** — Added mid-stream EOF detection in `PlayerController` so truncated network completions resume cleanly via client fallback instead of mistakenly advancing to the next song.
- **Offline Download 403 Resilience** — Updated chunked offline downloads to match `StreamProxy`'s User-Agent fallback and binary stream handling.

### Downloads & Platform Binaries

| Platform | Direct Download | Install Instructions |
| :--- | :--- | :--- |
| 📱 Android (recommended) | [app-arm64-v8a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/app-arm64-v8a-release.apk) | Modern 64-bit phones (2017+) |
| 📱 Android (legacy) | [app-armeabi-v7a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/app-armeabi-v7a-release.apk) | Older 32-bit devices |
| 📱 Android (x86) | [app-x86_64-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/app-x86_64-release.apk) | Emulators / Chromebooks |
| 📦 Android (F-Droid) | [F-Droid Repository](https://f-droid.org/en/packages/com.mhdni.euphony/) | Open-source app store with automatic background updates |
| 🪟 Windows | [euphony-windows-setup.exe](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/euphony-windows-setup.exe) | Run installer |
| 🐧 Linux (Debian / Ubuntu / Mint) | [euphony-linux-amd64.deb](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/euphony-linux-amd64.deb) | Double-click or `sudo apt install ./euphony-linux-amd64.deb` |
| 🐧 Linux (Universal AppImage) | [euphony-linux-x86_64.AppImage](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/euphony-linux-x86_64.AppImage) | `chmod +x` then run |
| 🍏 macOS | [euphony-macos.dmg](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/euphony-macos.dmg) | Open, drag to Applications |
| 🍎 iOS | [euphony-ios.ipa](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.7/euphony-ios.ipa) | Sideload (AltStore / Sideloadly) |

---

Euphony is free, open source, and built by the community.

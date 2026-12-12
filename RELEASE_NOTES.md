## Euphony v1.0.6 — Multi-OS In-App Updates, Launch Update Popups & Permission-Free Android Backups

### What's New & Improvements
- **Playback 403 Auto-Recovery & StreamProxy Resilience** — Automatically falls back cleanly across User-Agents and playback clients (`VISIONOS` -> `IOS_PRODUCER`) if a CDN edge node rejects a stream chunk with HTTP `403` during initial load or mid-track playback.
- **OS-Aware In-App Updates** — Fixed desktop updates downloading Android APKs in the browser. Windows (`.exe`), macOS (`.dmg`), Linux (`.deb` / `.AppImage`), and Android (ABI-matched `.apk`) now download their native installer directly inside Euphony with live progress (`MB` & `%`) and launch the OS installer automatically.
- **Automatic Update Popup on Launch** — Non-F-Droid builds now check for new releases once per session on startup and display the update dialog automatically (respecting a 24-hour cooldown when dismissed with **Later**), while F-Droid builds remain strictly update-check-free.
- **Permission-Free Android Backup & Log Export (SAF)** — Replaced `file_picker` calls on Android with native Storage Access Framework (`ACTION_OPEN_DOCUMENT` / `ACTION_CREATE_DOCUMENT`), fixing `read_external_storage_denied` errors when exporting or restoring backups and exporting diagnostic logs.
- **Notification Permission Stability** — Deduplicated Android notification permission requests across startup and first playback so concurrent prompts never collide.

### Downloads & Platform Binaries

| Platform | Direct Download | Install Instructions |
| :--- | :--- | :--- |
| 📱 Android (recommended) | [app-arm64-v8a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/app-arm64-v8a-release.apk) | Modern 64-bit phones (2017+) |
| 📱 Android (legacy) | [app-armeabi-v7a-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/app-armeabi-v7a-release.apk) | Older 32-bit devices |
| 📱 Android (x86) | [app-x86_64-release.apk](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/app-x86_64-release.apk) | Emulators / Chromebooks |
| 📦 Android (F-Droid) | [F-Droid Repository](https://f-droid.org/en/packages/com.mhdni.euphony/) | Open-source app store with automatic background updates |
| 🪟 Windows | [euphony-windows-setup.exe](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/euphony-windows-setup.exe) | Run installer |
| 🐧 Linux (Debian / Ubuntu / Mint) | [euphony-linux-amd64.deb](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/euphony-linux-amd64.deb) | Double-click or `sudo apt install ./euphony-linux-amd64.deb` |
| 🐧 Linux (Universal AppImage) | [euphony-linux-x86_64.AppImage](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/euphony-linux-x86_64.AppImage) | `chmod +x` then run |
| 🍏 macOS | [euphony-macos.dmg](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/euphony-macos.dmg) | Open, drag to Applications |
| 🍎 iOS | [euphony-ios.ipa](https://github.com/MohammedNihadv/Euphony/releases/download/v1.0.6/euphony-ios.ipa) | Sideload (AltStore / Sideloadly) |

---

Euphony is free, open source, and built by the community.

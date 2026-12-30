# Privacy Policy for Euphony Music

**Effective Date:** December 14, 2026  
**Project:** Euphony (`com.mhdni.euphony` / `MohammedNihadV.Euphony`)  
**Repository:** https://github.com/MohammedNihadv/Euphony  
**License:** GNU General Public License v3.0 (GPL-3.0)

Euphony is a free, open-source music streaming and library client. Euphony does **not** operate developer-controlled backend servers, does **not** display third-party advertisements, and does **not** include third-party analytics, crash-reporting, or advertising SDKs.

Because Euphony connects directly from your device to external online services to search music, stream audio, fetch lyrics, and check for software updates, certain technical and usage data is transmitted directly to those third-party services or persisted locally on your device. This document explains those flows clearly.

---

## 1. Data Processed & Third-Party Service Flows

When you use Euphony's online features, your device connects directly to the following independent third-party services:

### A. YouTube / YouTube Music (`www.youtube.com`, `music.youtube.com`, `*.googlevideo.com`, `i.ytimg.com`, `yt3.googleusercontent.com`)
- **Purpose:** Music search queries, home/explore feed browsing, artist/album/playlist metadata, "up next" autoplay recommendations, audio streaming, artwork loading, and user-initiated offline audio downloads.
- **Data Sent:** Your search queries, selected track/video/browse IDs, configured app language (`hl`) and content region (`gl`), standard HTTP request metadata (such as your IP address and client `User-Agent` headers), and a pseudonymous YouTube session token (`visitorData` / `VISITOR_DATA`, retrieved from YouTube's home page or `/youtubei/v1/visitor_id` endpoint).
- **Local Stream Relay:** On desktop and mobile, audio streams from `googlevideo.com` pass through an in-process loopback relay (`127.0.0.1`) strictly inside your device to issue bounded byte-range requests directly between your device and YouTube's CDN. No audio or stream traffic passes through developer servers.
- **Processor Policy:** Handled directly by Google LLC under the Google Privacy Policy (https://policies.google.com/privacy).

### B. LRCLIB (`lrclib.net`)
- **Purpose:** Fetching synchronized (LRC) and plain lyrics for the currently playing track.
- **Data Sent:** Track title, artist name, track duration, and search query text, plus standard HTTP request metadata (IP address).
- **Processor Policy:** Handled directly by LRCLIB (https://lrclib.net).

### C. GitHub (`api.github.com`, `github.com`, `raw.githubusercontent.com`)
- **Purpose:**
  1. **Remote Player Configuration (`config/player_clients.json`):** Refreshed at most once every 12 hours (or when stream resolution fails) to keep YouTube playback clients working without requiring an immediate app update.
  2. **App Update Checks & Downloads:** On Windows, macOS, Linux, and direct GitHub Android builds (`ENABLE_UPDATES=true`), Euphony checks `api.github.com/repos/MohammedNihadv/Euphony/releases/latest` on launch (respecting a 24-hour cooldown if dismissed) and when manually triggered in **Settings → Software Updates**, and downloads the user-selected installer binary from GitHub Releases. *(Note: F-Droid Android builds disable update checks completely via `ENABLE_UPDATES=false`.)*
- **Data Sent:** Standard HTTPS request headers (including IP address).
- **Processor Policy:** Handled by GitHub, Inc. under the GitHub Privacy Statement (https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).

### D. Discord Rich Presence (Desktop Optional Local IPC)
- **Purpose:** Displays currently playing track title, artist, album artwork URL, and elapsed/remaining playback timestamps in your local Discord desktop status.
- **Scope:** Runs only on desktop platforms (`Windows`, `macOS`, `Linux`) when enabled in **Settings** (*Discord Rich Presence*) and when a local Discord desktop client is already running on the same machine via local IPC socket / named pipe. Disabled automatically when turned off in Settings.

### E. Radio Browser (`*.api.radio-browser.info` & Third-Party Station Streams)
- **Purpose:** Searching and browsing community-indexed internet radio stations and streaming selected live radio broadcasts.
- **Data Sent:** Search queries, selected tags/country filters, station click telemetry pings (`/json/url/{uuid}`), and standard HTTPS request headers to the public Radio Browser directory, plus direct stream requests to the broadcaster's stream server when you play a station.

### F. Podcasts (`itunes.apple.com` & Podcast RSS/Atom Hosts)
- **Purpose:** Searching public podcast directories (via the iTunes Search API) and fetching episodes directly from publisher RSS/Atom feed URLs you view or subscribe to.
- **Data Sent:** Podcast search terms sent to Apple's iTunes Search endpoint, and direct HTTP/HTTPS requests to the third-party podcast RSS/audio host when loading feeds, streaming episodes, or downloading episodes for offline listening.

### G. Public-Domain Audiobooks (`librivox.org` & `archive.org`)
- **Purpose:** Searching and streaming free public-domain audiobooks and chapter audio/artwork from LibriVox and Internet Archive.
- **Data Sent:** Audiobook title/author search queries and direct requests for RSS feeds, chapter audio files, and cover artwork.

---

## 2. Local Data Persistence on Your Device

Euphony stores the following data strictly locally in your device's application storage:

- **SQLite Database (`euphony.sqlite`):** Search history queries, liked songs, saved albums, saved playlists, and cached track metadata.
- **Preferences (`SharedPreferences`):** Audio quality selection, content region, theme/appearance settings, autoplay/DSP settings, Discord Rich Presence toggle, cached `visitorData` token (refreshed after 24 hours), cached `player_clients.json` (12-hour refresh interval), dismissed update prompt version/timestamp, favorite radio stations, subscribed podcasts, saved/local audiobooks, imported local audio file lists/folders, spoken-word resume positions, and downloaded track metadata.
- **Offline Audio & Caches:** User-requested offline audio files (`offline_audio/`), temporary update installer downloads, and HTTP/image caches.
- **In-Memory Diagnostic Logs:** Recent warning/error events (up to 500 entries) are held in memory during the current session and are never transmitted automatically. They are only saved to disk if you explicitly choose **Export Diagnostic Logs** in Settings.
- **Manual Backups:** Exported only when you tap **Export Backup** in Settings (`euphony_backup.sqlite`).

---

## 3. Retention, Deletion, and User Controls

You have full control over all data stored or requested by Euphony:

- **Clear Caches:** Open **Settings → Storage & Diagnostics → Clear Cache** to clear temporary media and HTTP caches.
- **Clear History & Library:** Search queries, favorites, saved playlists, and offline downloads can be removed individually inside the app, or wiped completely by clearing application data / uninstalling Euphony.
- **Control Optional Features:** You can disable **Autoplay**, **Discord Rich Presence**, or dismiss update prompts (**Later** triggers a 24-hour cooldown for that version) directly in the UI/Settings.
- **Network Consent:** Network connections to YouTube, LRCLIB, and GitHub occur only to fulfill playback, search, lyrics, client compatibility, or update features when you use the app with network access.

---

## 4. Children's Privacy

Euphony does not require accounts or knowingly collect personal information from children or any users.

---

## 5. Changes & Contact

Updates to this privacy policy will be published at this URL in the repository. For privacy questions or bug reports, please open an issue at:

- https://github.com/MohammedNihadv/Euphony/issues

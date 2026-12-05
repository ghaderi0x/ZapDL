# Changelog

All notable changes are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/); versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Security
- The updater never starts a Windows installer silently unless its SHA-256 was verified; an unverified file is only shown in Explorer. Release files are accepted only from this repository's own release downloads.
- Opening a program or script from the list now asks for confirmation. More script and package types are recognised as programs.
- Bidirectional-override characters are removed from file names so an extension cannot be disguised.

### Fixed
- Startup order: the network gate starts closed and the filter-bypass proxy is ready before interrupted downloads restart, so "Wi-Fi only" is honored from the first second.
- A transient read error (or one damaged record) no longer discards the whole download history; unreadable files are kept as `downloads.json.corrupt-<time>`.
- Two downloads that end with the same file name could share a temporary file; each now has its own and the final name is chosen under a lock.
- A `206` answer with a `Content-Range` that does not start where requested is refused. Transfers use raw bodies, so a server that adds `Content-Encoding: gzip` cannot break the byte counts.
- A slow lookup for an earlier link could overwrite the result for a newer one in the add dialog.
- "Show in folder" on Windows with a path containing spaces.
- A stalled `yt-dlp` is killed after its timeout; unexpected page or API shapes are reported as parse errors instead of network errors.
- macOS release builds are allowed to listen on loopback (filter bypass); Debug already was.
- Android: the foreground service stops before Android 15's six-hour limit; app data is excluded from backups; the launcher label is "ZapDL".
- Unhandled background errors no longer terminate the app.
- Windows file properties and the macOS app name no longer show template placeholders.
- User-Agent now carries the real version.

### Changed
- The "Reach filtered sites" description states that domain names go through Cloudflare and Google DNS.
- Documentation condensed into `README.md` (users) and `DEVELOPERS.md` (engineering).

## [1.0.0] - 2026-11-14

### Added
- SoundCloud track downloads (MP3). Spotify shows a clear "DRM-protected, not supported" message.
- Theme picker with four named themes (Forest, Sunset, Ocean, Glacier), each with Auto / Light / Dark mode.
- Default save folder is now `Downloads/ZapFiles` (existing users who saved into plain Downloads are moved to it).
- Downloads are sorted into `Videos`, `Music`, `Images`, `Documents`, `Archives`, `Programs` and `Other` inside ZapFiles (Settings → Downloads can turn it off; a folder you pick in the add dialog is always used as is).
- Click a finished file's name to open it.
- TikTok, X/Twitter and Instagram (reels and videos, not just the cover) downloads; YouTube has a second path and time limits so the dialog never loads forever.
- Link groups: add several links at once and download them one after another in order; optional "auto-detect next part" (part1 -> part2 ...).
- Files deleted from disk are marked as deleted in the list.
- Hover highlights on desktop.
- One-tap dark/light button; snackbars are dark in dark mode.
- Download status in the Windows tray (menu + tooltip) and a progress bar in the Android notification.
- Single instance on desktop: opening ZapDL again shows the running window instead of starting another process.
- **Reach filtered sites without a VPN** (Settings, off by default): encrypted DNS (DoH) plus splitting of the TLS handshake through a local 127.0.0.1 proxy, for sites filtered by name (often Instagram, YouTube). Experimental; cannot beat IP-address blocks (many Telegram servers) and depends on the ISP.
- System proxy support (Windows/macOS); YouTube lookups now use the same proxy as downloads.

### Fixed
- Download list not refreshing live; snackbar colors and the add button being hidden behind it.
- Linux build failing on compiler deprecation warnings (-Werror).
- Android release job: clear handling when signing secrets are missing.
- Windows "Programs" entry now shows just "ZapDL".
- Store writes were not serialized (could fail with "cannot rename .tmp").
- Cards swallowed ListTile ink effects.

## [0.1.0] - 2026-11-13 (pre-alpha)

### Added
- HTTP/HTTPS download engine: Range probe, multi-connection segments with safe merge, single-connection fallback, pause/resume with ETag / Last-Modified / length validation, recovery after restart, queue with concurrency limit and priorities, retry with backoff, per-download speed limit, temp-file cleanup.
- Adaptive Flutter UI (phone, tablet, desktop) based on the project's design references; download details view; context menu; search, status filters and category filters; statistics.
- Theme system: four preset accents, custom accent picker, light/dark/system, instant switching, persistence.
- Localization: English, Persian, Arabic, Spanish, Chinese, Russian, with RTL layouts.
- Add-download flow with probe, file-name and size detection, duplicate warning, link history and clipboard suggestion.
- Mobile onboarding (skippable, shown once).
- SHA-256 / MD5 checksum library.
- Automated tests (engine over a local HTTP server, utilities, theme, widgets) and CI workflow.

- Fonts: Vazirmatn (Persian, Arabic), Inter (English, Spanish, Russian), Noto Sans SC subset (Chinese); text direction follows the language (RTL for Persian/Arabic).
- Request options: custom headers, Referer, cookies (cookies.txt or raw), user:password URLs; credentials kept out of the JSON store and never sent to another origin after a redirect.
- HTTP proxy (system / none / manual with credentials in secure storage).
- Scheduling: start-later per download and a daily allowed-hours window (overnight supported).
- Wi-Fi-only mode and offline handling: downloads wait and resume automatically.
- Background downloads: Android foreground service; desktop tray with close-to-tray; iOS parks downloads on suspend and resumes them on return.
- Notifications for finished/failed downloads and available updates.
- Share sheet (Android), drag-and-drop of links / .txt / .url / .webloc files (desktop), bulk add.
- Media extraction: YouTube, Reddit, Telegram, generic Open Graph pages, and yt-dlp when installed (desktop).
- Updater reading GitHub Releases of ghaderi0x/ZapDL: ETag-cached daily checks, notification and banner, skip version, beta channel, resumable download with SHA-256 verification, install per platform, install from a local file; release workflow and Windows installer script.

### Known limitations (0.1.0)
- iOS cannot download in the background; the iOS share extension must be added in Xcode.
- YouTube: only combined (muxed) streams up to what YouTube offers that way (often 720p) plus audio-only; no merging of separate video+audio. Third-party site formats change without notice.
- SOCKS proxies are not supported; no FTP/SFTP.
- Android updates require every release to be signed with the same key.

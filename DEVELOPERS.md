# ZapDL under the hood

ZapDL is a cross-platform download manager written in Flutter. This document is the engineering story behind it: how the code is organised, which problems turned out to be hard, and why they were solved the way they were.

If you only want to use the app, the [README](README.md) is the place to start.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/details-dark.png">
    <img src="docs/screenshots/details-light.png" alt="Download details view" width="860">
  </picture>
</p>

## At a glance

| | |
|:--|:--|
| **Language / framework** | Dart 3.6, Flutter 3.27+ |
| **Targets** | Windows, Linux, macOS, Android (one codebase) |
| **State management** | `flutter_bloc` (Cubits), `get_it` for wiring |
| **Download engine** | Pure Dart on `dart:io`, no Flutter imports |
| **Persistence** | Atomic JSON file, `shared_preferences`, platform secure storage |
| **Localisation** | `gen-l10n`, 6 languages, one key set enforced by a test, RTL for Persian and Arabic |
| **Tests** | About 150, mostly against a local HTTP server that misbehaves on purpose |
| **Native code** | A Kotlin foreground service (Android), an Inno Setup installer (Windows), a `.deb` builder (Linux) |
| **Delivery** | GitHub Actions builds, checksums and publishes; the app updates itself from the releases |

**What this project is meant to show:** a real network client with correctness guarantees (resume, integrity, credentials), clean separation between an engine and a UI, platform integration done properly on four operating systems, and a release pipeline the app itself consumes.

## Architecture

```mermaid
flowchart TD
    UI["features/*<br/>pages and widgets"] --> Cubits["Cubits<br/>Downloads, Settings, Update"]
    Cubits --> Engine["engine/DownloadEngine<br/>queue, gates, persistence"]
    Cubits --> Media["media/*<br/>resolver and site adapters"]
    Cubits --> Update["update/*<br/>GitHub releases, installer"]
    Platform["platform/*<br/>network policy, tray, notifications,<br/>share intake, background service"] -.->|"EngineGate signals"| Engine
    Engine --> Runner["SegmentedRunner<br/>one download attempt"]
    Runner --> Http["http_support + probe<br/>dart:io HttpClient"]
    Engine --> Store["DownloadStore<br/>atomic JSON file"]
    Engine --> Secrets["SecretStore<br/>system keychain"]
```

The rule that shapes everything: **the engine knows nothing about Flutter, the UI knows nothing about sockets.** Cubits are the only bridge. That is why the whole engine can be tested with plain `flutter test` and a loopback server, and could run in a background isolate or a CLI later.

```
lib/
  engine/     probe, segments, resume, queue, retry, store, proxy, checksum (pure Dart)
  media/      link resolver and site adapters (pure parsers + thin HTTP)
  platform/   network policy, tray, notifications, share intake, single instance
  update/     release check, asset choice, verification, installer launch
  features/   downloads, settings, stats, onboarding, adaptive shell
  core/       DI, theme and design tokens, fonts, formatting
  l10n/       ARB files for en, fa, ar, es, zh, ru
test/         engine, media, update, platform and widget tests
tool/         version bump, platform setup, Android and .deb build scripts
installer/    Inno Setup script for Windows
```

## How a download works

```mermaid
stateDiagram-v2
    [*] --> queued
    queued --> downloading: slot free and gate open
    downloading --> paused: pause
    paused --> queued: resume
    downloading --> queued: gate closes (offline, schedule)
    downloading --> completed: every part verified and merged
    downloading --> failed: fatal error or retries used up
    failed --> queued: retry
    queued --> canceled: cancel
    downloading --> canceled: cancel
    completed --> [*]
```

One attempt (`SegmentedRunner`) does this:

1. **Probe** with `GET` and `Range: bytes=0-0`. A `206` with a `Content-Range` total means ranges really work. A plain `200` means they do not. The probe also reads the validators (`ETag`, `Last-Modified`) and the file name.
2. **Plan**: if ranges work and the size is known, split into `min(connections, size / 1 MiB)` contiguous segments. Otherwise exactly one segment.
3. **Download** every segment concurrently, each into its own `partN` file, flushing about every MiB so memory stays bounded.
4. **Validate before resuming**: probe again and compare validators and size with what was stored.
5. **Finalize**: check each part has exactly its length, merge into a temporary file, check the total, then rename atomically into a collision-free name.

Failures are retried up to three times with exponential backoff (2 s, 4 s, 8 s) and resume from the bytes already on disk. Defaults: 4 connections per download, 3 downloads at once.

## Hard problems and how they were solved

### 1. Resuming without trusting memory

*Problem.* A crash or a killed process can leave the in-memory progress counter ahead of, or behind, what actually reached the disk. Trusting the counter means skipping or duplicating bytes.

*Solution.* Progress is never the source of truth. On every start `_syncFromDisk` reads the real length of each part file and overwrites the counters with it. A part longer than its segment is truncated. If the server stopped supporting ranges, the part is thrown away. A crash can therefore cost some seconds of work, never correctness.

### 2. Servers that lie about Range

*Problem.* Plenty of servers and caches ignore `Range`, answer `200` with the whole file, or answer `206` with a different slice than the one requested.

*Solution.* A server counts as range-capable only after a real `206` with a parseable total. Every segment response is then checked again: a `200` to a ranged resume forces a restart, and a `206` whose `Content-Range` does not start where requested is rejected before a single byte is written. Raw bytes are requested (`Accept-Encoding: identity`, auto-decompression off) so byte counts always match the Range arithmetic, even if a server adds `Content-Encoding: gzip` anyway.

### 3. The remote file changes between sessions

*Problem.* Resuming a half-downloaded file against a file that changed gives a corrupt result that looks fine.

*Solution.* Before resuming, the engine compares `ETag`, `Last-Modified` and length with the stored values. A mismatch fails the task with `changed` and marks it `needsRestart`; the next retry throws the partial data away and starts clean.

### 4. Finishing safely, even when names collide

*Problem.* Merging parts and moving the result into place has a window where another download of the same name can pick the same target or write to the same temporary file.

*Solution.* The merge goes into a temporary file named after the download's unique id. Choosing the final name and the atomic rename then run inside a small process-wide critical section (`_exclusive`), so two downloads of `video.mp4` end as `video.mp4` and `video (1).mp4`. The size is verified before the rename, so a download is never reported complete unless it is. There is a test for exactly this race.

### 5. Credentials must not leak

*Problem.* Cookies and tokens end up in config files, logs and, worst, in requests to the wrong host after a redirect.

*Solution.*
- Headers are split into plain ones and secret ones (`Cookie`, `Authorization`, API keys). Secrets go to the platform keychain through `SecretStore` and are never written to the JSON store.
- `user:password@` in a URL is converted to a Basic header, so the password is not kept in the URL.
- Redirects are followed manually. The moment a redirect leaves the original origin (host, scheme or port), secrets stop being sent.
- Header names and values are validated; CR, LF and NUL are rejected, and the headers the engine owns (`Range`, `Host`, …) cannot be overridden.
- Logging never receives URLs or headers.

### 6. Network rules as gates, not flags

*Problem.* "Wi-Fi only", "offline", a daily schedule window and "app suspended" all want to stop downloads, and they interact. Scattering booleans through the queue code leads to downloads that start when they should not.

*Solution.* A single `EngineGate` (`open`, `suspended`, `network`, `schedule`) computed from all conditions. Platform code only reports facts; the engine decides. When a gate closes, running downloads go back to `queued`, and they restart on their own when it opens. At launch the gate starts closed and opens only after the real connection type is known, so interrupted downloads never touch mobile data in the first second while "Wi-Fi only" is on.

### 7. Reaching sites filtered by name

*Problem.* Some networks block sites by poisoning DNS or by reading the server name in the first TLS message.

*Solution.* An optional local CONNECT proxy on `127.0.0.1`. It resolves names through DNS-over-HTTPS to resolvers addressed by IP, and splits the first TLS record in two (with Nagle's algorithm off, so the pieces leave as separate packets) so filters that look for the server name in a single packet do not see it. TLS itself is untouched, so certificate checks still happen end to end. It is honest about its limits: it cannot beat IP blocks and it is not a VPN. The settings text also says that domain names go to Cloudflare and Google DNS while it is on.

### 8. An updater you can trust

*Problem.* A self-updating app that runs a downloaded installer is a juicy target.

*Solution.* The updater reads GitHub Releases with `ETag` caching (an unchanged check costs no rate limit), picks the asset by a strict naming contract, accepts download URLs only from the project's own release path, downloads with the app's own resumable engine, and verifies SHA-256 against GitHub's digest or `SHA256SUMS.txt`. On Windows the installer is started silently **only** when the checksum was verified; otherwise it is merely shown in Explorer. Pre-releases are a separate opt-in channel, and a version can be skipped.

### 9. Staying alive in the background on Android

*Problem.* Android suspends a backgrounded app, and Android 15 limits `dataSync` foreground services to about six hours a day and crashes an app whose service ignores the timeout.

*Solution.* A small Kotlin foreground service holds a notification and a wake lock while the Dart engine does the real work, reached through a `MethodChannel`. It stops itself a little before the six-hour limit; the Dart side starts it again when allowed. Android 12+ refusing a background start is caught and downloads simply keep running for as long as the OS lets them.

### 10. Six languages, two directions

*Problem.* Persian and Arabic are right to left, Chinese needs a different font, and translations drift apart over time.

*Solution.* Layouts use directional values only (`EdgeInsetsDirectional`, `AlignmentDirectional`), never left or right. The text direction follows the app language, not the OS locale. Fonts are chosen per language (Vazirmatn, Inter, a Noto Sans SC subset). A test (`test/l10n/arb_parity_test.dart`) fails if any ARB file has different keys or placeholders from the English one.

### 11. Scrapers that can be tested offline

*Problem.* Media sites change without notice, and tests that call them are slow, flaky and rude.

*Solution.* Every site adapter is split into a thin HTTP call and a **pure parser** (`String → MediaInfo`). Parsers are tested with saved samples. The resolver has hard time limits so a stalled network ends in an error message, never an endless spinner. Desktop users with `yt-dlp` installed get it tried first, started with `--` before the URL so a link can never be read as an option, and killed if it stalls.

## Testing strategy

About 150 tests. The interesting ones live in `test/engine`: a real `HttpServer` on loopback that implements `Range`, `ETag` and `Last-Modified`, and can be told to misbehave:

- drop the connection mid-transfer (retry and resume without corruption)
- deliver fewer bytes than promised (never marked complete)
- change the file between sessions (refuse to resume, restart cleanly)
- ignore ranges, or answer with the wrong slice
- expire the link after the probe succeeded (fails as access denied)
- redirect to another origin (credentials must not follow)

Other suites cover queue limits, schedule windows that span midnight, the network gate, the updater against a fake GitHub (cache, rate limit, corrupted download), the JSON store, parsers, file-name safety and widgets.

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

The tests never depend on third-party websites.

## Decisions and trade-offs

| Decision | Why | Cost |
|:--|:--|:--|
| `dart:io` `HttpClient` instead of `dio` | Exact control over `Range`, redirects, abort on pause and streaming | More code to own |
| One part file per segment | Disk length is a trustworthy progress record; merge is a plain concatenation | A merge step at the end |
| JSON file store behind an interface | Atomic, inspectable, no migrations to start with | Rewrites the whole list on save; a SQLite store is the next step for huge histories |
| Cubits, no router package | Small state, one adaptive shell with dialogs and sheets | Deep links would need a router |
| Collapsed domain/data layers | The engine already sits behind interfaces; extra use-case classes would be indirection | Add them if features grow |
| Local proxy for filter bypass | Works for every HTTPS request the app makes, with no OS changes | Only HTTP(S) and only name-based filters |

## Platforms

| | Status |
|:--|:--|
| **Windows** | Most tested. Per-user Inno Setup installer, tray, single instance, system proxy. |
| **Android** | Foreground service, share sheet, notifications. Built and signed with `tool/build_android.sh`. |
| **Linux** | `.deb` and tarball built in CI. Needs `libgtk-3`, `libayatana-appindicator3`, `libsecret`, `libnotify`. |
| **macOS** | Sandboxed, unsigned `.dmg` built in CI. Needs `network.client` and `network.server` entitlements. |
| **iOS** | Not supported (no background downloads). |

CI builds Linux, Windows and macOS on every push; Android is built locally because it needs the signing key.

## Build, test, release

```bash
dart tool/setup.dart          # re-applies platform patches (permissions, entitlements, Kotlin service)
flutter run -d windows        # or linux, macos, or an Android device
```

**Releasing:**

```bash
dart tool/bump_version.dart 1.2.0   # pubspec, app_info.dart and CHANGELOG
git commit -am "Release 1.2.0" && git tag v1.2.0 && git push --follow-tags
```

The `Release` workflow checks that the tag, `pubspec.yaml` and `lib/core/app_info.dart` agree, runs the tests, builds Windows, Linux and macOS, writes `SHA256SUMS.txt`, takes the release notes from the matching `CHANGELOG.md` section, and publishes. Tags containing `-` become pre-releases. Then attach the Android APK built with `tool/build_android.sh` (it needs `KEYSTORE`, `KEY_ALIAS`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`).

**File names matter.** The in-app updater picks files by name, so they must stay exactly:
`ZapDL-<v>-android.apk`, `-windows-x64-setup.exe`, `-windows-x64.zip`, `-linux-x64.tar.gz`, `-linux-amd64.deb`, `-macos.dmg`, `SHA256SUMS.txt`. A `-android-store.apk` build (updater off, no install permission) is for app stores and is never offered as an update.

## Known limits and next steps

- Download history is one JSON file; very large histories would be better in SQLite (the `DownloadStore` interface is the seam).
- YouTube downloads stop at the muxed streams (usually 720p) because merging needs FFmpeg.
- No code signing yet (Windows Authenticode, macOS notarisation); release signatures would close the remaining updater gap.
- Only HTTP(S) and HTTP proxies. FTP/SFTP would be a second transport behind the runner.
- Android, Linux and macOS have had far less hands-on testing than Windows.

## Conventions

- No hard-coded user-facing text: ARB keys in all six files.
- No hard-coded colours: `context.zap` design tokens.
- Layouts must work in both directions.
- `lib/engine` never imports Flutter.
- Engine changes need a test against the loopback server.
- A feature is only documented once it exists.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the workflow, and [SECURITY.md](SECURITY.md) to report a vulnerability.

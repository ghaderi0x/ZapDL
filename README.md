<p align="center">
  <img src="assets/branding/readme-banner.svg" alt="ZapDL: download at the speed of zap" width="100%">
</p>

<p align="center">
  <a href="https://github.com/ghaderi0x/ZapDL/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/ghaderi0x/ZapDL?style=for-the-badge&label=Latest&color=3478F6&labelColor=0A1330"></a>
  <a href="https://github.com/ghaderi0x/ZapDL/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/ghaderi0x/ZapDL/total?style=for-the-badge&color=2DD4FF&labelColor=0A1330"></a>
  <a href="https://github.com/ghaderi0x/ZapDL/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/ghaderi0x/ZapDL/ci.yml?style=for-the-badge&label=CI&labelColor=0A1330"></a>
  <a href="LICENSE"><img alt="MIT licence" src="https://img.shields.io/github/license/ghaderi0x/ZapDL?style=for-the-badge&color=C3F060&labelColor=0A1330"></a>
</p>

<h3 align="center">A fast, private download manager for every screen you own.</h3>

<p align="center">
  Multi-connection speed · pause and resume that survives a restart · video and audio from popular sites ·<br>
  six languages · no account, no ads, no tracking.
</p>

<p align="center">
  <a href="https://github.com/ghaderi0x/ZapDL/releases/latest"><img alt="Download ZapDL" src="https://img.shields.io/badge/%E2%86%93%20%20DOWNLOAD%20ZAPDL-3478F6?style=for-the-badge&logoColor=white"></a>
  &nbsp;
  <a href="DEVELOPERS.md"><img alt="Under the hood" src="https://img.shields.io/badge/UNDER%20THE%20HOOD-171717?style=for-the-badge&logo=github&logoColor=white"></a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/desktop-dark.png">
    <img src="docs/screenshots/desktop-light.png" alt="ZapDL on the desktop" width="900">
  </picture>
</p>

---

## Why you will like it

<table>
<tr>
<td width="33%" valign="top">

### ⚡ Fast
A file is split into parts and fetched over several connections at once, whenever the server allows it.

</td>
<td width="33%" valign="top">

### ⏯️ Never starts over
Pause, close the app, shut the laptop. ZapDL carries on from the exact byte where it stopped.

</td>
<td width="33%" valign="top">

### 🛡️ Honest
A download is only marked complete when every byte is verified. If the file changed on the server, ZapDL tells you instead of saving a broken copy.

</td>
</tr>
<tr>
<td valign="top">

### 🎬 Saves media
Paste a link, pick a quality, done. YouTube, TikTok, Instagram, X, Reddit, Telegram and SoundCloud.

</td>
<td valign="top">

### 🗂️ Organised
Everything lands in `Downloads/ZapFiles`, sorted into Videos, Music, Images, Documents, Archives and Programs.

</td>
<td valign="top">

### 🔐 Private
No account, no analytics, no ads. Cookies and proxy passwords stay in your system's secure storage.

</td>
</tr>
</table>

<p align="center">
  <img src="docs/screenshots/mobile-downloads.png" alt="Downloads on Android" width="23%">
  &nbsp;
  <img src="docs/screenshots/mobile-add.png" alt="Choosing a video quality" width="23%">
  &nbsp;
  <img src="docs/screenshots/themes.png" alt="Four themes with light and dark modes" width="23%">
  &nbsp;
  <img src="docs/screenshots/rtl-fa.png" alt="Right-to-left layout in Persian" width="23%">
</p>

## Everything it does

**Downloads**
- Multi-connection downloads with a per-download speed limit
- Pause, resume and automatic recovery after a crash or restart
- Detects a changed remote file before resuming
- Download queue with a concurrency limit and automatic retries
- **Link groups** for multi-part archives, downloaded in order, with optional *auto-detect next part* (`part1.rar` → `part2.rar` …)
- Custom *Referer* and cookies for sites that need them
- Drag a link or a `.txt` file full of links into the window; on Android use **Share → ZapDL**

**Control**
- Schedule a download for later, or restrict downloading to certain hours (overnight windows work)
- **Wi-Fi only** mode to protect mobile data; downloads wait for a connection and resume by themselves
- HTTP proxy support (system or manual, with credentials)
- Windows tray icon with live status, Android notification with progress
- One running window only: opening ZapDL again brings the existing one forward

**Look and feel**
- Four themes (Forest, Sunset, Ocean, Glacier), each with Auto, Light and Dark mode, plus your own accent colour
- English, فارسی, العربية, Español, 中文 and Русский, with true right-to-left layout
- Phone, tablet and desktop layouts from one app

## Get ZapDL

Grab the latest build from **[Releases](https://github.com/ghaderi0x/ZapDL/releases/latest)**.

| Platform | File | Install |
|:--|:--|:--|
| 🪟 **Windows** | `ZapDL-…-windows-x64-setup.exe` | Run it. No administrator rights needed. A portable `.zip` is also there. |
| 🤖 **Android** | `ZapDL-…-android.apk` | Open the APK and allow installs from your browser or file manager if asked. |
| 🐧 **Debian, Ubuntu, Mint** | `ZapDL-…-linux-amd64.deb` | `sudo apt install ./ZapDL-*-linux-amd64.deb` |
| 🐧 **Other Linux** | `ZapDL-…-linux-x64.tar.gz` | Extract and run `zapdl`. |
| 🍎 **macOS** | `ZapDL-…-macos.dmg` | Drag ZapDL to Applications. First launch: right-click → **Open**. |

> **Good to know.** Windows is the most tested platform; Android, Linux and macOS are newer, so please [report anything odd](https://github.com/ghaderi0x/ZapDL/issues/new/choose). The apps are not code-signed yet, so Windows and macOS may warn about an unknown publisher. Every release lists its checksums in `SHA256SUMS.txt`, and the in-app updater verifies them before installing.

## Quick start

1. **Add.** Press **+** (or <kbd>Ctrl</kbd> + <kbd>N</kbd>, <kbd>⌘</kbd> + <kbd>N</kbd> on macOS) and paste a link.
2. **Choose.** Pick the folder and, for videos, the quality.
3. **Zap.** Watch it fly. Click a finished file's name to open it.

<details>
<summary><b>Downloading a multi-part archive</b></summary>

1. Open the add dialog and choose **Group of links**.
2. Paste one link per line, in order.
3. Optionally switch on **Auto-download next parts**.

ZapDL downloads the parts one after another.
</details>

## Supported sites

<p align="center">
  <b>YouTube</b> · <b>TikTok</b> · <b>Instagram</b> · <b>X / Twitter</b> · <b>Telegram</b> · <b>Reddit</b> · <b>SoundCloud</b>
</p>

Any ordinary HTTP or HTTPS link works too. On desktop, if [yt-dlp](https://github.com/yt-dlp/yt-dlp) is installed, ZapDL tries it first and can find many more sites.

Support depends on each site and can break when the site changes. Only public content works. Spotify is not supported because its audio is encrypted. Please follow each site's terms and your country's copyright law.

## FAQ

<details>
<summary><b>A website is blocked in my country.</b></summary>

1. Turn on **Settings → Reach filtered sites without a VPN**. It uses encrypted DNS and splits the start of secure connections. It is experimental, it is not a VPN, and it cannot help with blocks by IP address (common for Telegram).
2. Or use your own VPN or proxy. If it sets the system proxy, leave **Settings → Network → Proxy** on **System**. Otherwise choose **Manual** and enter its HTTP port (for example `127.0.0.1:10809`). SOCKS-only ports are not supported.
</details>

<details>
<summary><b>Why can't I pick 1080p on YouTube?</b></summary>

YouTube serves high resolutions as separate video and audio files that must be joined with a tool such as FFmpeg, which ZapDL does not bundle. Ready-made downloads usually reach 720p, or you can save audio only. With yt-dlp installed on desktop you may see more formats.
</details>

<details>
<summary><b>It says "Waiting for an allowed connection".</b></summary>

You are offline, or **Wi-Fi only** is on while you are on mobile data. Connect to Wi-Fi or switch it off in **Settings → Network**.
</details>

<details>
<summary><b>Android says the update can't be installed.</b></summary>

Android only updates an app with a package signed by the same key. If your copy came from somewhere else, uninstall it once and install the APK from the [Releases page](https://github.com/ghaderi0x/ZapDL/releases/latest).
</details>

<details>
<summary><b>Torrents, FTP, SOCKS proxies?</b></summary>

Not at the moment. ZapDL handles HTTP and HTTPS downloads and HTTP proxies.
</details>

<details>
<summary><b>What does ZapDL send over the network?</b></summary>

There is no account, no ads and no analytics. ZapDL talks to:

- the sites you download from;
- GitHub, to check for updates;
- the page of a media link you paste, to find the available qualities. For **TikTok** and **X** links this lookup goes through the third-party services `tikwm.com` and `api.fxtwitter.com`, so those two services see the link;
- Cloudflare and Google DNS, only while *Reach filtered sites* is switched on.

Cookies and proxy passwords are kept in your system's secure storage. Link history stays on your device and can be cleared in Settings.
</details>

## Known limits

- No torrents, FTP or SOCKS-only proxies, and no DRM bypass.
- Without FFmpeg, YouTube is usually limited to 720p or audio only.
- Media sites change often; a source may stop working until ZapDL is updated.
- Windows and macOS builds are not code-signed yet.
- iOS is not supported.

## Build it yourself

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.27 or newer.

```bash
git clone https://github.com/ghaderi0x/ZapDL.git
cd ZapDL
flutter pub get
flutter gen-l10n
flutter run -d windows      # or linux, macos, or an Android device
```

Curious how it works, or want to contribute? Read **[DEVELOPERS.md](DEVELOPERS.md)** and [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

[MIT](LICENSE). The bundled fonts (Vazirmatn, Inter, Noto Sans SC) are under the SIL Open Font License, see `assets/fonts/LICENSES.txt`.

<p align="center">
  <a href="https://github.com/ghaderi0x/ZapDL"><img alt="Star ZapDL on GitHub" src="https://img.shields.io/badge/%E2%AD%90%20STAR%20ZAPDL%20ON%20GITHUB-3478F6?style=for-the-badge&logo=github&logoColor=white"></a>
  <br><br>
  <sub>Made by <a href="https://github.com/ghaderi0x"><b>A.M Ghaderi</b></a></sub>
</p>

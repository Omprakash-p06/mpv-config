# External Integrations

**Analysis Date:** 2026-07-13

## APIs & External Services

**Updater (mpv binary distribution):**
- **shinchiro/mpv-winbuild-cmake GitHub API** — `installer/updater.ps1` (lines 109-112, 163-166) fetches `api.github.com/repos/shinchiro/mpv-winbuild-cmake/releases/latest` via `Invoke-WebRequest`. Used to check and download the latest mpv and ffmpeg builds. Auth: None (unauthenticated requests).
- **SourceForge RSS** — `installer/updater.ps1` (lines 115-131) fetches RSS from `sourceforge.net/projects/mpv-player-windows/rss?path=/64bit` for weekly mpv build releases. Used as fallback/alternative to GitHub API.

**Updater (yt-dlp distribution):**
- **GitHub releases (yt-dlp)** — `installer/updater.ps1` (lines 141-149) fetches `github.com/yt-dlp/yt-dlp/releases.atom` RSS feed to get latest yt-dlp version. Downloads binaries from `github.com/yt-dlp/yt-dlp/releases/download/`. Auth: None.
- **yt-dl.org** — `installer/updater.ps1` (lines 151-158) fallback for youtube-dl: fetches `https://yt-dl.org/downloads/latest/youtube-dl.exe` to determine latest version (via redirect header). Auth: None.

**Updater (7-Zip):**
- **7-zip.org** — `installer/updater.ps1` (line 25) downloads `https://www.7-zip.org/a/7zr.exe` if no 7z binary is found locally. Auth: None.

**Streaming Format Metadata:**
- **yt-dlp / youtube-dl (subprocess)** — `scripts/quality-menu.lua` (lines 572-657) spawns yt-dlp as an async subprocess with `--no-warnings --no-playlist -J` to fetch JSON metadata of available video/audio formats for streaming URLs. The script reads `ytdl-format` and `ytdl-raw-options` mpv properties to pass through user settings. Auth: None (relies on yt-dlp's own cookie/auth handling).

**Inter-Script Communication:**
- **uosc `script-message-to` protocol** — `scripts/quality-menu.lua` communicates with uosc via `mp.commandv('script-message-to', 'uosc', ...)`:
  - `open-menu` / `update-menu` / `close-menu` (lines 923-924) — Renders quality menus inside uosc's UI framework.
  - `set vformats` / `set aformats` (lines 530-535) — Updates uosc badge counters for video/audio format availability.
  - `overwrite-binding` (line 1269) — Registers the stream-quality shorthand in uosc to trigger quality-menu.
  - `get-version` / `get-locale` (lines 1281-1283) — Negotiates compatibility with uosc.

## Data Storage

**Databases:**
- Not applicable (no database engine). Media playback is file-based.

**File Storage:**
- Local filesystem only. No cloud storage integration.
- `scripts/autoload.lua` reads local directories via `utils.readdir()` for playlist auto-population.
- `settings.xml` persists updater configuration (channel, arch, autodelete, getffmpeg) on local filesystem.

**Caching:**
- mpv built-in: `demuxer-max-bytes=1GiB`, `demuxer-readahead-secs=300`, `cache=auto` (configured in `mpv.conf`).
- thumbfast generates thumbnail previews; cache is temporary and managed by mpv's overlay system.

## Authentication & Identity

**Auth Provider:**
- None implemented. mpv has no user authentication. yt-dlp handles its own cookie/auth for streaming sites (e.g., YouTube cookies), but the mpv config does not configure these.

**Stream Configuration:**
- `ytdl-raw-options` (mpv property) can be used to pass cookies or auth headers to yt-dlp, but no values are set in this codebase.

## Monitoring & Observability

**Error Tracking:**
- None. No Sentry, Datadog, or any error reporting service.

**Logs:**
- No file-based logging. All logging goes through `mp.msg.*` (trace/debug/verbose/info/warn/error) which outputs to mpv's internal terminal/console.
- `scripts/quality-menu.lua` uses `msg.verbose` and `msg.error` for debugging yt-dlp subprocess calls.
- No persistent log files written by any script.

## CI/CD & Deployment

**Hosting:**
- Not applicable. This is a local user configuration, not a hosted service.

**CI Pipeline:**
- None. No GitHub Actions, no automation.

**Source Distribution:**
- Git repository for version control (`CLAUDE.md`, `.gitignore`). Manual copy to `%APPDATA%\mpv\` for installation (per `README.md` line 87).

## Environment Configuration

**Required env vars:**
- None. All configuration is file-based in `mpv.conf`, `profiles.conf`, `input.conf`, `script-opts/*.conf`.

**Secrets location:**
- N/A. No secrets, API keys, or tokens are used in this codebase.

## Webhooks & Callbacks

**Incoming:**
- None.

**Outgoing:**
- None.

## Binary Dependencies

**Bundled in repository (tracked by git):**
- `d3dcompiler_43.dll` — Direct3D shader compiler DLL. Required by mpv on some Windows configurations.

**Bundled in repository (gitignored):**
- `mpv.exe`, `mpv.com` — MPV player binaries.
- `ffmpeg.exe` — FFmpeg binary.
- `7z/7zr.exe` — 7-Zip standalone binary (for updater extraction).

**External (auto-downloaded by installer/updater):**
- yt-dlp.exe — Streaming downloader (optional, for quality-menu).
- mpv/ffmpeg build archives — Extracted via updater script from shinchiro/winbuild-cmake or SourceForge.

---

*Integration audit: 2026-07-13*

# Technology Stack

**Analysis Date:** 2026-07-13

## Languages

**Primary:**
- **Lua 5.1/5.2** — All mpv scripts (29 `.lua` files across `scripts/` and `scripts/uosc/`). Uses LuaJIT runtime embedded in mpv. Provides `mp.*` scripting API (`mp.add_key_binding`, `mp.commandv`, `mp.create_osd_overlay`).

**Secondary:**
- **GLSL (mpv hook shaders)** — 5 `.glsl` files in `shaders/`. Uses mpv's custom GLSL hook syntax (`//!HOOK`, `//!BIND`, `//!SAVE`) for real-time video post-processing pipelines.
- **PowerShell 5.1+** — `installer/updater.ps1` (577 lines). Self-update logic for mpv, yt-dlp, and ffmpeg binaries.
- **Batch (cmd.exe)** — `installer/mpv-install.bat` (311 lines), `installer/mpv-uninstall.bat`, `updater.bat`. Windows installer/uninstaller and updater launcher.
- **XML** — `mpv/fonts.conf` (fontconfig configuration), `settings.xml` (updater preferences: channel, arch, autodelete, getffmpeg).
- **JSON** — 10 `.json` files: uosc internationalization (`scripts/uosc/intl/*.json` for 8 locales), character conversion tables.

## Runtime

**Environment:**
- **mpv.exe** — Media player binary, Windows x86_64 build. Source: [shinchiro/mpv-winbuild-cmake](https://github.com/shinchiro/mpv-winbuild-cmake) releases (weekly or daily channel). Version: unknown embedded git commit (detectable via `mpv --no-config`).

**Package Manager:**
- Not applicable (no npm/pip/cargo). All dependencies are standalone binaries or Lua scripts managed manually or via `installer/updater.ps1`.

**Lockfile:**
- Not present.

## Frameworks

**Core:**
- **mpv v0.38+** (targeted) — Core media engine with `vo=gpu-next` renderer. Located at `mpv.exe`, `mpv.com`.
  - Lua scripting API (`mp.*` namespace): event hooks, property observation, OSD overlay, subprocess, key bindings.
  - Input system: `input.conf` for keybindings with uosc `script-message-to` integration.
  - Profile system: `profiles.conf` with conditional profiles via `profile-cond` and `profile-restore=copy-equal`.

**Rendering:**
- **libplacebo** (bundled with mpv) — GPU rendering library powering `vo=gpu-next`. Provides: scaling, debanding, dithering, HDR tone mapping, custom GLSL shader hooks.
- **Direct3D 11** — GPU API in use: `gpu-api=d3d11` in `mpv.conf`. Hardware decoding via `hwdec=auto-safe` (D3D11VA).
- **d3dcompiler_43.dll** — Legacy Direct3D shader compiler DLL bundled for compatibility (`d3dcompiler_43.dll` in root).

**UI:**
- **uosc v5.10.0** — Tombstone OSC replacement by tomasklaen. Full package at `scripts/uosc/main.lua` (1255 lines) with modules in `scripts/uosc/lib/*.lua` and `scripts/uosc/elements/*.lua`.
- **thumbfast** — High-performance thumbnail preview for timeline scrubbing. `scripts/thumbfast.lua` (951 lines).

**Scripting/Libraries (mpv Lua):**
- `mp.options` — Config file reader from `script-opts/` directory.
- `mp.msg` — Logging (log levels: trace, debug, verbose, info, warn, error).
- `mp.utils` — Utility functions: `parse_json`, `format_json`, `split_path`, `readdir`, `to_string`, `shared_script_property_set`.
- `mp.assdraw` — ASS subtitle format drawing for OSD overlay rendering.
- `mp.command_native` / `mp.command_native_async` — Async subprocess invocation (used by quality-menu to call yt-dlp).

## Key Dependencies

**Critical (bundled binaries):**
- **mpv.exe** — Media player. Must be present (`scripts/autoload.lua` and all scripts depend on mpv's Lua API). Source format: `.7z` archive from shinchiro's build repo.
- **ffmpeg.exe** — Multimedia toolkit, bundled alongside mpv. Used by the updater system, not directly by config scripts.
- **d3dcompiler_43.dll** — Required for D3D11 GPU rendering on some Windows configurations.

**External Tools (auto-downloaded by updater):**
- **yt-dlp.exe** (or youtube-dl.exe as fallback) — Required by `scripts/quality-menu.lua` for streaming format discovery and selection. Downloads from GitHub releases.
- **7zr.exe** (7-Zip standalone) — Required by `installer/updater.ps1` for extracting mpv/ffmpeg archives. Auto-downloaded from 7-zip.org if missing.

**Shaders (video processing):**
| File | Lines | License | Purpose |
|------|-------|---------|---------|
| `shaders/FSRCNNX_x2_16-0-4-1.glsl` | 1092 | Not declared | Neural network luma upscaling (heavy, high quality) |
| `shaders/ravu_z_ar_r3.glsl` | 266 | LGPL | High-performance luma upscaling (balanced) |
| `shaders/krigbl.glsl` | 213 | LGPL | Bilateral chroma upscaling (high quality) |
| `shaders/CfL_Prediction.glsl` | 354 | MIT | Chroma-from-luma prediction (lightweight) |
| `shaders/ssimds.glsl` | 214 | LGPL | SSIM-based downscaling (4K -> 1080p) |

**UI Assets:**
- `fonts/uosc_icons.otf` — Material Icons Rounded font for uosc UI icons.
- `fonts/uosc_textures.ttf` — Texture font for uosc UI elements (timeline, sliders, etc).

## Configuration

**Environment:**
- **No `.env` file** — All configuration is in flat config files. No secret management needed.
- **mpv.conf** — `mpv.conf` (46 lines): Main player config. Sets `vo=gpu-next`, `gpu-api=d3d11`, `hwdec=auto-safe`, profile=Balanced. Uses `include="~~/profiles.conf"`.
- **profiles.conf** — `profiles.conf` (81 lines): Quality profiles (`[HighQuality]`, `[Balanced]`, `[Fast]`), audio downmix profiles (`[Downmix-Audio-5.1]`, `[Downmix-Audio-7.1]`), and 4K downscaling conditional profile (`[4k-Downscaling]`).
- **input.conf** — `input.conf` (65 lines): Keybindings including uosc script-message bindings and commented-out uosc hierarchical context menu.
- **script-opts/uosc.conf** — `script-opts/uosc.conf` (220 lines): uosc UI configuration including Cinematic Glass color palette, layout, opacity, animations.
- **script-opts/thumbfast.conf** — `script-opts/thumbfast.conf` (41 lines): Thumbnail dimensions, overlay ID, spawn behavior, `direct_io=yes` for Windows pipe.
- **script-opts/quality-menu.conf** — `script-opts/quality-menu.conf` (103 lines): Stream quality menu key bindings, yt-dlp integration, column display.

**Build/Dev:**
- No build system. No bundler. No TypeScript.

## Platform Requirements

**Development:**
- Windows 10+ (primary target)
- MPV installation (binary)
- Text editor for config files

**Production (same as development):**
- Windows 10+ x86_64
- Direct3D 11 compatible GPU (for `vo=gpu-next`)
- Optional: yt-dlp for streaming format switching
- No cloud infrastructure, no server backend

---

*Stack analysis: 2026-07-13*

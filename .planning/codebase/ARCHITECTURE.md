# Architecture

**Analysis Date:** 2026-07-13

## Pattern Overview

**Overall:** Flat configuration-driven architecture with Lua scripting extension layer.

This is a **self-contained mpv player configuration** project. The entire codebase is a set of files that the mpv executable (`mpv.exe`) reads at startup and during playback. There is no build system, no runtime server, no network-dependent components (beyond the optional streaming quality menu). The architecture follows mpv's native extension model: **configuration files define behavior, Lua scripts extend it, GLSL shaders augment rendering**.

**Key Characteristics:**
- **Flat top-level** — All root config files sit at the project root alongside binary executables; subdirectories organize assets by function.
- **mpv-native extension** — Lua scripts hook into mpv's event system, property system, and input commands. No framework or dependency injection.
- **Profile-based quality layering** — Three rendering profiles (`Fast`, `Balanced`, `HighQuality`) plus conditional auto-profiles for audio downmixing and 4K downscaling create a composable rendering pipeline.
- **Decoupled UI** — The uosc UI is a self-contained Lua package (`scripts/uosc/`) that communicates via `script-message-to` IPC with other scripts.
- **Script-to-script IPC** — Scripts communicate through mpv's `script-message` / `script-message-to` system, not direct function calls. `quality-menu.lua` detects uosc and switches between native OSD and uosc menus.

## Layers

**Configuration Layer:**
- Purpose: Define player behavior, video/audio rendering settings, input bindings, and profile presets
- Location: `.` (root)
- Contains: `mpv.conf`, `profiles.conf`, `input.conf`
- Depends on: Nothing (read by mpv.exe at startup)
- Used by: All other layers (sets environment for scripts and shaders)

**Script Configuration Layer:**
- Purpose: Per-script option files that Lua scripts read on initialization
- Location: `script-opts/`
- Contains: `uosc.conf`, `thumbfast.conf`, `quality-menu.conf`
- Depends on: The corresponding Lua scripts
- Used by: `scripts/uosc/main.lua`, `scripts/thumbfast.lua`, `scripts/quality-menu.lua`

**Scripting Layer:**
- Purpose: Extend mpv with custom UI, autoloading, thumbnails, and stream quality selection
- Location: `scripts/`
- Contains: Lua scripts — `autoload.lua`, `thumbfast.lua`, `quality-menu.lua`, `uosc/` (package)
- Depends on: mpv Lua API (`mp.*` modules), `script-opts/` configs
- Used by: End user (via input bindings), each other (via `script-message-to` IPC)

**Rendering Shader Layer:**
- Purpose: Provide GLSL real-time post-processing for video upscaling, chroma upscaling, and downscaling
- Location: `shaders/`
- Contains: 5 `.glsl` files — `FSRCNNX_x2_16-0-4-1.glsl`, `ravu_z_ar_r3.glsl`, `krigbl.glsl`, `CfL_Prediction.glsl`, `ssimds.glsl`
- Depends on: `vo=gpu-next` renderer (set in `mpv.conf`), profile loading from `profiles.conf`
- Used by: `mpv.exe` GPU pipeline at render time

**Font Layer:**
- Purpose: Provide icon glyphs and textures for the uosc UI overlay
- Location: `fonts/`
- Contains: `uosc_icons.otf`, `uosc_textures.ttf`
- Depends on: uosc main.lua loading them via mpv's font system
- Used by: `scripts/uosc/main.lua`

**Binary/Executable Layer:**
- Purpose: Provide the self-contained mpv player and supporting binaries for Windows
- Location: `.` (root), `7z/`, `installer/`
- Contains: `mpv.exe`, `mpv.com`, `ffmpeg.exe`, `d3dcompiler_43.dll`, `7z/7zr.exe`, `installer/` scripts
- Depends on: Nothing at config level; `7z/` and `installer/` used only during installation/updates

## Configuration Hierarchy & Override Chain

The configuration follows a cascading override model:

```
mpv.conf (base player settings)
  └─ includes → profiles.conf (quality profiles + conditional auto-profiles)
       ├── [Fast] profile
       ├── [Balanced] profile (default via `profile=Balanced`)
       ├── [HighQuality] profile
       ├── [Downmix-Audio-5.1] (auto-cond: channel-count >= 5)
       ├── [Downmix-Audio-7.1] (auto-cond: channel-count >= 7)
       └── [4k-Downscaling] (auto-cond: height >= 2160 or width >= 3840)

input.conf (key bindings → script-bindings / mpv commands)
  └── References scripts via: script-binding uosc/<action>, script-binding quality_menu/<action>

script-opts/*.conf (per-script options, read by each Lua script on init)
  ├── uosc.conf → read by scripts/uosc/main.lua
  ├── thumbfast.conf → read by scripts/thumbfast.lua
  └── quality-menu.conf → read by scripts/quality-menu.lua
```

## Data Flow

**Playback Initiation:**

1. `mpv.exe` starts, reads `mpv.conf`
2. `mpv.conf` sets `vo=gpu-next`, `gpu-api=d3d11`, `hwdec=auto-safe`
3. `mpv.conf` includes `profiles.conf` via `include="~~/profiles.conf"`
4. `mpv.conf` sets default profile `profile=Balanced` → `profiles.conf[Balanced]` loads default shaders and scalers
5. User opens a file (or drag-and-drop)
6. Auto-profile conditions evaluate:
   - If 4K content → `[4k-Downscaling]` activates, clears default shaders, loads `ssimds.glsl` instead
   - If multi-channel audio → `[Downmix-Audio-5.1]` or `[Downmix-Audio-7.1]` activates, applies stereo downmix filter
7. Lua scripts fire event hooks:
   - `autoload.lua` (on `file-loaded`) scans directory for adjacent files and appends to playlist
   - `thumbfast.lua` spawns a subprocess thumbnailer for timeline previews
   - `quality-menu.lua` (if URL detected) optionally fetches stream formats via `yt-dlp` subprocess

**Keybinding Dispatch:**

```
User input (key/mouse)
  → mpv checks input.conf for matching binding
  → If native command (e.g., `seek 5`, `cycle pause`): executes directly
  → If script-binding (e.g., `script-binding uosc/menu`):
       → mpv routes to named script's named binding
       → Script executes Lua callback
       → Script may call mp.commandv() for mpv commands or script-message-to for IPC
```

**Script-to-Script IPC (quality-menu ↔ uosc):**

```
quality-menu.lua (on uosc availability detected)
  → mp.commandv('script-message-to', 'uosc', 'get-version', ...)
  → uosc responds with 'uosc-version' script-message
  → quality-menu now knows uosc is available and uses its menu API
  → When user triggers quality menu:
      → quality-menu calls mp.commandv('script-message-to', 'uosc', 'open-menu', json)
      → uosc renders the native-style menu
      → User selects an item → uosc fires the item's value (script-message-to back to quality-menu)
      → quality-menu receives 'video-format-set' or 'audio-format-set', applies ytdl-format
```

**State Management:**
- State is managed **entirely inside mpv's property system** — there is no external state store
- `mpv.conf` sets initial properties; runtime changes go through mpv commands
- Lua scripts store internal state in Lua module-level variables (e.g., `url_data` table in `quality-menu.lua`)
- Scripts observe mpv properties via `mp.observe_property()` for reactive updates
- uosc manages its own UI state (element visibility, animation state, menu stack) internally in `main.lua`

## Key Abstractions

**Quality Profiles:**
- Purpose: Encapsulate complete rendering configurations (shaders, scalers, dither, deband) into named presets
- Files: `profiles.conf` lines 5–44
- Pattern: mpv's native `[ProfileName]` with `profile-desc` and settings
- Usage: `profile=Balanced` in `mpv.conf` as default; `apply-profile HighQuality` for runtime switching

**Conditional Auto-Profiles:**
- Purpose: Apply settings automatically when a condition is met, without user intervention
- Files: `profiles.conf` lines 61–81
- Pattern: `profile-cond=<expression>` + `profile-restore=copy-equal`
- Examples: Audio downmixing triggers on channel-count; 4K downscaling triggers on resolution
- Behavior: Evaluated each time a file is loaded; restores previous settings when condition becomes false

**uosc Element System:**
- Purpose: Modular UI component architecture for the custom on-screen controller
- Files: `scripts/uosc/elements/*.lua`
- Pattern: Each element extends the `Element` base class (`elements/Element.lua`), registered via `elements/Elements.lua`
- Elements: `Timeline`, `Controls`, `Volume`, `TopBar`, `Menu`, `PauseIndicator`, `BufferingIndicator`, `Speed`, `Curtain`, `WindowBorder`, `Button`, `CycleButton`, `ManagedButton`
- Communication: Elements interact through `Elements.lua` state dispatcher; external IPC via `script-message-to` handlers in `main.lua`

**Stream Quality Selection:**
- Purpose: Change video/audio stream quality on-the-fly for streaming content (yt-dlp)
- Files: `scripts/quality-menu.lua`
- Pattern: Spawns `yt-dlp -J` subprocess asynchronously to fetch available formats; renders menu via either OSD overlay or uosc menu integration; applies selected format via `file-local-options/ytdl-format` and reloads

## Entry Points

**Application Entry:**
- Location: `mpv.exe`
- Triggers: User launches the executable (or drags media onto it)
- Responsibilities: Initializes player, reads all configuration, loads scripts, opens media

**Startup Configuration:**
- Location: `mpv.conf`
- Triggers: Loaded automatically by mpv.exe on startup
- Responsibilities: Sets rendering backend, window behavior, cache, audio, subtitles; includes `profiles.conf`; selects default profile

**Input Dispatch:**
- Location: `input.conf`
- Triggers: User presses a key or clicks a mouse button during playback
- Responsibilities: Maps physical inputs to mpv commands or script bindings; defines the uosc right-click context menu hierarchy (commented out as reference)

**Script Bindings:**
- Location: `scripts/quality-menu.lua` (lines 1188–1190), `scripts/uosc/main.lua` (via `mp.add_key_binding`)
- Triggers: Via `script-binding <script_name>/<binding_name>` from `input.conf`
- Responsibilities: Execute Lua callbacks that manage menus, UI toggles, quality switching

## Error Handling

**Strategy:** Defensive defaulting per mpv convention — unrecognized options are silently ignored; scripts use `msg.error()` for logging but rarely throw.

**Patterns:**
- **Script initialization guards**: `quality-menu.lua` checks if `utils.parse_json` succeeds before using format data
- **Async subprocess error handling**: `quality-menu.lua` (lines 596–638) checks `result.status`, `result.error_string`, `result.stdout` after yt-dlp subprocess; shows OSD message on failure
- **Null/missing property guards**: Lua scripts check `mp.get_property()` return values for `nil` before use (e.g., `quality-menu.lua` line 502 `if not path then return nil end`)
- **Graceful degradation**: If uosc is not detected, `quality-menu.lua` falls back to native OSD overlay rendering instead of uosc menus
- **mpv ignores unknown options** — config files that reference options not in the user's mpv version will fail silently; no exception handling in config layer

## Cross-Cutting Concerns

**Logging:**
- Approach: mpv's built-in `msg` module (`msg.log()`, `msg.info()`, `msg.warn()`, `msg.error()`, `msg.verbose()`)
- Usage: Scripts log at `info` and `verbose` levels; controlled by `--msg-level` or `msg-level` config option
- Files: All Lua scripts use `msg`; `quality-menu.lua` uses it extensively for yt-dlp diagnostics

**Validation:**
- Approach: Minimal — mpv validates config syntax at parse time and rejects unknown options with warnings to stderr/console
- Script options: `mp.options.read_options()` provides basic reading of `script-opts/*.conf` files; no schema validation
- Runtime validation: `quality-menu.lua` validates JSON input from yt-dlp via `utils.parse_json()` error return

**Authentication:**
- Approach: Not applicable. The project has no user authentication.
- The `quality-menu.lua` passes through any existing `ytdl-raw-options` from mpv properties; authentication for streaming (e.g., cookies) is delegated to `yt-dlp` and configured separately by the user.

**Performance:**
- Approach: Three quality profiles provide trade-offs. `Balanced` is default. `HighQuality` uses heavy neural shaders (FSRCNNX). `Fast` disables all shaders and debanding.
- Conditional profile `[4k-Downscaling]` clears all shaders and uses `ssimds.glsl` alone to prevent GPU overload on high-resolution content.

---

*Architecture analysis: 2026-07-13*

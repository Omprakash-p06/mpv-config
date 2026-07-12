# Codebase Structure

**Analysis Date:** 2026-07-13

## Directory Layout

```
mpv-config/
├── mpv.conf                       # Main mpv player configuration (entry point)
├── profiles.conf                  # Quality rendering profiles + conditional auto-profiles
├── input.conf                     # Key/mouse bindings + context menu definition
├── settings.xml                   # Updater settings (channel, arch, autodelete)
├── updater.bat                    # Windows batch script for self-updating
│
├── scripts/                       # Lua extension scripts
│   ├── autoload.lua               # Auto-load adjacent media into playlist
│   ├── thumbfast.lua              # High-performance timeline thumbnailer
│   ├── quality-menu.lua           # Stream quality selector (yt-dlp integration)
│   └── uosc/                      # uosc custom on-screen controller package
│       ├── main.lua               # uosc entry point (1255 lines)
│       ├── elements/              # UI component modules
│       │   ├── Element.lua        # Base class for all UI elements
│       │   ├── Elements.lua       # Registry/manager of all elements
│       │   ├── Timeline.lua       # Seekbar/timeline widget
│       │   ├── Controls.lua       # Bottom control bar
│       │   ├── Volume.lua         # Volume slider widget
│       │   ├── TopBar.lua         # Top bar with title + window controls
│       │   ├── Menu.lua           # Context/popup menu system
│       │   ├── PauseIndicator.lua # Pause state overlay
│       │   ├── BufferingIndicator.lua
│       │   ├── Curtain.lua        # Dimming overlay
│       │   ├── Speed.lua          # Speed control widget
│       │   ├── WindowBorder.lua   # Window chrome in no-border mode
│       │   ├── Button.lua         # Generic button component
│       │   ├── CycleButton.lua    # Toggle/cycle button
│       │   ├── ManagedButton.lua  # State-managed button
│       │   └── Updater.lua        # Auto-update UI component
│       ├── lib/                   # Shared uosc utility modules
│       │   ├── std.lua            # Standard library polyfills/extensions
│       │   ├── ass.lua            # ASS subtitle drawing helpers
│       │   ├── utils.lua          # General utility functions
│       │   ├── buttons.lua        # Button definition/creation helpers
│       │   ├── text.lua           # Text measurement utilities
│       │   ├── cursor.lua         # Cursor management
│       │   ├── char_conv.lua      # Character encoding conversion
│       │   ├── intl.lua           # Internationalization module
│       │   └── menus.lua          # Menu building utilities
│       ├── intl/                  # Locale/i18n data files
│       │   ├── de.json, es.json, fr.json, ro.json
│       │   ├── ru.json, tr.json, uk.json, zh-hans.json
│       ├── char-conv/             # Character conversion data
│       │   └── zh.json
│       └── bin/                   # Native binary helpers (for ziggy menu)
│           ├── ziggy-windows.exe
│           ├── ziggy-linux
│           └── ziggy-darwin
│
├── script-opts/                   # Per-script configuration files
│   ├── uosc.conf                  # uosc colors, layout, behavior (220 lines)
│   ├── thumbfast.conf            # Thumbnailer sizing, paths, performance
│   └── quality-menu.conf         # Quality menu keybinds, display columns
│
├── shaders/                       # GLSL real-time rendering shaders
│   ├── FSRCNNX_x2_16-0-4-1.glsl  # Neural network luma upscaler (HighQuality)
│   ├── ravu_z_ar_r3.glsl         # Efficient luma upscaler (Balanced)
│   ├── krigbl.glsl                # Bilateral chroma upscaler (HighQuality)
│   ├── CfL_Prediction.glsl       # Chroma-from-luma predictor (Balanced)
│   └── ssimds.glsl                # SSIM-based downscaler (4K content)
│
├── fonts/                         # UI icon fonts for uosc
│   ├── uosc_icons.otf
│   └── uosc_textures.ttf
│
├── mpv/                           # mpv runtime directory (fonts.conf)
│   └── fonts.conf                 # Fontconfig XML for Windows font resolution
│
├── installer/                     # Windows installation/uninstallation scripts
│   ├── mpv-install.bat
│   ├── mpv-uninstall.bat
│   ├── mpv-icon.ico
│   └── updater.ps1                # PowerShell update script
│
├── 7z/                            # 7-Zip executable for extraction
│   └── 7zr.exe
│
├── doc/                           # Reference documentation (opt-in downloads)
│   ├── manual.pdf                 # mpv manual
│   └── mpbindings.png             # Default keybinding reference
│
├── .planning/                     # GSD project planning artifacts
│   ├── PROJECT.md, ROADMAP.md
│   ├── MILESTONES.md, REQUIREMENTS.md, STATE.md
│   ├── config.json
│   ├── codebase/                  # Target for this analysis
│   ├── debug/                     # Debugging investigation artifacts
│   ├── research/                  # Research docs (STACK.md, ARCHITECTURE.md, etc.)
│   └── phases/                    # Implementation phase plans
│       ├── 01-core-configuration-and-modernx-ui/
│       └── 02-shaders-quality-profiles-and-fine-tuning/
│       └── 03-extensions-and-verification/
│
├── .gitignore
├── CLAUDE.md                      # Project context for AI coding tools
├── README.md                      # User-facing documentation
│
└── [gitignored binaries]          # Not committed but present in working copy
    ├── mpv.exe                    # mpv media player binary
    ├── mpv.com                    # Console-mode mpv launcher
    ├── ffmpeg.exe                 # FFmpeg binary (used by thumbfast)
    ├── d3dcompiler_43.dll         # Direct3D compiler (legacy fallback)
    └── settings.xml               # Updater persistent settings
```

## Directory Purposes

**Root (`.`):**
- Purpose: Top-level configuration and entry points. All active config files live here.
- Contains: `mpv.conf`, `profiles.conf`, `input.conf`, `settings.xml`, binaries
- Key files: `mpv.conf` — primary configuration entry point; `profiles.conf` — rendering profile definitions

**`scripts/`:**
- Purpose: Lua extension scripts that extend mpv functionality at runtime
- Contains: Standalone `.lua` files + `uosc/` package directory
- Key files: `quality-menu.lua` (1284 lines, largest custom script); `uosc/main.lua` (1255 lines, core UI)
- Pattern: Scripts are flat `.lua` files at the top level; the `uosc/` package uses subdirectories for modularity

**`script-opts/`:**
- Purpose: Configuration files read by individual scripts at initialization
- Contains: `.conf` files corresponding 1:1 with script names
- Key files: `uosc.conf` (220 lines) — highly customized UI layout and styling
- Pattern: mpv convention: `scripts/<name>.lua` reads `script-opts/<name>.conf` via `mp.options.read_options()`

**`shaders/`:**
- Purpose: GLSL shader files loaded dynamically by profiles at runtime
- Contains: 5 `.glsl` files
- Key files: `FSRCNNX_x2_16-0-4-1.glsl` — heavy neural upscaler; `ssimds.glsl` — 4K downscaler
- Pattern: Referenced from `profiles.conf` via `glsl-shader="~~/shaders/<filename>.glsl"` paths

**`scripts/uosc/`:**
- Purpose: Complete custom on-screen controller package (third-party, vendored)
- Contains: `main.lua` (entry point), `elements/` (UI components), `lib/` (utilities), `intl/` (localizations), `bin/` (native binaries)
- Structure: Modular component architecture — each UI widget is a separate Lua module in `elements/`

**`scripts/uosc/elements/`:**
- Purpose: Individual UI widget modules for the uosc interface
- Contains: 15 Lua files + 1 zip
- Key files: `Element.lua` — base class; `Elements.lua` — registry; `Timeline.lua` — seekbar; `Menu.lua` — context menus
- Pattern: Class-based OOP in Lua — `Element` base class with `init()`, `render()`, `destroy()` interface

**`scripts/uosc/lib/`:**
- Purpose: Shared utility libraries for uosc
- Contains: 9 Lua modules (`std.lua`, `ass.lua`, `utils.lua`, `buttons.lua`, `text.lua`, `cursor.lua`, `char_conv.lua`, `intl.lua`, `menus.lua`)
- Key files: `std.lua` — Lua standard library extensions; `ass.lua` — ASS drawing primitives
- Pattern: Imported via `require('lib/<name>')` from the uosc package context

**`fonts/`:**
- Purpose: Icon and texture font files used by uosc for UI glyphs
- Contains: `uosc_icons.otf` (icon font), `uosc_textures.ttf` (texture glyphs)
- Pattern: Loaded by mpv's fontconfig; referenced by uosc via libass

**`installer/`:**
- Purpose: Windows installation, uninstallation, and update scripts
- Contains: Batch and PowerShell scripts
- Used for: One-time setup only; not used during normal playback

## Key File Locations

**Entry Points:**
- `mpv.exe`: Application binary — user launches this
- `mpv.conf`: Configuration entry point — loaded automatically by mpv.exe
- `scripts/uosc/main.lua`: uosc UI initialization — loaded as mpv script

**Configuration:**
- `mpv.conf`: Primary player configuration (46 lines)
- `profiles.conf`: Quality and conditional profiles (81 lines)
- `input.conf`: Key bindings and context menu (65 lines)
- `script-opts/uosc.conf`: UI layout and theming (220 lines)
- `script-opts/thumbfast.conf`: Thumbnailer settings (41 lines)
- `script-opts/quality-menu.conf`: Quality menu settings (103 lines)

**Core Logic:**
- `profiles.conf` lines 5–44: Three quality rendering profiles (`Fast`, `Balanced`, `HighQuality`)
- `profiles.conf` lines 61–81: Conditional auto-profiles (audio downmixing, 4K downscaling)
- `scripts/quality-menu.lua`: Stream format fetching, parsing, and selection logic
- `scripts/uosc/main.lua`: UI element lifecycle, input dispatching, IPC handlers

**Testing:**
- Not applicable. This is a configuration project; there are no test files or test frameworks.

## Naming Conventions

**Files:**
- `snake_case.conf` — All configuration files (`mpv.conf`, `profiles.conf`, `input.conf`, `thumbfast.conf`, `quality-menu.conf`)
- `snake_case.lua` — All Lua scripts and modules (`autoload.lua`, `quality-menu.lua`, `thumbfast.lua`)
- `PascalCase.glsl` — Shader files with descriptive names (`FSRCNNX_x2_16-0-4-1.glsl`, `CfL_Prediction.glsl`, `KrigBilateral` abbreviated as `krigbl.glsl`)
- `PascalCase.lua` — uosc UI element components (`Timeline.lua`, `Controls.lua`, `TopBar.lua`, `PauseIndicator.lua`)
- `lowercase.lua` — uosc library modules (`std.lua`, `ass.lua`, `utils.lua`, `text.lua`, `cursor.lua`)

**Directories:**
- `lowercase/` — All directories use lowercase names (`scripts/`, `shaders/`, `fonts/`, `installer/`, `script-opts/`)
- `snake_case/` — Within uosc: `char-conv/` uses hyphen

**Configuration Keys:**
- `snake_case` — All mpv property/option names (`glsl-shaders-clr`, `dither-depth`, `save-position-on-quit`, `demuxer-readahead-secs`)
- `kebab-case` — uosc option names and element IDs (`timeline_style`, `controls_size`, `top_bar_persistency`)

**Script Bindings:**
- `script_name/action_name` — mpv script-binding format (`uosc/menu`, `quality_menu/video_formats_toggle`, `uosc/toggle-ui`)
- `script-message-to target action` — IPC pattern (`script-message-to uosc flash-timeline`, `script-message-to quality-menu uosc-version`)

## Where to Add New Code

**New Feature (Script):**
- Implementation: `scripts/<name>.lua`
- Configuration: `script-opts/<name>.conf`
- Keybindings: Add entries to `input.conf` (both live bindings and context menu commented entries)
- Pattern: Follow `quality-menu.lua` structure — `require 'mp'`, use `mp.options.read_options()`, register bindings via `mp.add_key_binding()`, communicate via `script-message-to`

**New Shader:**
- Place in `shaders/<name>.glsl`
- Reference in `profiles.conf` under the appropriate profile(s) via `glsl-shader="~~/shaders/<name>.glsl"`
- If it replaces an existing shader in a profile, update the `glsl-shader` line for that profile
- If it's a conditional shader (e.g., for specific content types), add a new profile with `profile-cond`

**New Profile:**
- Add to `profiles.conf` using `[ProfileName]` syntax
- If conditional: use `profile-cond=<expression>` + `profile-restore=copy-equal`
- If manual: reference via `apply-profile ProfileName` in `input.conf` or script call
- To make it the default: change `profile=<name>` in `mpv.conf`

**New uosc Element:**
- Create file in `scripts/uosc/elements/<Name>.lua`
- Follow the Element base class pattern from `Element.lua` (implement `init()`, `render()`, `destroy()`)
- Register in `scripts/uosc/elements/Elements.lua`

**New Layout/Theme:**
- Modify `script-opts/uosc.conf` — all visual customization is there
- Key sections: `controls=` (control row items), `color=` (palette), `opacity=` (transparency), `controls_size`, `timeline_size`, `top_bar_*`

**New Keybinding:**
- Add to `input.conf` with format: `KEY    action`
- For script bindings: `KEY    script-binding <script_name>/<binding_name>`
- For context menu entries: add commented line with `#! Menu > Submenu > Item` syntax

## Special Directories

**`.planning/`:**
- Purpose: GSD workflow planning artifacts (phases, research, state tracking)
- Generated: No (manually curated by AI/developer)
- Committed: Yes — these are project documents, not build artifacts
- Structure: Top-level planning docs (`PROJECT.md`, `ROADMAP.md`, `MILESTONES.md`, `REQUIREMENTS.md`, `STATE.md`), `research/` (preliminary analysis), `phases/` (implementation plans), `codebase/` (this document and future analyses), `debug/` (investigation notes)

**`installer/`:**
- Purpose: Windows installation/uninstallation helper scripts
- Generated: No (written manually)
- Committed: Yes (gitignored separately? No — committed via `installer/` in root; listed in `.gitignore` under individual rule)

**`7z/`:**
- Purpose: Contains `7zr.exe` — 7-Zip standalone extraction binary used by the updater
- Generated: No (vendored binary)
- Committed: No (listed in `.gitignore` under `7z/`)

**`scripts/uosc/bin/`:**
- Purpose: Precompiled native binaries used by uosc (ziggy menu renderer)
- Generated: No (third-party binaries)
- Committed: Yes (required for uosc functionality)

---

*Structure analysis: 2026-07-13*

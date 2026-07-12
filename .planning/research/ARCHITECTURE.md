# Architecture Research

**Domain:** MPV Player Configuration
**Researched:** 2026-07-12
**Confidence:** HIGH

## Standard Architecture

### System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                          mpv core                           │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐        │
│  │ mpv.conf│  │input.conf│ │profiles │  │script-  │        │
│  │         │  │          │ │  .conf  │  │ opts/   │        │
│  └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘        │
│       │            │            │            │              │
├───────┴────────────┴────────────┴────────────┴──────────────┤
│                         Lua Scripts                         │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────┐    │
│  │                    ModernX OSC                      │    │
│  │  ┌───────────────────────────────────────────────┐  │    │
│  │  │               thumbfast (Lua)                 │  │    │
│  │  └───────────────────────────────────────────────┘  │    │
│  └─────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────┤
│                       GPU Shader Pipeline                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                   │
│  │Luma Scale│  │Chroma Scl│  │Debanding │                   │
│  │ (Ravu/FSR)│  │ (CfL/Krig│  │ (Builtin)│                   │
│  └──────────┘  └──────────┘  └──────────┘                   │
└─────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

| Component | Responsibility | Typical Implementation |
|-----------|----------------|------------------------|
| `mpv.conf` | Core playback settings, caches, directories, defaults. | Main configuration file. |
| `input.conf` | Custom user keybindings, profile switching keys, deband toggle. | Main keybind file. |
| `profiles.conf` | Performance profiles (HighQuality, Balanced, Fast) and conditional hardware-decoding triggers. | Included by `mpv.conf`. |
| `scripts/` | Extension scripts for custom features (OSC UI, thumbnails, autoload). | Lua scripts inside the `scripts` folder. |
| `shaders/` | GLSL post-processing files loaded conditionally. | Hook scripts called by profiles or keybinds. |
| `script-opts/` | Individual configuration files for loaded Lua scripts (e.g. `modernx.conf`). | Text configuration files. |

## Recommended Project Structure

```
.
├── mpv.conf                  # Core configuration
├── input.conf                # User hotkeys and profile triggers
├── profiles.conf             # Quality & hardware-conditional profiles
├── fonts/                    # Material Iconic and custom OSC fonts
│   └── Material-Design-Iconic-Font.ttf
├── script-opts/              # Configuration files for Lua scripts
│   └── modernx.conf          # ModernX UI custom parameters
├── scripts/                  # Extensions and features
│   ├── modernx.lua           # Netflix-style minimalist OSC UI
│   ├── thumbfast.lua         # Seek bar hovering preview generator
│   └── autoload.lua          # Automatically add adjacent files to playlist
└── shaders/                  # Performance upscalers & filters
    ├── FSRCNNX_x2_16-0-4-1.glsl
    ├── ravu_z_ar_r3.glsl
    ├── krigbl.glsl
    ├── CfL_Prediction.glsl
    └── ssimds.glsl
```

### Structure Rationale

- **Root level configs (`mpv.conf`, `input.conf`, `profiles.conf`)**: Organized directly at root level to meet mpv's core loading structure (both for standard system locations and for portable installations).
- **`fonts/`**: Keeps custom fonts separated; mpv loads any font placed in this directory automatically, removing the need for system-wide font installation.
- **`shaders/`**: Keeps post-processing GLSL scripts separated. This makes referencing paths (`~~/shaders/name.glsl`) clean and uniform.

## Architectural Patterns

### Pattern 1: Performance Profiles

**What:** Defines high, balanced, and low quality profiles inside `profiles.conf` to accommodate different hardware and contents.
**When to use:** Crucial for user satisfaction; prevents dropped frames on weaker GPUs while utilizing high-quality shaders on powerful systems.
**Trade-offs:** Users need to know how to switch profiles (or we must configure automatic switching).

**Example:**
```text
# profiles.conf
[HighQuality]
glsl-shaders-clr
glsl-shader="~~/shaders/FSRCNNX_x2_16-0-4-1.glsl"
glsl-shader="~~/shaders/krigbl.glsl"

[Balanced]
glsl-shaders-clr
glsl-shader="~~/shaders/ravu_z_ar_r3.glsl"
glsl-shader="~~/shaders/CfL_Prediction.glsl"
```

### Pattern 2: Conditional HDR Triggering

**What:** Uses mpv's conditional profile system to automatically configure tone-mapping and color spaces depending on whether the source video is HDR and the display width/height.
**When to use:** When playing HDR content on SDR displays or when passing through HDR data to HDR monitors.
**Trade-offs:** Relies on correct video metadata from the file demuxer.

## Data Flow

### Request Flow (Shader Loading)

```
[User presses '1' or '2'] (keybind in input.conf)
    ↓
[mpv applies profile] (e.g. HighQuality)
    ↓
[glsl-shaders parameter updated]
    ↓
[GPU executes shaders in order: Luma Scaling -> Chroma Scaling -> Output Dithering]
```

### Key Data Flows

1. **ModernX UI Thumbnail Preview:**
   ModernX OSC monitors cursor hover coordinates on the seekbar and communicates with `thumbfast.lua` script via script messages to generate, cache, and display the hover preview frame at the correct timeline position.

## Anti-Patterns

### Anti-Pattern 1: Absolute Paths in Config

**What people do:** Write config path as `C:\Users\Name\AppData\Roaming\mpv\shaders\shader.glsl`.
**Why it's wrong:** Breaks configuration portability across different user accounts or portable installations.
**Do this instead:** Always use the relative directory alias `~~/` (e.g., `~~/shaders/shader.glsl`).

### Anti-Pattern 2: Combining multiple heavy upscaling shaders

**What people do:** Load FSRCNNX, Ravu, and NNEDI3 together.
**Why it's wrong:** Results in redundant calculations, destroys image quality, and causes massive frame drops.
**Do this instead:** Use clear profiling paths where only one primary luma scaler is active.

## Sources

- [mpv Reference Manual — Profiles section](https://mpv.io/manual/master/#profiles)
- [po5/thumbfast Integration Documentation](https://github.com/po5/thumbfast#integration)

---
*Architecture research for: MPV Player Configuration*
*Researched: 2026-07-12*

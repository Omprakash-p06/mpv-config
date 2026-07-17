# Cinematic Glass — MPV Configuration

A minimalist, high-fidelity configuration for **mpv** on Windows. Combines premium video rendering (GLSL upscaling, debanding, 10-bit dither) with the modern **uosc** interface and timeline thumbnail previews.

## Preview

![Player View](doc/player_view.jpg)
*Cinematic Glass Interface with Subtitles and 8px Progress Bar*

![Profiles Menu](doc/menu_profiles.png)
*Right-click Context Menu with active profile checkmark indicator*

---

## Features

- **uosc UI** — Minimalist on-screen controller with right-click context menu, hierarchical settings, and clean glass-panel popups
- **thumbfast** — Hover-frame thumbnails on the timeline seekbar
- **Stream quality menu** — Per-URL video/audio format selection via `Q` / `Alt+Q`; reset to default via context menu
- **Dynamic Quality Profiles** — Switch between `HighQuality`, `Balanced`, and `Fast` rendering profiles directly from the context menu (with checkmark tick indicator showing the active profile)
- **Quality Orchestrator Script** — Backend Lua script (`quality-profiles.lua`) manages profile transitions, prevents option persistence bugs (like disabled dithering sticking), and applies custom GLSL shader chains dynamically
- **Conditional 4K downscaling** — `ssimds.glsl` loads automatically for ≥3840×2160 content to prevent GPU overload without colliding with upscaling shaders
- **Enhanced 8px Progress Bar** — Thicker, highly visible minimized timeline progress bar at the bottom of the window
- **Multi-channel downmixing** — 5.1/7.1 → stereo with LFE lowpass and dialogue-preserving pan matrices
- **Auto-debanding** — 2-iteration debanding with anime-tuned threshold (64) in Balanced profile
- **Autoplaylist** — Adjacent media files auto-appended to the play queue

---

## Directory Structure

```
mpv-config/
├── mpv.conf                  # Core player settings
├── input.conf                # Key bindings & context menu
├── profiles.conf             # Quality presets & conditional profiles
├── script-opts/
│   ├── uosc.conf             # uosc UI configuration
│   ├── thumbfast.conf        # Thumbnail preview settings
│   └── auto-quality.conf     # Automatic quality adaptation (future)
├── scripts/
│   ├── autoload.lua          # Directory playlist loader
│   ├── thumbfast.lua         # Timeline thumbnail generator
│   ├── quality-menu.lua      # Stream quality selector
│   ├── quality-profiles.lua  # Dynamic rendering profile orchestrator
│   └── uosc/                 # uosc OSC package
├── fonts/
│   ├── uosc_icons.otf        # Material Icons for UI buttons
│   └── uosc_textures.ttf     # Texture atlas for seekbar etc.
└── shaders/                  # GLSL post-processing shaders
    ├── FSRCNNX_x2_16-0-4-1.glsl
    ├── ravu_z_ar_r3.glsl
    ├── krigbl.glsl
    ├── CfL_Prediction.glsl
    └── ssimds.glsl
```

---

## Installation

1. **Locate your mpv config directory**:
   - Windows: `%APPDATA%\mpv\` (typically `C:\Users\<You>\AppData\Roaming\mpv\`)

2. **Copy files** into that directory:
   - Place `mpv.conf`, `input.conf`, `profiles.conf` at the root
   - Place `script-opts/`, `scripts/`, `fonts/`, `shaders/` directories and their contents

   Final structure should look like:
   ```
   %APPDATA%\mpv\
   ├── mpv.conf
   ├── input.conf
   ├── profiles.conf
   ├── script-opts\
   ├── scripts\
   ├── fonts\
   └── shaders\
   ```

3. **Install fonts** (one-time):
   - Open `fonts/uosc_icons.otf` and click **Install** (provides Material Icons for UI button labels)
   - Open `fonts/uosc_textures.ttf` and click **Install** (provides seekbar textures)

4. **Run mpv** — open any video file. Right-click to access the full context menu.

---

## Quick Reference

### Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `Space` | Play / Pause |
| `→` / `←` | Seek ±5 seconds |
| `↑` / `↓`, `Wheel Up/Down` | Volume ±2% |
| `Right Click` | Open context menu |
| `Tab` | Toggle UI overlay |
| `Q` | Stream video quality selector |
| `Alt+Q` | Stream audio quality selector |
| `C` | Open subtitle track selector |
| `F` | Toggle fullscreen |
| `M` | Toggle mute |
| `S` | Screenshot |

### Context Menu (Right-Click)

- **Open** — File, Playlist, Chapters, Show in Explorer
- **Quality** — Stream Video Quality (Q), Stream Audio Quality (Alt+Q), Audio Track, Reset to Default
- **Video** — Profiles (High Quality / Balanced / Fast), Shaders toggle, Debanding toggle
- **Subtitles** — Load Local, Select Track, Size ±, Delay ±
- **Audio** — Dialogue Normalization toggle, Cycle Audio Channels
- **Tools** — Console (Open/Close), Open Config Folder
- **Exit Player**

### Rendering Profiles

| Profile | Upscaler | Chroma | Dither | When to Use |
|---------|----------|--------|--------|-------------|
| **HighQuality** | FSRCNNX (neural) | KrigBilateral | 10-bit temporal | High-end GPU, SD/HD content |
| **Balanced** *(default)* | Ravu (zoom) | CfL Prediction | Auto temporal | General use, all GPUs |
| **Fast** | Bilinear | Bilinear | Off | Integrated GPUs, battery saving |

4K content ≥3840×2160 automatically loads **ssimds.glsl** (SSIM-preserving downscaler) regardless of selected profile.

---

## Notes

- **Windowed mode** runs at **75% of screen size** by default (`autofit=75%x75%`)
- **Cursor** auto-hides after 1 second of inactivity
- **Save position on quit** is enabled
- **Pause indicator** is static (always centered on pause)
- **Timeline / Progress Bar** — Progress bar is 8px thick for high visibility. The main timeline sits above controls with a 20px gap; subtitles sit ~22px above the timeline.
- **Top bar** always visible, showing media title (stripped of `[Group]` tags and file extensions)
- **Window controls** (minimize/maximize/close) always white with dark shadow for visibility on bright content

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

## Installation & Setup

You can set up this configuration using one of the following two methods:

### Method 1: Portable Setup (Highly Recommended)
This is the cleanest and most self-contained method. It keeps your configurations, scripts, and shaders grouped together in the same directory as the player's executable.

1. Go to your `mpv` installation folder (where `mpv.exe` is located, e.g., `C:\Program Files\MPV\`, or your scoop folder `C:\Users\<You>\scoop\apps\mpv\current\`).
2. Create a new folder named **`portable_config`** inside that directory.
3. Copy all folders and files from this repository into the `portable_config` folder:
   - Place `mpv.conf`, `input.conf`, and `profiles.conf` at the root of `portable_config\`.
   - Place the `script-opts\`, `scripts\`, `fonts\`, and `shaders\` folders inside `portable_config\`.

   Your directory layout should look like this:
   ```text
   C:\Program Files\MPV\ (or your main mpv folder)
   ├── mpv.exe
   └── portable_config\
       ├── mpv.conf
       ├── input.conf
       ├── profiles.conf
       ├── script-opts\
       ├── scripts\
       ├── fonts\
       └── shaders\
   ```

### Method 2: Global User Setup
Use this method if you prefer to keep configurations in your user profile:

1. Locate or create your global configuration directory:
   - Press `Win + R`, type `%APPDATA%\mpv` and hit Enter (typically resolves to `C:\Users\<You>\AppData\Roaming\mpv\`).
2. Copy all files and folders from this repository directly into this folder:
   - Place `mpv.conf`, `input.conf`, and `profiles.conf` at the root of the folder.
   - Place the `script-opts\`, `scripts\`, `fonts\`, and `shaders\` folders inside it.

---

### Step 3: Install UI Fonts (Required)
Regardless of the installation method chosen, you **must** install the bundled UI fonts so that the **uosc** interface icons and seekbar textures render correctly:
1. Open the `fonts/` folder (located in this repository or your configuration folder).
2. Right-click **`uosc_icons.otf`** and click **Install** (provides Material Icons for control buttons).
3. Right-click **`uosc_textures.ttf`** and click **Install** (provides texture elements for the seekbar).

4. **Launch mpv** — open any video file. Right-click to access the full context menu and start playing!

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

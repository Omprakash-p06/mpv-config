# Ultra-Minimalist High-Fidelity MPV Configuration

A premium, highly optimized, and performance-balanced configuration for the **mpv** media player on Windows. 

This setup swaps standard player interfaces with the ultra-minimalist, high-performance **uosc** controller (and hover seekbar previews via `thumbfast`), integrates premium GLSL video upscaling/chroma shaders, and includes dynamic stereo audio downmixing filters.

---

## Features

- **Modern OSC UI (uosc)**: Replaces the default OSD with a gorgeous, fluid, and minimalist interface. Right-clicking anywhere opens a comprehensive context menu for rapid settings tuning.
- **Timeline Hover Previews (thumbfast)**: Displays hover frame thumbnails as you scrub or move your mouse along the timeline seekbar.
- **On-the-fly Stream Quality Changer (quality-menu)**: Displays a floating list of video/audio stream qualities on click or using hotkeys, integrating natively with `uosc` menus.
- **Quality-Preserving Scaling Shaders**: Ships with high-quality neural and bilateral GLSL shaders (`FSRCNNX`, `Ravu`, `KrigBilateral`, `CfL Prediction`).
- **Dynamic 4K Downscaling**: A conditional profile (`[4k-Downscaling]`) runs `ssimds.glsl` (SSIM Downscaler) only when playing native 4K media to avoid GPU stutter.
- **Dynamic Audio Downmixing**: Multi-channel tracks (5.1 and 7.1 channels) are lowpassed and downmixed to stereo using professional pan matrices, keeping dialogue clean and audible.
- **Autoplaylist Loader**: Seamlessly appends adjacent media files in the directory to your active queue.

---

## Directory Structure

```
mpv-config/
├── mpv.conf                  # Main startup and player settings
├── input.conf                # Hotkeys mapping and context menu config
├── profiles.conf             # Quality scaling presets and downmixing rules
├── script-opts/              # Plugin-specific configurations
│   ├── uosc.conf
│   ├── thumbfast.conf
│   └── quality-menu.conf
├── scripts/                  # Lua scripts
│   ├── autoload.lua
│   ├── thumbfast.lua
│   ├── quality-menu.lua
│   └── uosc/                 # uosc UI package folder
├── fonts/                    # UI Icon fonts
│   ├── uosc_icons.otf
│   └── uosc_textures.ttf
└── shaders/                  # Real-time post-processing GLSL shaders
    ├── FSRCNNX_x2_16-0-4-1.glsl
    ├── ravu_z_ar_r3.glsl
    ├── krigbl.glsl
    ├── CfL_Prediction.glsl
    └── ssimds.glsl
```

---

## Rendering Quality Profiles

Cycle profiles dynamically using the `y` hotkey:

| Profile | Description | Scale Shader | Chroma Shader | Temporal Dither | Dither Depth |
|---------|-------------|--------------|---------------|-----------------|--------------|
| **HighQuality** | Ultra fidelity | FSRCNNX | KrigBilateral | Yes | 10-bit |
| **Balanced** | Optimal balance | Ravu | CfL Prediction | Yes | Auto |
| **Fast** | Low GPU usage | Bilinear | Bilinear | No | None (Off) |

---

## Control Keybindings

Below are the default player controls configured in `input.conf`:

| Key | Action |
|-----|--------|
| `SPACE` | Play / Pause (with OSD flash indicator) |
| `RIGHT` / `LEFT` | Seek 5 seconds forward / backward |
| `WHEEL_UP` / `WHEEL_DOWN` | Vol Up / Vol Down (+/- 2%) |
| `UP` / `DOWN` | Vol Up / Vol Down (+/- 2%) |
| `MOUSE_BTN2` (Right Click) | Open UOSC Context Menu |
| `TAB` | Toggle seekbar UI elements overlay |
| `F` | Open Stream Video Quality Menu |
| `Alt+F` | Open Stream Audio Quality Menu |
| `y` | Cycle quality profiles (`HighQuality` -> `Balanced` -> `Fast`) |
| `h` | Toggle/Cycle debanding |
| `f` | Toggle Fullscreen |
| `m` | Toggle Mute |
| `s` | Capture Screenshot |

---

## Installation

1. Copy all configuration files, folders (`script-opts`, `scripts`, `fonts`, `shaders`), and config templates (`mpv.conf`, `input.conf`, `profiles.conf`) directly into your local `mpv` configurations folder:
   - On Windows: `%APPDATA%\mpv\`
2. Run `mpv.exe` and enjoy the premium viewing experience!

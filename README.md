# mpv-config

A clean, well-commented mpv configuration for Windows focused on high-fidelity playback with a minimal interface. Built by studying and combining the best ideas from [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config) and [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config).

---

## Screenshots

> Play any video and press `y` to cycle quality profiles. Hover the seekbar for thumbnail previews.

---

## Features

- **Modern UI** — ModernX OSC replaces the default player controls with a minimal, clean overlay
- **Seekbar Thumbnails** — thumbfast generates live preview thumbnails on hover
- **Three Quality Profiles** — cycle between HighQuality / Balanced / Fast with a single key
- **High-quality Shaders** — FSRCNNX, Ravu, KrigBilateral, CfL Prediction, and SSIM downscaler
- **Automatic Audio Downmix** — 5.1 and 7.1 surround tracks auto-downmix to stereo with full dialogue preservation
- **Smart Debanding** — toggle on/off at any time with `H`
- **Conditional 4K Profile** — SSIM downscaling auto-enables on 4K+ content

---

## Directory Structure

```
mpv-config/
├── mpv.conf                  # Core player settings (video, audio, subtitles, OSD, cache)
├── profiles.conf             # Quality profiles, audio downmix, and conditional rules
├── input.conf                # Custom keybindings
│
├── scripts/
│   ├── modernx.lua           # ModernX OSC — replaces the default player UI
│   ├── autoload.lua          # Automatically adds adjacent files to the playlist
│   └── thumbfast.lua         # Background thumbnail generator for seekbar previews
│
├── script-opts/
│   └── thumbfast.conf        # thumbfast configuration (size, hwdec, network, etc.)
│
├── fonts/
│   └── fluent-system-icons.ttf   # Icon font required by ModernX
│
└── shaders/
    ├── FSRCNNX_x2_16-0-4-1.glsl  # Neural luma upscaler (HighQuality profile)
    ├── krigbl.glsl                # Krig Bilateral chroma upscaler (HighQuality profile)
    ├── ravu_z_ar_r3.glsl          # Ravu luma upscaler (Balanced profile)
    ├── CfL_Prediction.glsl        # Chroma from Luma prediction (Balanced profile)
    └── ssimds.glsl                # SSIM-guided downscaler (4K content, auto)
```

---

## Installation

> **Requires:** mpv 0.38 or newer on Windows.

1. **Find your mpv config folder:**
   - `%APPDATA%\mpv` (portable installations may differ — check your mpv directory)

2. **Copy config files:**
   Copy the contents of this repository into your mpv config folder. The structure should match exactly.

3. **Verify fonts:**
   `fonts/fluent-system-icons.ttf` must be present for ModernX icons to render correctly.

4. **Done.** Launch mpv — ModernX and all shaders load automatically.

---

## Keybindings

| Key | Action |
|-----|--------|
| `Space` | Play / Pause |
| `←` / `→` | Seek ±5 seconds |
| `↑` / `↓` | Volume ±2 |
| `Scroll` | Volume ±2 |
| `m` | Toggle mute |
| `f` | Toggle fullscreen |
| `s` | Screenshot |
| `y` | Cycle quality profile (HighQuality → Balanced → Fast) |
| `h` | Toggle debanding on/off |

Default mpv bindings also apply — see the [mpv manual](https://mpv.io/manual/stable/#default-key-bindings).

---

## Quality Profiles

Switch profiles at any time with `y`. The active profile is shown briefly as an OSD message.

| Profile | Shaders | Best For |
|---------|---------|----------|
| **HighQuality** | FSRCNNX + KrigBilateral | Live-action, high-end GPUs |
| **Balanced** | Ravu + CfL Prediction | General use, mid-range GPUs |
| **Fast** | None (bilinear) | Weak GPUs, large files, streaming |

The **4k-Downscaling** profile activates automatically on 4K+ content and uses the SSIM downscaler.

---

## Audio

Multi-channel audio is automatically downmixed to stereo using a Dolby Pro Logic–style pan matrix with LFE lowpass filtering. This preserves center-channel dialogue clarity without clipping.

- **5.1 surround** — activates when channel count is 5 or 6
- **7.1 surround** — activates when channel count is 7 or more

---

## Shaders

All shaders are sourced from:
- [FSRCNNX](https://github.com/igv/FSRCNN-TensorFlow) by igv
- [Ravu](https://github.com/bjin/mpv-prescalers) by bjin
- [KrigBilateral](https://github.com/igv/GNUScripts) by igv
- [CfL Prediction](https://github.com/Artoriuz/glsl-chroma-from-luma-prediction) by Artoriuz
- [SSIM Downscaler](https://github.com/an3223/dotfiles) by an3223

---

## Credits

- [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config) — shader selection and profile structure reference
- [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config) — settings reference and audio downmix formulas
- [ModernX](https://github.com/zydezu/ModernX) by zydezu — OSC UI
- [thumbfast](https://github.com/po5/thumbfast) by po5 — seekbar thumbnail previews
- [autoload.lua](https://github.com/mpv-player/mpv/blob/master/TOOLS/lua/autoload.lua) — mpv project

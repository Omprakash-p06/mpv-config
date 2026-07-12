# Codebase Stack Map

This document maps the technology stack and dependencies of the MPV Player Configuration.

## Core Language & Runtime
- **Runtime**: [mpv media player](https://mpv.io) (v0.38+ recommended, 64-bit Windows builds).
- **Languages**: 
  - **Lua (5.1 / Luajit)**: Scripting engine for UI elements, thumbnail previews, formats menu, and autoload functionality.
  - **GLSL (OpenGL Shading Language)**: Shaders for real-time post-processing, upscaling, downscaling, and chroma reconstruction.

## Player Configuration
- [mpv.conf](file:///c:/Users/OM%20Prakash/Documents/mpv-config/mpv.conf): Global player settings, rendering backend (`vo=gpu-next`, `gpu-api=d3d11`), HW decoding (`hwdec=auto-safe`), and subtitle styles.
- [input.conf](file:///c:/Users/OM%20Prakash/Documents/mpv-config/input.conf): Keybindings mapping and context menu config for `uosc`.
- [profiles.conf](file:///c:/Users/OM%20Prakash/Documents/mpv-config/profiles.conf): Quality presets (`HighQuality`, `Balanced`, `Fast`), debanding strengths, downscaling parameters, and audio downmix matrices.

## External Plugins & Scripts
- **uosc**: Minimalist overlay controller framework ([scripts/uosc/](file:///c:/Users/OM%20Prakash/Documents/mpv-config/scripts/uosc/)).
- **thumbfast**: Timeline hover preview engine ([scripts/thumbfast.lua](file:///c:/Users/OM%20Prakash/Documents/mpv-config/scripts/thumbfast.lua)).
- **quality-menu**: On-the-fly stream formats switcher ([scripts/quality-menu.lua](file:///c:/Users/OM%20Prakash/Documents/mpv-config/scripts/quality-menu.lua)).
- **autoload**: Automatically load adjacent files ([scripts/autoload.lua](file:///c:/Users/OM%20Prakash/Documents/mpv-config/scripts/autoload.lua)).

## Shaders
- **FSRCNNX**: Neural network-based luma upscaling.
- **Ravu**: Performance-balanced luma upscaling.
- **KrigBilateral**: Bilateral chroma upscaling.
- **CfL Prediction**: Lightweight chroma reconstruction.
- **SSIM Downscaler**: Structural similarity-based 4K downscaling.

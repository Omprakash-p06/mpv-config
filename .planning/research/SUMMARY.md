# Project Research Summary

**Project:** Netflix-grade MPV Configuration
**Domain:** MPV Media Player Config
**Researched:** 2026-07-12
**Confidence:** HIGH

## Executive Summary

This research outlines the optimal implementation strategy to build a performance-balanced, high-fidelity configuration for the `mpv` player on Windows. Drawing inspiration from top-tier configurations like Zabooby's and tuilakhanh's, this configuration integrates the modern, Netflix-like ModernX OSC UI, while providing structured rendering pipelines to deliver 10-bit color precision, debanding, and cinematic upscaling without causing GPU bottlenecks.

The recommended approach centers on using `vo=gpu-next` for state-of-the-art rendering, coupled with three core quality profiles (HighQuality, Balanced, Fast) allowing the user to select the best trade-off of quality versus GPU load. Key risks include shader compilation overhead and frame drops on low-end GPUs, which are addressed by copy-back hardware decoding, smart scaling limits, and profile switcher hotkeys.

## Key Findings

### Recommended Stack

[Detailed Stack Research](file:///.planning/research/STACK.md)

**Core technologies:**
- **mpv player (v0.38+)**: The underlying playback engine using the latest features.
- **ModernX OSC (zydezu)**: Minimalist, Netflix-style UI for playback controls.
- **thumbfast**: Lua script generating timeline preview thumbnails on seekbar hover.
- **Ravu / FSRCNNX / KrigBilateral**: High-quality shaders to handle real-time upscaling and chroma restoration.

### Expected Features

[Detailed Feature Research](file:///.planning/research/FEATURES.md)

**Must have (table stakes):**
- **ModernX minimalist interface**: Custom controls replacing standard mpv OSC.
- **Dynamic Quality Profiles**: Keybindings to cycle between HighQuality, Balanced, and Fast setups.
- **Color debanding & 10-bit output**: Preventing banding and preserving source quality.

**Should have (competitive):**
- **Visual timeline thumbnails**: Hover seek previews via `thumbfast`.
- **Audio multi-channel downmixing**: Preventing quiet dialogue on stereo outputs.

**Defer (v2+):**
- **Auto profile switcher**: Automatic profiling based on video filename, extension, or target frame rate.

### Architecture Approach

[Detailed Architecture Research](file:///.planning/research/ARCHITECTURE.md)

**Major components:**
1. **Root configurations**: `mpv.conf`, `profiles.conf`, and `input.conf`.
2. **Scripts directory**: Modular lua files (`modernx.lua`, `thumbfast.lua`, `autoload.lua`).
3. **Shaders directory**: High quality GLSL shader hooks.
4. **Fonts directory**: Custom icon fonts mapping glyphs inside the OSC.

### Critical Pitfalls

[Detailed Pitfalls Research](file:///.planning/research/PITFALLS.md)

1. **Native Hardware Decoding failures**: Solved by using copy-back mode (`hwdec=d3d11va-copy` or `auto-safe` with `vo=gpu-next`).
2. **GPU Stuttering on heavy shaders**: Solved by defining discrete quality profiles and performance-balanced defaults.
3. **Double OSC Rendering**: Solved by explicitly setting `osc=no` and `border=no` in `mpv.conf`.

## Implications for Roadmap

### Phase 1: Core Configuration and ModernX UI
**Rationale:** Establishing the foundation of the player setup is necessary before applying advanced shaders. We need a clean player with the user's requested Netflix-style interface first.
**Delivers:** Clean `mpv.conf`, `input.conf` with basic commands, `modernx.lua` UI setup, custom fonts, and initial directory structure.
**Addresses:** ModernX OSC UI, basic playback controls, and default folder setup.
**Avoids:** Duplicate OSC rendering conflict.

### Phase 2: Shaders, Quality Profiles, and Fine-Tuning
**Rationale:** Adding upscaling and color correction requires a robust profiling system so the player does not lag.
**Delivers:** `profiles.conf` with HighQuality/Balanced/Fast profiles, upscaling shaders (FSRCNNX, Ravu, KrigBilateral, CfL, ssimds), debanding, 10-bit color, temporal dithering, downmixing scripts, and hotkeys.
**Uses:** FSRCNNX, Ravu, KrigBilateral shaders.
**Implements:** Quality profiling architecture.

### Phase 3: Extras and Validation (thumbfast)
**Rationale:** Seek timeline preview is a visual cherry-on-top that relies on the OSC script already working.
**Delivers:** `thumbfast.lua` integration, performance benchmarking verification, and final README setup.

### Phase Ordering Rationale

- We build root configurations and UI elements first (Phase 1) to ensure the player loads and behaves correctly.
- Shaders are decoupled into Phase 2 because they require performance profiling to prevent frame drops on weaker GPUs.
- Timeline previews are implemented last (Phase 3) as they enhance the OSC UI built in Phase 1 and rely on existing layout rendering.

### Research Flags

Phases with standard patterns (skip research-phase):
- **Phase 1 (Core & UI)**: Standard `mpv.conf` setup and ModernX copy-in.
- **Phase 2 (Shaders & Profiles)**: Standard profiling configuration, well documented.
- **Phase 3 (Thumbnails & Verify)**: Standard `thumbfast` config.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Well-supported tools with clear documentation. |
| Features | HIGH | Feasible features aligned with user demands. |
| Architecture | HIGH | Standard structure used by all mature configurations. |
| Pitfalls | HIGH | Common issues identified with known mitigations. |

**Overall confidence:** HIGH

### Gaps to Address

- **GPU Capabilities**: We don't know the exact GPU specifications of the user. We mitigate this by establishing a very safe default profile (`Balanced`) and making it easy to toggle down (`Fast`) or up (`HighQuality`).

## Sources

### Primary (HIGH confidence)
- [zydezu/ModernX](https://github.com/zydezu/ModernX) — Official repository and setup instructions.
- [po5/thumbfast](https://github.com/po5/thumbfast) — Official repository.
- [Zabooby/mpv-config](https://github.com/Zabooby/mpv-config/) — Reference profiles.
- [tuilakhanh/mpv-config](https://github.com/tuilakhanh/mpv-config/) — Reference profiles.

---
*Research completed: 2026-07-12*
*Ready for roadmap: yes*

# Netflix-grade MPV Configuration

## What This Is

A highly optimized, performance-balanced configuration for the mpv video player on Windows. It combines high-fidelity video rendering settings (upscaling, debanding, 10-bit color) with a modern Netflix-style user interface (ModernX OSC) to deliver a premium viewing experience without overloading the GPU.

## Core Value

Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

## Current Milestone: v1.1 Adaptive Performance Monitoring

**Goal:** Add real-time performance monitoring and adaptive settings that auto-adjust playback quality based on device performance, while allowing manual quality control — all with minimal CPU overhead.

**Target features:**
- Real-time monitoring of frame drops, render time, and CPU/GPU load
- Auto-adjust quality profiles and shaders based on detected performance
- Toggle monitoring feature on/off
- Manual quality adjustment via keybind and OSC control

## Requirements

### Validated

- ✓ Integrate ModernX OSC UI (Netflix-like minimalist design) — Validated in Phase 1
- ✓ Configure rendering backend (vo=gpu-next, d3d11) and hardware decoding (auto-safe) — Validated in Phase 1
- ✓ Integrate high-quality upscaling shaders (FSRCNNX, KrigBilateral, Ravu, CfL) — Validated in Phase 2
- ✓ Implement debanding presets and cycle keybind — Validated in Phase 2
- ✓ Configure 10-bit color depth and temporal dithering — Validated in Phase 2
- ✓ Implement multi-channel audio downmixing (5.1 & 7.1 to stereo) — Validated in Phase 2

### Active

- [ ] Real-time performance monitor (frame drops, render time, CPU/GPU load)
- [ ] Auto-adjust quality profiles and shaders based on performance metrics
- [ ] Toggle monitoring/auto-adjust on/off
- [ ] Manual quality adjustment via keybind
- [ ] Manual quality adjustment via ModernX OSC

### Out of Scope

- [ ] Writing a custom OSC UI engine from scratch — we will leverage and customize ModernX
- [ ] Heavy-weight offline video processing/re-encoding pipeline — we focus on real-time playback optimization in mpv
- [ ] AV1 Film Grain Synthesis — deferred from v1.0, not in current milestone scope

## Context

- **Technical Environment**: Windows OS, latest mpv media player (64-bit).
- **Referenced Work**:
  - [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config/)
  - [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config/)
- **User Preference**: Netflix-like minimalist OSC UI, premium scaling/debanding/color without causing high GPU load or stuttering. Next priority is adaptive quality similar to Netflix/YouTube auto-quality.

## Constraints

- **Performance**: Shaders and rendering profiles must not overload typical user GPUs or cause dropped frames.
- **Platform**: Targeted for mpv on Windows.
- **Maintainability**: Configuration files must be clean, modular, and well-documented.
- **CPU Overhead**: Monitoring must use minimal CPU resources so it's unnoticeable during playback.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| ModernX for OSC UI | User selected ModernX for its Netflix-like minimalist UI design | ✓ Good |
| Balanced Shader Profiles | User wants high quality without overloading the GPU, necessitating structured quality profiles | ✓ Good |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd:transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd:complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-07-12 after starting milestone v1.1*

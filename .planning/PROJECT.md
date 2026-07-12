# Netflix-grade MPV Configuration

## What This Is

A highly optimized, performance-balanced configuration for the mpv video player on Windows. It combines high-fidelity video rendering settings (upscaling, debanding, 10-bit color) with a modern Netflix-style user interface (ModernX OSC) to deliver a premium viewing experience without overloading the GPU.

## Core Value

Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

## Requirements

### Validated

- ✓ Integrate ModernX OSC UI (Netflix-like minimalist design) — Validated in Phase 1
- ✓ Configure rendering backend (vo=gpu-next, d3d11) and hardware decoding (auto-safe) — Validated in Phase 1

### Active

- [ ] Integrate high-quality upscaling shaders (e.g. FSRCNNX, KrigBilateral) with performance profiling
- [ ] Implement debanding shaders and settings to reduce color banding in low-bitrate streams
- [ ] Configure color representation settings (10-bit output, Rec.709/BT.2020 calibration, HDR-to-SDR tone-mapping)
- [ ] Implement/configure AV1 Film Grain Synthesis or general grain synthesis for a cinematic feel
- [ ] Clean, organized, and modular configuration file structure based on analysis of the Zabooby and tuilakhanh configs

### Out of Scope

- [ ] Writing a custom OSC UI engine from scratch — we will leverage and customize ModernX
- [ ] Heavy-weight offline video processing/re-encoding pipeline — we focus on real-time playback optimization in mpv

## Context

- **Technical Environment**: Windows OS, latest mpv media player (64-bit).
- **Referenced Work**:
  - [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config/)
  - [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config/)
- **User Preference**: Netflix-like minimalist OSC UI, premium scaling/debanding/color without causing high GPU load or stuttering.

## Constraints

- **Performance**: Shaders and rendering profiles must not overload typical user GPUs or cause dropped frames.
- **Platform**: Targeted for mpv on Windows.
- **Maintainability**: Configuration files must be clean, modular, and well-documented.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| ModernX for OSC UI | User selected ModernX for its Netflix-like minimalist UI design | ✓ Good |
| Balanced Shader Profiles | User wants high quality without overloading the GPU, necessitating structured quality profiles | — Pending |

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
*Last updated: 2026-07-12 after Phase 1 completion*

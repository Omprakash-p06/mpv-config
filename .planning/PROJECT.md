# Minimalist High-Fidelity MPV Configuration

## What This Is

A highly optimized, performance-balanced configuration for the mpv video player on Windows. It combines high-fidelity video rendering settings (upscaling, debanding, 10-bit color) with an ultra-minimalist, fast user interface (uosc and thumbfast) to deliver a premium viewing experience without overloading the GPU.

## Core Value

Provide a premium, cinematic viewing experience through optimized video rendering and a modern, minimal UI, while ensuring the configuration runs smoothly on standard GPU hardware.

## Current Milestone: v1.0 Release

**Goal:** Establish base player configuration, shaders, quality profiles, audio downmixing, and uosc/thumbfast controls.

## Requirements

### Validated

- ✓ Integrate uosc OSC UI (Minimalist design) — Validated in Phase 3
- ✓ Configure rendering backend (vo=gpu-next, d3d11) and hardware decoding (auto-safe) — Validated in Phase 1
- ✓ Integrate high-quality upscaling shaders (FSRCNNX, KrigBilateral, Ravu, CfL) — Validated in Phase 2
- ✓ Implement debanding presets and cycle keybind — Validated in Phase 2
- ✓ Configure 10-bit color depth and temporal dithering — Validated in Phase 2
- ✓ Implement multi-channel audio downmixing (5.1 & 7.1 to stereo) — Validated in Phase 2
- ✓ Integrate thumbfast timeline seekbar previews — Validated in Phase 3
- ✓ Integrate quality-menu stream formats changer — Validated in Phase 3

### Active

(None - Milestone complete)

### Out of Scope

- [ ] Writing a custom OSC UI engine from scratch — we will leverage and customize uosc
- [ ] Heavy-weight offline video processing/re-encoding pipeline — we focus on real-time playback optimization in mpv

## Context

- **Technical Environment**: Windows OS, latest mpv media player (64-bit).
- **Referenced Work**:
  - [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config/)
  - [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config/)
- **User Preference**: Minimalist uosc OSC UI, settings gear popup for formats, premium scaling/debanding/color without causing high GPU load or stuttering.

## Constraints

- **Performance**: Shaders and rendering profiles must not overload typical user GPUs or cause dropped frames.
- **Platform**: Targeted for mpv on Windows.
- **Maintainability**: Configuration files must be clean, modular, and well-documented.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| uosc for OSC UI | User selected uosc for its ultra-minimalist design and modular configuration | ✓ Good |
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

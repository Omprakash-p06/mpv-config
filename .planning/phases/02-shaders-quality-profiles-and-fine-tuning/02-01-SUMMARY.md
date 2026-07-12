---
phase: 02-shaders-quality-profiles-and-fine-tuning
plan: "01"
subsystem: configuration
tags: [mpv, profiles.conf, input.conf, audio-downmix, quality-profiles]
provides:
  - Quality profiles: HighQuality, Balanced, Fast
  - Dynamic 5.1/7.1 audio downmixing conditional rules
  - Profile cycle keybinding 'y'
  - Deband toggle keybinding 'h'
affects: [02-shaders-quality-profiles-and-fine-tuning]
tech-stack:
  added: [profiles.conf, input.conf]
  patterns: [named profile scaling presets, pan matrix audio filter downmixing]
key-files:
  created: []
  modified: [profiles.conf, input.conf]
key-decisions:
  - "Constructed standard volume-preserving downmix matrices with LFE subwoofer lowpass filters."
  - "Configured lanczos/catmull_rom/hermite as the standard Balanced scale algorithms."
duration: 3min
completed: 2026-07-12
---

# Phase 02: Shaders, Quality Profiles, and Fine-Tuning Summary - Plan 01

**Successfully implemented the baseline quality profiles, custom audio downmix configurations, and associated hotkeys for profile and debanding cycling.**

## Performance
- **Duration:** 3min
- **Tasks:** 2 completed
- **Files modified:** 2

## Accomplishments
- Populated `profiles.conf` with HighQuality (referenced shaders), Balanced (optimized scalers + deband presets), and Fast (legacy bilinear) profiles.
- Wrote conditional profiles `[Downmix-Audio-5.1]` and `[Downmix-Audio-7.1]` triggering standard lowpass + pan matrix filters.
- Exposed hotkeys in `input.conf` to swap quality presets ('y') and toggle debanding ('h').

## Task Commits
1. **Configure profiles.conf with quality profiles and downmixing** - `10ccf58`
2. **Add keybindings in input.conf for profile switching and debanding** - `5f4ae8a`

## Files Created/Modified
- `profiles.conf` - Defined quality presets and downmixing logic.
- `input.conf` - Added cycling and toggling hotkeys.

## Decisions & Deviations
- None - followed plan as specified.

## Next Phase Readiness
- Profiles are configured. Shader files can now be placed in `shaders/` and hooked into `profiles.conf` in Plan 02.

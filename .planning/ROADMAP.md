# Roadmap: Netflix-grade MPV Configuration

## Overview

This roadmap documents the evolution of the mpv config from an empty state to a premium, Netflix-style video playback environment.

**v1.0 (Complete):** Core configuration, shaders, quality profiles, uosc UI, thumbfast.

**v1.1 (Current):** Adaptive Performance Monitoring — real-time playback monitoring with auto-adjusting quality, manual override controls, and uosc integration.

## Phases

### v1.0 — Completed

- [x] **Phase 1: Core Configuration and uosc UI** - Basic settings setup and uosc OSC installation. (completed 2026-07-12)
- [x] **Phase 2: Shaders, Quality Profiles, and Fine-Tuning** - Quality profiles (HighQuality, Balanced, Fast), scaling shaders, debanding toggles, and audio downmixing. (completed 2026-07-12)
- [x] **Phase 3: Extensions and Verification** - Timeline thumbnail previews (thumbfast) and rendering benchmark verification. (completed 2026-07-12)

### v1.1 — Adaptive Performance Monitoring

- [ ] **Phase 4: Monitoring Core & Configuration** - Config file, core sampling loop, HUD overlay with toggleable display
- [ ] **Phase 5: Auto-Adjust Engine & Toggle Controls** - Decision logic with hysteresis, asymmetric thresholds, cooldown, and toggle keybinds
- [ ] **Phase 6: Manual Quality Controls** - Profile cycling, direct profile selection, pinning manual choice
- [ ] **Phase 7: uosc Integration** - Quality indicator button, frame drop badge, toggle and menu in uosc control bar

## Phase Details

### v1.0 (Historical - Completed)

#### Phase 1: Core Configuration and uosc UI
**Goal**: Establish configuration files, disable default player UI, and install uosc OSC with custom fonts.
**Depends on**: Nothing
**Requirements**: UIC-01, UIC-02, UIC-03, REND-01, REND-02
**Success Criteria**:
  1. Default player OSC is disabled and window border is removed.
  2. uosc UI renders properly when playing a video.
  3. Video playback starts successfully with copy-back hardware acceleration.
**Plans**: 2 plans

Plans:
- [x] 01-01: Core mpv playback and window configuration
- [x] 01-02: uosc UI installation and testing

#### Phase 2: Shaders, Quality Profiles, and Fine-Tuning
**Goal**: Integrate upscaling/chroma shaders, set up quality profiles, debanding parameters, and audio downmixing.
**Depends on**: Phase 1
**Requirements**: REND-03, REND-04, REND-05, SHAD-01, SHAD-02, AUD-01
**Success Criteria**:
  1. Quality profiles (HighQuality, Balanced, Fast) can be cycled.
  2. Custom shaders (Ravu, FSRCNNX, KrigBilateral, CfL, ssimds) apply correctly during playback.
  3. Debanding settings toggle successfully via custom keybind.
  4. Multi-channel audio (5.1/7.1) downmixes to stereo.
**Plans**: 2 plans

Plans:
- [x] 02-01: Quality profiles, color depth, debanding, and audio downmixing
- [x] 02-02: Shaders integration (Ravu, FSRCNNX, CfL, KrigBilateral, ssimds) and profiling

#### Phase 3: Extensions and Verification
**Goal**: Integrate `thumbfast` timeline previews and perform final validation of the setup.
**Depends on**: Phase 2
**Requirements**: EXT-01
**Success Criteria**:
  1. Seekbar displays preview thumbnails on mouse hover.
  2. Performance test shows stable frame rates under all profiles.
**Plans**: 1 plan

Plans:
- [x] 03-01: thumbfast integration and final validation

### v1.1 (Current Milestone)

#### Phase 4: Monitoring Core & Configuration
**Goal**: Performance data is sampled from mpv properties and displayed in a toggleable HUD overlay, controlled via a configuration file.
**Depends on**: Nothing (v1.1 dependency root — builds upon v1.0 profiles infrastructure)
**Requirements**: CONF-01, CONF-02, CONF-03, MONITOR-01, MONITOR-02, MONITOR-03, MONITOR-04
**Success Criteria** (what must be TRUE):
  1. Configuration file (`script-opts/auto-quality.conf`) is read at script startup via `mp.options.read_options`, controlling all thresholds, intervals, and defaults
  2. User can see a lightweight HUD overlay showing FPS, frame drops, render time, and current profile while video plays
  3. User can toggle the HUD overlay ON/OFF with a dedicated keybind, with OSD confirmation shown each time
  4. HUD automatically pauses updates during seek operations (2s debounce window) and when player is paused
**Plans**: TBD

#### Phase 5: Auto-Adjust Engine & Toggle Controls
**Goal**: Quality profiles automatically switch based on sustained performance changes, with user-accessible toggles for monitoring and auto-adjustment.
**Depends on**: Phase 4 (needs core monitoring infrastructure and config)
**Requirements**: AUTOADJ-01, AUTOADJ-02, AUTOADJ-03, AUTOADJ-04, CONTROLS-01, CONTROLS-02, CONTROLS-03
**Success Criteria** (what must be TRUE):
  1. Auto-adjust automatically downgrades quality (HighQuality → Balanced → Fast) when sustained performance degradation is detected (N consecutive samples above threshold)
  2. Auto-adjust automatically upgrades quality when sustained improvement is detected, but more conservatively — upgrades require more samples (~12s) than downgrades (~6s)
  3. A minimum 10-second cooldown prevents any profile switching after each change, preventing oscillation
  4. User can toggle auto-adjustment ON/OFF with a dedicated keybind (separate from HUD toggle), with OSD confirmation ("Auto-Adjust: ON" / "Auto-Adjust: OFF")
  5. OSD message is shown on every auto-triggered quality change, naming the new profile
**Plans**: TBD

#### Phase 6: Manual Quality Controls
**Goal**: User can select and pin quality profiles directly, overriding auto-adjustment.
**Depends on**: Phase 5 (needs core script and profile switching infrastructure)
**Requirements**: MANUAL-01, MANUAL-02, MANUAL-03, MANUAL-04
**Success Criteria** (what must be TRUE):
  1. User can cycle through quality profiles (HighQuality → Balanced → Fast → HighQuality) via keybind, with OSD showing the new profile name
  2. User can directly select a specific quality profile via keybind (e.g., Ctrl+Shift+1 for HighQuality, Ctrl+Shift+2 for Balanced, Ctrl+Shift+3 for Fast)
  3. When user manually selects a profile, auto-adjust is suppressed ("pinned") until user re-enables it — user intent is respected
  4. Every manual profile change shows an OSD notification with the selected profile name
**Plans**: TBD

#### Phase 7: uosc Integration
**Goal**: Quality monitoring and controls are accessible from the uosc control bar.
**Depends on**: Phase 6 (needs all script functionality operational)
**Requirements**: UINT-01, UINT-02, UINT-03, UINT-04
**Success Criteria** (what must be TRUE):
  1. A quality indicator button appears in the uosc control bar showing the current quality level
  2. The button displays a numeric badge with frame drop count when frame drops are detected (> 0)
  3. Clicking the button toggles auto-quality ON/OFF
  4. Long-pressing or right-clicking the button opens a quality profile selection menu
**Plans**: TBD

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 → 7

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Core & uosc UI | 2/2 | Complete | 2026-07-12 |
| 2. Shaders & Profiles | 2/2 | Complete | 2026-07-12 |
| 3. Extensions & Verify | 1/1 | Complete | 2026-07-12 |
| 4. Monitoring Core & Config | 0/0 | Not started | - |
| 5. Auto-Adjust & Toggles | 0/0 | Not started | - |
| 6. Manual Quality Controls | 0/0 | Not started | - |
| 7. uosc Integration | 0/0 | Not started | - |

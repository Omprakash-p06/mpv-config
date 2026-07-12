# Roadmap: Netflix-grade MPV Configuration

## Overview

This roadmap defines the transition of the mpv config directory from an empty state to a premium, Netflix-style video playback environment. We start by configuring the core playback preferences and installing the minimalist ModernX OSC UI (Phase 1). We then integrate high-fidelity upscaling/chroma shaders, debanding parameters, 10-bit color calibration, and audio downmixing organized into dynamic quality profiles (Phase 2). Finally, we add hover timeline thumbnail support (thumbfast) and run performance validation checks (Phase 3).

## Phases

- [x] **Phase 1: Core Configuration and ModernX UI** - Basic settings setup and Netflix-style ModernX OSC installation. (completed 2026-07-12)
- [x] **Phase 2: Shaders, Quality Profiles, and Fine-Tuning** - Quality profiles (HighQuality, Balanced, Fast), scaling shaders, debanding toggles, and audio downmixing. (completed 2026-07-12)
- [x] **Phase 3: Extensions and Verification** - Timeline thumbnail previews (thumbfast) and rendering benchmark verification. (completed 2026-07-12)

## Phase Details

### Phase 1: Core Configuration and ModernX UI
**Goal**: Establish configuration files, disable default player UI, and install ModernX OSC with custom fonts.
**Depends on**: Nothing
**Requirements**: UIC-01, UIC-02, UIC-03, REND-01, REND-02
**Success Criteria**:
  1. Default player OSC is disabled and window border is removed.
  2. ModernX UI renders properly when playing a video.
  3. Video playback starts successfully with copy-back hardware acceleration.
**Plans**: 2 plans

Plans:
- [x] 01-01: Core mpv playback and window configuration
- [x] 01-02: ModernX UI installation and testing

### Phase 2: Shaders, Quality Profiles, and Fine-Tuning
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

### Phase 3: Extensions and Verification
**Goal**: Integrate `thumbfast` timeline previews and perform final validation of the setup.
**Depends on**: Phase 2
**Requirements**: EXT-01
**Success Criteria**:
  1. Seekbar displays preview thumbnails on mouse hover.
  2. Performance test shows stable frame rates under all profiles.
**Plans**: 1 plan

Plans:
- [x] 03-01: thumbfast integration and final validation

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Core & UI | 2/2 | Complete    | 2026-07-12 |
| 2. Shaders & Profiles | 2/2 | Complete    | 2026-07-12 |
| 3. Extensions & Verify | 1/1 | Complete    | 2026-07-12 |

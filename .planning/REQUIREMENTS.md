# Requirements: Netflix-grade MPV Configuration

**Defined:** 2026-07-12
**Core Value:** Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### UI-Configuration (UIC)

- [ ] **UIC-01**: Configure mpv to hide default OSC (`osc=no`) and standard window borders (`border=no`).
- [ ] **UIC-02**: Install and configure ModernX OSC (`modernx.lua` in `scripts/`, icon fonts in `fonts/`) with a dark, minimalist Netflix-like theme.
- [ ] **UIC-03**: Configure standard file loading structures and default startup parameters (autofit window, keep open, save position on quit).

### Video-Rendering (REND)

- [ ] **REND-01**: Configure rendering driver to use `vo=gpu-next` and the standard D3D11 graphics API for Windows.
- [ ] **REND-02**: Configure copy-back hardware decoding (`hwdec=d3d11va-copy` or `auto-safe`) to ensure custom shaders compile and apply correctly.
- [ ] **REND-03**: Set up 10-bit color representation output support and enable temporal dithering to prevent gradients from banding.
- [ ] **REND-04**: Implement dynamic quality profiles (HighQuality, Balanced, Fast) based on Zabooby and tuilakhanh configurations.
- [ ] **REND-05**: Implement built-in high-quality debanding parameters toggleable via custom keybind.

### Shaders (SHAD)

- [ ] **SHAD-01**: Add upscaling shaders (`ravu_z_ar_r3.glsl` and `FSRCNNX_x2_16-0-4-1.glsl`) and integrate them into profiles.
- [ ] **SHAD-02**: Add chroma upscaling shaders (`krigbl.glsl` and `CfL_Prediction.glsl`) and downscaling shader `ssimds.glsl` into configurations.

### Features-Audio (AUD)

- [ ] **AUD-01**: Implement stereo audio downmixing filters for 5.1 and 7.1 content to ensure clear dialogue.

### Extensions (EXT)

- [ ] **EXT-01**: Integrate `thumbfast.lua` script to support seek bar thumbnail hover preview inside ModernX.

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Automation (AUTO)

- **AUTO-01**: Automate quality profile selection based on media metadata (resolution/framerate).

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Custom UI from scratch | High complexity. We will use and configure ModernX, not write an entire OSC interface in Lua. |
| 60 FPS motion interpolation | High GPU overhead and introduces interpolation artifacts. We will use display-resample/tscale oversample instead. |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| UIC-01 | Phase 1 | Pending |
| UIC-02 | Phase 1 | Pending |
| UIC-03 | Phase 1 | Pending |
| REND-01 | Phase 1 | Pending |
| REND-02 | Phase 1 | Pending |
| REND-03 | Phase 2 | Pending |
| REND-04 | Phase 2 | Pending |
| REND-05 | Phase 2 | Pending |
| SHAD-01 | Phase 2 | Pending |
| SHAD-02 | Phase 2 | Pending |
| AUD-01 | Phase 2 | Pending |
| EXT-01 | Phase 3 | Pending |

**Coverage:**
- v1 requirements: 12 total
- Mapped to phases: 12
- Unmapped: 0 ✓

---
*Requirements defined: 2026-07-12*
*Last updated: 2026-07-12 after initial definition*

# Requirements: Netflix-grade MPV Configuration

**Defined:** 2026-07-12
**Core Value:** Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

## v1.1 Requirements

Requirements for v1.1 Adaptive Performance Monitoring milestone. Each maps to roadmap phases.

### Performance Monitoring

- [ ] **MONITOR-01**: Performance monitor polls `frame-drop-count`, `vo-passes`, `estimated-display-fps` at 2Hz interval via periodic timer
- [ ] **MONITOR-02**: Monitor displays lightweight HUD overlay with key stats (fps, frame drops, render time, current profile)
- [ ] **MONITOR-03**: HUD overlay is toggleable via keybind (independent from auto-adjust toggle)
- [ ] **MONITOR-04**: Monitoring pauses during seek (2s debounce window) and when player is paused

### Auto-Adjust

- [ ] **AUTOADJ-01**: Auto-adjust engine evaluates performance metrics and switches quality profiles when sustained degradation/improvement detected
- [ ] **AUTOADJ-02**: Hysteresis requires N consecutive samples above/below threshold before switching (prevents oscillation)
- [ ] **AUTOADJ-03**: Asymmetric thresholds — downgrades react faster (3 samples, ~6s) than upgrades (6 samples, ~12s)
- [ ] **AUTOADJ-04**: Cooldown period of minimum 10s prevents profile thrashing after each switch

### Toggle Controls

- [ ] **CONTROLS-01**: User can toggle performance monitoring ON/OFF via dedicated keybind
- [ ] **CONTROLS-02**: User can toggle auto-adjustment ON/OFF via dedicated keybind (separate from monitoring toggle)
- [ ] **CONTROLS-03**: OSD confirmation shown on each toggle ("Monitoring: ON", "Auto-Adjust: OFF")

### Manual Quality Control

- [ ] **MANUAL-01**: User can cycle quality profiles (HighQuality → Balanced → Fast → HighQuality) via keybind
- [ ] **MANUAL-02**: User can set specific profile directly via keybind (Ctrl+Shift+1/2/3)
- [ ] **MANUAL-03**: Manual selection pins the profile — auto-adjust is suppressed until user re-enables it
- [ ] **MANUAL-04**: OSD notification on every manual profile change showing profile name

### uosc Integration

- [ ] **UINT-01**: Quality indicator button appears in uosc control bar showing current quality level
- [ ] **UINT-02**: Button badge displays frame drop count when > 0
- [ ] **UINT-03**: Button click toggles auto-quality ON/OFF
- [ ] **UINT-04**: Button long-press or right-click opens quality profile selection menu

### Script Configuration

- [ ] **CONF-01**: Configuration file (`script-opts/auto-quality.conf`) exposes all thresholds, intervals, and defaults
- [ ] **CONF-02**: Config includes `enabled`, `auto_adjust`, `sample_interval`, `threshold_high/low`, `cooldown`, `hud_position`
- [ ] **CONF-03**: Config is read at script start via `mp.options.read_options`

## v2 Requirements

Deferred to future milestone. Tracked but not in current scope.

- **MONITOR-05**: Performance logging to file (CSV) for diagnostic tuning
- **AUTOADJ-05**: Per-scene adaptation (distinguish action scenes from dialog via render time variance)
- **UINT-05**: Adaptive polling rate (lower frequency when stable, higher when borderline)
- **UINT-06**: Color-coded HUD (green/yellow/red thresholds)

## Out of Scope

| Feature | Reason |
|---------|--------|
| CPU/GPU utilization display | mpv has no native access; external polling causes blocking and stutter on Windows |
| Network bandwidth monitoring | Not relevant for local file playback; different system from render performance |
| Per-video profile persistence | Adds state management complexity; auto-quality should "just work" |
| Shader-level granularity (hot-unload individual shaders) | Causes pipeline stalls; profile switching is cleaner and safer |
| Stats.lua replacement | Built-in stats.lua still works independently; this is additive, not replacement |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| MONITOR-01 | Phase 4 | Pending |
| MONITOR-02 | Phase 4 | Pending |
| MONITOR-03 | Phase 4 | Pending |
| MONITOR-04 | Phase 4 | Pending |
| AUTOADJ-01 | Phase 5 | Pending |
| AUTOADJ-02 | Phase 5 | Pending |
| AUTOADJ-03 | Phase 5 | Pending |
| AUTOADJ-04 | Phase 5 | Pending |
| CONTROLS-01 | Phase 5 | Pending |
| CONTROLS-02 | Phase 5 | Pending |
| CONTROLS-03 | Phase 5 | Pending |
| MANUAL-01 | Phase 6 | Pending |
| MANUAL-02 | Phase 6 | Pending |
| MANUAL-03 | Phase 6 | Pending |
| MANUAL-04 | Phase 6 | Pending |
| UINT-01 | Phase 7 | Pending |
| UINT-02 | Phase 7 | Pending |
| UINT-03 | Phase 7 | Pending |
| UINT-04 | Phase 7 | Pending |
| CONF-01 | Phase 4 | Pending |
| CONF-02 | Phase 4 | Pending |
| CONF-03 | Phase 4 | Pending |

**Coverage:**
- v1.1 requirements: 22 total
- Mapped to phases: 22 ✓
- Phase 4: CONF-01, CONF-02, CONF-03, MONITOR-01, MONITOR-02, MONITOR-03, MONITOR-04 (7)
- Phase 5: AUTOADJ-01, AUTOADJ-02, AUTOADJ-03, AUTOADJ-04, CONTROLS-01, CONTROLS-02, CONTROLS-03 (7)
- Phase 6: MANUAL-01, MANUAL-02, MANUAL-03, MANUAL-04 (4)
- Phase 7: UINT-01, UINT-02, UINT-03, UINT-04 (4)
- Unmapped: 0 ✓

---
*Requirements defined: 2026-07-12*
*Last updated: 2026-07-12 after v1.1 milestone definition*

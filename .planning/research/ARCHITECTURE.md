# Architecture: Adaptive Performance Monitoring

**Project:** Netflix-grade MPV Configuration — v1.1 Adaptive Performance Monitoring
**Researched:** 2026-07-13
**Confidence:** HIGH

## Overview

This document describes the architecture for adding real-time performance monitoring and adaptive quality adjustment to the existing mpv configuration. The system lives as a new Lua script (`performance_monitor.lua`) that samples mpv performance properties, decides quality changes, and communicates with the existing profile system and uosc UI — all with minimal CPU overhead.

## System Diagram

```
┌──────────────────────────────────────────────────────────────────────┐
│                         mpv Player Core                             │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │  Video Output (vo=gpu-next)       Decoder (hwdec=auto-safe)    │  │
│  │  - frame-drop-count               - decoder-frame-drop-count   │  │
│  │  - vo-performance (render/upload) - estimated-vf-fps           │  │
│  │  - vo-delayed-frame-count         - container-fps              │  │
│  └────────────────────────────────────────────────────────────────┘  │
│                              │                                        │
│                              ▼ Properties (native)                    │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │              performance_monitor.lua (NEW)                     │  │
│  │                                                                │  │
│  │  ┌─────────┐    ┌──────────────┐    ┌───────────────────┐     │  │
│  │  │Sampling │───▶│  Scoring &   │───▶│  Quality Decision │     │  │
│  │  │ Timer   │    │  Smoothing   │    │  Engine           │     │  │
│  │  │(2s)    │    │              │    │                   │     │  │
│  │  └─────────┘    └──────────────┘    └─────────┬─────────┘     │  │
│  │       │                                        │               │  │
│  │       │ observe_property                     apply-profile     │  │
│  │       ▼                                        ▼               │  │
│  │  ┌────────────────────┐             ┌────────────────────┐     │  │
│  │  │ Message Receiver   │             │ Profile Applicator │     │  │
│  │  │ (script-message)   │             │ (mp.commandv)      │     │  │
│  │  └────────┬───────────┘             └────────────────────┘     │  │
│  └──────────┼─────────────────────────────────────────────────────┘  │
│             │                                                         │
│    script-message-to     script-message-to                            │
│    performance_monitor   uosc                                         │
│             │              │                                           │
└─────────────┼──────────────┼───────────────────────────────────────────┘
              │              │
              ▼              ▼
┌────────────────────┐  ┌──────────────────────┐
│    input.conf      │  │   uosc UI (main.lua) │
│  (keybindings)     │  │                      │
│  Ctrl+Shift+M →    │  │ performance indicator │
│  toggle-monitoring  │  │ quality selector btn │
└────────────────────┘  └──────────────────────┘
```

## Existing Components (Unchanged)

These files are NOT modified by this feature. The monitoring system operates externally:

| File | Role | Integration |
|------|------|-------------|
| `mpv.conf` | Core config | No changes needed |
| `profiles.conf` | Quality profiles | **Referenced** by `apply-profile` — used as quality targets |
| `input.conf` | Keybindings | **Extended** with new bindings |
| `scripts/uosc/` | UI system | **Messaged** via `script-message-to` — no internal modifications needed |
| `script-opts/uosc.conf` | uosc config | No changes needed (uosc can display custom info via existing API) |
| `shaders/*.glsl` | Shader programs | No changes needed |

## New Components

### 1. `scripts/performance_monitor.lua` (MAIN — NEW)

The central component. A standalone Lua script that handles all monitoring, decision-making, and quality adjustment.

**Script Name:** `performance_monitor` (derived from `performance_monitor.lua`)

**Lifecycle:**
- Loaded automatically from `scripts/` directory
- On start: initializes timer, registers message handlers, reads config
- On playback start: initializes baseline metrics
- At 2s intervals: samples performance properties, evaluates, acts
- On shutdown: kills timer gracefully

**Does NOT use:**
- `mp.add_hook()` — no need; we don't intercept file loading
- The mpv condition system (`profile-cond`) — too limited for multi-variable adaptive logic

**Internal State Machine:**
```
Current Quality: HighQuality ←→ Balanced ←→ Fast
                    ↑                        ↓
              (perf improving)        (perf degrading)
                    
State transitions require:
  - N consecutive samples above/below threshold (N=3 default)
  - At least 30 seconds since last change (prevent oscillation)
  - Not if user has pinned a profile manually
```

### 2. `script-opts/performance_monitor.conf` (NEW)

Configuration file read by `performance_monitor.lua` via `options.read_options()`.

Syntax follows standard `script-opts` format:

```ini
# performance_monitor.conf
enabled=yes
auto_adjust=yes
sample_interval=2.0
frame_drop_threshold_high=2.0
frame_drop_threshold_low=0.5
render_time_threshold_high=30.0
render_time_threshold_low=10.0
hysteresis_samples=3
min_change_interval=30
initial_profile=Balanced
fallback_profile=Fast
```

### 3. `scripts/performance_monitor/` (OPTIONAL — directory script)

If the Lua file becomes large, it can be promoted to a directory script:
```
scripts/performance_monitor/
├── main.lua              # Entry point
├── monitor.lua           # Sampling & data
├── decision.lua          # Quality decision engine
├── ui.lua                # OSD interaction
└── config.lua            # Options handling
```

For v1, keep it as a single file. Split only if complexity demands it.

## Modified Components

### 1. `input.conf` — Keybinding Additions

New keybindings for manual control:

```conf
# Performance Monitor
Ctrl+Shift+M  script-message-to performance_monitor toggle-monitoring     # Toggle monitoring on/off
Ctrl+Shift+A  script-message-to performance_monitor toggle-auto-adjust    # Toggle auto-adjust on/off
Ctrl+Shift+Q  script-message-to performance_monitor cycle-quality         # Cycle quality: HighQuality→Balanced→Fast
Ctrl+Shift+1  apply-profile HighQuality; script-message-to performance_monitor pin-profile HighQuality
Ctrl+Shift+2  apply-profile Balanced;    script-message-to performance_monitor pin-profile Balanced
Ctrl+Shift+3  apply-profile Fast;        script-message-to performance_monitor pin-profile Fast
```

These commands integrate into uosc's submenu system:
```conf
# Performance section in uosc menu
script-message-to uosc show-submenu "Tools > Performance Monitor > Toggle Monitoring"
script-message-to uosc show-submenu "Tools > Performance Monitor > Toggle Auto-Adjust"
script-message-to uosc show-submenu "Tools > Performance Monitor > Quality > HighQuality"
script-message-to uosc show-submenu "Tools > Performance Monitor > Quality > Balanced"
script-message-to uosc show-submenu "Tools > Performance Monitor > Quality > Fast"
```

### 2. `profiles.conf` — No Changes Needed for Core Functionality

The existing `HighQuality`, `Balanced`, and `Fast` profiles are used as-is. The adaptive system selects between them.

However, we may add ONE new profile for debugging:

```conf
[Performance-Debug]
profile-desc=Show performance overlay for monitoring
# (No options — used as a signal profile)
```

## Data Flow

### Monitoring Path (Sampling)

```
mp.add_periodic_timer(2.0, function()
    -- Sample 1: Frame drops
    local frame_drops = mp.get_property_number("frame-drop-count", 0)
    local decoder_drops = mp.get_property_number("decoder-frame-drop-count", 0)
    local delayed_frames = mp.get_property_number("vo-delayed-frame-count", 0)
    
    -- Sample 2: Timing
    local perf = mp.get_property_native("vo-performance", {})
    local render_time = perf and perf.render_time or 0  -- microseconds
    local present_time = perf and perf.present_time or 0
    
    -- Sample 3: Frame rates
    local est_display_fps = mp.get_property_number("estimated-display-fps", 0)
    local est_vf_fps = mp.get_property_number("estimated-vf-fps", 0)
    local container_fps = mp.get_property_number("container-fps", 0)
    local vsync_ratio = mp.get_property_number("vsync-ratio", 0)
    local avsync = mp.get_property_number("avsync", 0)
    
    -- Sample 4: Content info (for context)
    local width = mp.get_property_number("video-params/w", 0)
    local height = mp.get_property_number("video-params/h", 0)
    
    -- Store in ring buffer for rate calculation
    store_sample({
        frame_drops = frame_drops,
        render_time_us = render_time,
        ...
    })
end)
```

### Decision Path (Quality Engine)

```
every_sample:
    1. Calculate frame_drop_rate = (frame_drops - last_frame_drops) / sample_interval
    2. Calculate avg_render_time = rolling_average(render_time_samples, 5)
    3. If content_resolution > 3840×2160: apply 4K penalty
    4. Score = weighted_combination(drop_rate, render_time, resolution)
    
    If auto_adjust and not pinned:
        If score > STEP_DOWN_THRESHOLD for hysteresis_samples:
            if current == HighQuality → apply-profile Balanced
            if current == Balanced     → apply-profile Fast
            record_change_time()
        If score < STEP_UP_THRESHOLD for hysteresis_samples:
            if current == Balanced → apply-profile HighQuality
            if current == Fast     → apply-profile Balanced
            record_change_time()
```

### Profile Application Path

```
Decision to apply "Balanced":
    → mp.commandv("apply-profile", "Balanced")
    
mpv handles:
    1. glsl-shaders-clr (clears shaders from HighQuality)
    2. Sets scale=cscale=dscale to lanczos/catmull_rom/hermite
    3. Sets correct-downscaling=yes
    4. Sets linear-downscaling=yes
    5. Sets sigmoid-upscaling=yes
    6. Sets dither-depth=auto
    7. Applies Ravu + CfL shaders

Benefits: Existing profiles.conf handles all the complexity.
Downside: `apply-profile` is "destructive" — we don't toggle back.
          But since we always re-apply a full profile, this is fine.
```

### UI Communication Path

```
performance_monitor → uosc:
    mp.commandv("script-message-to", "uosc", "set", "performance_data",
                json.encode({
                    quality = current_quality,
                    frame_drops = drop_rate,
                    render_time = avg_render_time,
                    auto_adjust = auto_adjust_enabled
                }))

uosc → performance_monitor:
    (via script-message registered handlers)
    mp.register_script_message("toggle-monitoring", function()
        monitoring_enabled = not monitoring_enabled
    end)
    mp.register_script_message("toggle-auto-adjust", ...)
    mp.register_script_message("cycle-quality", ...)
    mp.register_script_message("set-quality", function(profile) ... end)
    mp.register_script_message("pin-profile", function(profile) ... end)
```

Note: uosc's `set` message handler can be used to set uosc display values. For custom indicators, we can also inject OSD via `mp.osd_message()` or set a uosc element's state.

## Component Boundaries

| Component | Responsibility | Communicates With | Data Format |
|-----------|---------------|-------------------|-------------|
| Sampler (monitor.lua) | Read mpv properties via native API at 2s intervals | Decision Engine (passes samples) | Lua table of numeric values |
| Decision Engine | Evaluate samples, decide quality state | Sampler (receives), Applicator (sends commands) | Internal state (string, thresholds) |
| Profile Applicator | Execute `apply-profile` commands | `mp.commandv()` | String profile name |
| Message Receiver | Handle `script-message` commands | `mp.register_script_message()` | String arguments from input.conf/uosc |
| UI Forwarder | Push status to uosc / OSD | uosc via `script-message-to` | JSON string or simple values |
| Config | Load thresholds from `script-opts` | `options.read_options()` | INI-style config file |

## Properties Used

### Primary (for decision-making)

| Property | Type | Purpose | Availability |
|----------|------|---------|-------------|
| `frame-drop-count` | number | Frames dropped by VO (render lag) | Always (video) |
| `decoder-frame-drop-count` | number | Frames dropped by decoder | Always (video) |
| `vo-performance` | native (table) | Upload/render/present times in μs | gpu-next only |
| `vo-delayed-frame-count` | number | Vsyncs that took too long | Display-sync mode |
| `estimated-vf-fps` | number | Actual filter/output FPS | Always (video) |
| `video-params/w` | number | Video width for content-aware thresholds | Always (video) |

### Secondary (for display/context)

| Property | Type | Purpose |
|----------|------|---------|
| `estimated-display-fps` | number | Display refresh rate |
| `container-fps` | number | Source framerate |
| `vsync-ratio` | number | Vsyncs per frame |
| `vsync-jitter` | number | Display sync stability |
| `avsync` | number | A/V desync indicator |
| `display-sync-active` | bool | Whether display sync engaged |

## Quality Decision Thresholds

### Default Thresholds

| Metric | Step-Down (worse) | Step-Up (better) | Rationale |
|--------|-------------------|-------------------|-----------|
| Frame drop rate | > 2.0 drops/sec | < 0.5 drops/sec | >2/s is visible stutter; <0.5/s is clean |
| Render time (vo-performance) | > 30ms | < 10ms | 30ms = ~33fps effective; 10ms = 100fps headroom |
| Delayed frames (vo-delayed) | > 5 in 2s window | < 1 in 2s window | Many delayed frames = render can't keep up |
| vsync-ratio | < 1.5× for source | > 2.5× for source | Low ratio = near display limit |

### Hysteresis

```
HighQuality ──────────────────────────────────
    │  drop_rate > 2.0 for 3 consecutive samples (6s)
    │  AND render_time > 30ms for 3 consecutive samples
    ▼
Balanced ────────────────────────────────────
    │  drop_rate > 2.0 for 3 consecutive samples
    │  AND/OR render_time > 30ms for 3 consecutive samples
    ▼
Fast ────────────────────────────────────────
    │  drop_rate < 0.5 for 6 consecutive samples (12s)
    │  AND render_time < 10ms for 6 consecutive samples
    │  (more conservative stepping up)
    ▼
Balanced ──→ HighQuality (same conservative up-threshold)
```

**Why more conservative stepping up than down:** We want to react quickly to problems but be slow to re-enable heavy shaders to avoid oscillation.

## Immutable Quality Pinning

When the user manually selects a quality profile (via keybind, uosc menu, or console), the auto-adjust engine sets `pinned = true` for that profile. While pinned:

1. Auto-adjust is suppressed for that profile
2. The pin is removed when:
   - User selects a different profile manually
   - User toggles auto-adjust off then on
   - User explicitly commands `unpin-profile`
3. The OSD displays "Quality pinned: Balanced" to communicate state

This prevents the system from fighting the user's explicit choice.

## Edge Cases

### No video loaded
- Sampler returns 0 for all video properties
- Decision engine: no-op, no profile changes
- uosc display: "No video"

### File change mid-playback
- When a new file loads, metrics reset
- Decision engine resets to `initial_profile`
- Sampler restarts blank ring buffers

### Pause
- Stop sampling during pause (frame drops don't matter when paused)
- Resume sampling on unpause with clean state
- Use `mp.observe_property("pause", "bool", handler)` to detect

### Seek
- Brief spike in frame drops is normal after seek
- Ignore samples for 3 seconds after a seek event
- Use `mp.register_event("seek", handler)` to detect

### 4K Content
- Higher resolution content naturally has higher render times
- Apply resolution-aware thresholds: scale thresholds by pixel count relative to 1080p
- For 4K: render_time_threshold × 2.0, drop_rate_threshold × 1.5

### HDR Processing
- HDR tone mapping adds GPU load
- Detect via `video-params/primaries` or `hdr-metadata`
- Apply additional threshold buffer when HDR detected

## Performance Considerations

The monitoring script must use negligible CPU:

| Aspect | Approach | Impact |
|--------|----------|--------|
| Sampling rate | 2 seconds, not every frame | ~0.5 samples/sec |
| Property reads | Native types (number, bool) — avoid string | ~0.01ms per read |
| Avoid OSD writes | Only write status on change, not every sample | ~0.1ms per write |
| JSON encoding | Only when uosc display changes | ~0.05ms per encode |
| Ring buffer | Fixed-size table, no memory allocation | O(1) per sample |
| String operations | Minimize in hot path; build formatted strings only on change | Negligible |

**Expected overhead:** < 0.1% CPU on modern hardware. No measurable impact on rendering.

## Build Order

The components have these dependencies:

```
1. script-opts/performance_monitor.conf  ───┐
                                            ├──▶ 2. scripts/performance_monitor.lua
                                          ┌──┘       │
                                          │          ├──▶ 3. input.conf (keybindings)
                                          │          │
                                          │          └──▶ 4. uosc integration (menu entries)
                                          │
                                          └──── Independent of other work
```

**Order:**
1. **Configuration file** — Define thresholds, intervals, initial state. (No dependencies, ~15 min)
2. **Core script** — Sampling loop, property reading, basic status display. (Depends on config, ~2h)
3. **Keybindings** — Input.conf bindings for toggling. (Depends on script message names, ~30 min)
4. **Decision engine** — Threshold evaluation, profile application. (Depends on core script, ~1.5h)
5. **UI integration** — uosc menu entries, status indicator. (Depends on core script, ~1h)
6. **Edge case handling** — Seek debounce, pause handling, 4K scaling. (Depends on engine, ~1h)
7. **Testing** — Verify with 4K, 1080p, HDR content. (Depends on all above, ~1h)

Total: ~7h for first implementation.

## Testing Strategy

| Scenario | How to Test | Expected |
|----------|-------------|----------|
| Normal 1080p playback | Play 1080p H.264 file | Stays on HighQuality or Balanced |
| Heavy load simulation | Force software decode + FSRCNNX + KrigBilateral | Auto-downgrades to Balanced or Fast |
| 4K HDR playback | Play 4K HDR file | May autoselect Balanced (4K-aware) |
| Toggle monitoring | Ctrl+Shift+M | Stop sampling, restore profile, show status on OSD |
| Toggle auto-adjust | Ctrl+Shift+A | Keep current quality, stop auto changes |
| Manual quality select | Ctrl+Shift+1/2/3 | Pin profile, suppress auto-adjust |
| Seek spike | Seek during playback | Ignore metrics for 3s after seek |
| File change | Switch files mid-playback | Reset metrics and ring buffers |
| Pause/resume | Pause video | Stop sampling, resume clean |

## Open Questions for Implementation

- **`vo-performance` availability:** Needs verification with current mpv v0.38+ on Windows/d3d11. May return empty or incomplete. Fallback: use only `frame-drop-count` and `estimated-vf-fps` if `vo-performance` is unavailable.
- **uosc custom elements:** uosc doesn't natively support custom plugin elements in the control bar. May need to display metrics via OSD overlay or inject into uosc's `flash-` mechanisms. Alternative: use `mp.osd_message()` for status notifications.
- **`apply-profile` vs `set_property`:** `apply-profile` is destructive (overwrites entire option). For finer-grained control, we may need to set individual properties. Test which approach works better with the existing profiles.
- **`profile-restore` interaction:** The existing profiles don't use `profile-restore`. If we want undo behavior, we may need to add it to the Balaced profile definition.

## Sources

- [mpv Lua Scripting Reference](https://mpv.io/manual/stable/#lua-scripting) — HIGH confidence
- [mpv Property List (input.rst)](https://github.com/mpv-player/mpv/blob/master/DOCS/man/input.rst) — HIGH confidence
- [mpv-stats (Argon-/mpv-stats)](https://github.com/Argon-/mpv-stats) — Reference for performance data rendering — MEDIUM confidence
- [uosc main.lua script-message API](file://scripts/uosc/main.lua) — HIGH confidence (local source)
- [mpv gpu-next render performance issue #14824](https://github.com/mpv-player/mpv/issues/14824) — vo-performance property availability — MEDIUM confidence
- [mpv frame-drop-count discussion #16131](https://github.com/mpv-player/mpv/discussions/16131) — Lua frame drop reading patterns — MEDIUM confidence

# Stack Research

**Domain:** MPV Player Configuration — Adaptive Performance Monitoring
**Researched:** 2026-07-13
**Confidence:** HIGH

## Recommended Stack

### Core Technologies (Existing — Validated in v1.0)

| Technology | Version | Purpose | Why Recommended |
|------------|---------|---------|-----------------|
| MPV Player | v0.38+ | Core media engine | Provides state-of-the-art video/audio decoding and modern `vo=gpu-next` rendering API. |
| libplacebo | Latest | GPU rendering library | Backend for `vo=gpu-next` offering advanced scaling, debanding, and HDR/Dolby Vision tone mapping. |
| uosc | tomasklaen/uosc | Minimalist customizable GUI | A modern, highly configurable On-Screen Controller with context menus, hierarchical controls, and Lua integration. |
| thumbfast | po5/thumbfast | Timeline thumbnail previews | High-performance, lua-based thumbnail generator supporting hovering previews in uosc. |

### Supporting Shaders (Existing — Validated in v1.0)

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| FSRCNNX | 16-0-4-1 | High-fidelity luma upscaling | Used in `HighQuality` profile for pristine upscaling of SD/HD content (computationally heavy). |
| Ravu (Zoom) | r3 | High-performance upscaling | Used in `Balanced` profile. Highly efficient alternative to neural shaders. |
| KrigBilateral | Latest | Bilateral chroma upscaler | Used in `HighQuality` profile to upscale chroma channel using luma channel as reference. |
| CfL Prediction | Latest | Chroma From Luma prediction | Used in `Balanced` profile. Extremely lightweight chroma scaling. |
| SSimDownscaler | Latest | Downscaling with SSIM metric | Used for scaling 4K content down to 1080p SDR displays without haloing. |

### New: Adaptive Performance Monitoring Stack

#### Custom Lua Script: `auto-quality.lua`
**Core of the new feature.** A single self-contained Lua script that replaces the need for external tools or C plugins.

| Capability | Method | Why This Approach |
|------------|--------|-------------------|
| Frame timing monitoring | `mp.get_property_native("vo-passes")` — reads per-pass render/upload/present timing in nanoseconds | Most accurate built-in performance metric. Returns `last`, `avg`, `peak` for each rendering pass. Available in `vo=gpu-next`. **[HIGH confidence — verified in mpv manual and source code]** |
| Dropped frame detection | `mp.get_property("frame-drop-count")`, `mp.get_property("decoder-frame-drop-count")`, `mp.get_property("vo-delayed-frame-count")` | Direct mpv counters for frame delivery issues. **[HIGH confidence — verified in perfstats.lua]** |
| Display/video timing | `mp.get_property("display-fps")`, `mp.get_property("container-fps")` | Calculates frame budget (e.g., 16.7ms for 60fps). Auto-adjust triggers when render time exceeds ~80% of budget. **[HIGH confidence]** |
| Profile auto-switching | `mp.commandv("apply-profile", "Fast")` or `mp.commandv("apply-profile", "HighQuality")` | mpv's built-in runtime profile switching. This is the standard approach; no external tool needed. **[HIGH confidence — verified in mpv manual]** |
| Shader manipulation | `mp.commandv("change-list", "glsl-shaders", "clr", "all")` then `mp.commandv("change-list", "glsl-shaders", "append", path)` | Direct shader list management without profile indirection when needed. **[HIGH confidence]** |
| Persistent HUD overlay | `mp.create_osd_overlay("ass-events")` with periodic timer redraw | Standard approach for persistent on-screen displays in mpv. Used by stats.lua and uosc. **[HIGH confidence — verified in uosc main.lua]** |
| Temporary OSD message | `mp.osd_message(text, duration)` | Used for transient feedback (e.g., "Auto quality: Balanced"). **[HIGH confidence]** |
| Periodic monitoring loop | `mp.add_periodic_timer(interval, callback)` | Runs at configured interval (default: 2 seconds). Should be paused when monitoring is off or player is paused. **[HIGH confidence]** |
| Toggle monitoring on/off | Keybind → `script-binding auto-quality/toggle` | Uses mpv's `mp.add_key_binding()` with a named binding for script-message integration. **[HIGH confidence]** |
| Manual quality adjustment | Keybind → script-message to cycle profiles | Communicates with uosc via `mp.commandv("script-message-to", "uosc", "flash-timeline")` to flash UI feedback. **[HIGH confidence]** |

#### Optional: Performance Logging
**Deferred** — not in current milestone scope.

| Library | Purpose | Notes |
|---------|---------|-------|
| `mp.utils.get_time()` | High-precision timer for script operations | Built-in, no dependency. Used to measure script overhead. |
| Lua file I/O | Optional logging to file | `io.open()` available in mpv's Lua but keep minimal to avoid stutter. |

#### CPU/GPU Load Reading (DECIDED: NOT USED)
mpv's Lua sandbox does NOT expose system CPU/GPU load natively. Options considered:

| Approach | Status | Why Rejected |
|----------|--------|--------------|
| `os.execute("powershell Get-Counter ...")` | REJECTED | Subprocess call every 2 seconds causes stutter on Windows. Also blocking. |
| `mp.command_native({name="subprocess", ...})` | REJECTED | Async but still heavy. CPU/GPU load is a proxy metric — mpv's own frame timing is a direct metric. |
| Polling via separate background process | REJECTED | Over-engineered. Frame timing data already tells us everything we need. |
| **Rely on mpv metrics only** | **SELECTED** | `vo-passes` avg time compared to frame budget is the correct and standard way to measure playback performance. No external process needed. **[HIGH confidence]** |

### New File Structure

```
.
├── mpv.conf                        # Core configuration (existing)
├── input.conf                       # Keybindings (existing — add monitor toggle keys)
├── profiles.conf                    # Quality profiles (existing — add adaptive profile)
├── fonts/                           # Custom OSC fonts (existing)
├── script-opts/                     # Configuration files for Lua scripts
│   ├── modernx.conf                 # (existing, if using ModernX)
│   ├── uosc.conf                    # (existing — uosc config)
│   ├── thumbfast.conf               # (existing — thumbnail config)
│   └── auto-quality.conf            # NEW: Adaptive performance monitoring config
├── scripts/                         # Extension scripts
│   ├── uosc/                        # (existing — uosc OSC directory)
│   ├── autoload.lua                 # (existing)
│   ├── thumbfast.lua                # (existing)
│   └── auto-quality.lua             # NEW: Adaptive performance monitoring script
└── shaders/                         # (existing — GLSL shaders)
```

### New Configuration File: `script-opts/auto-quality.conf`

```ini
# Auto-quality monitoring configuration
# Monitoring interval in seconds
monitor_interval=2
# Auto-adjust enabled by default
auto_adjust=yes
# Render time thresholds (percentage of frame budget)
threshold_high=80
threshold_low=40
# HUD display enabled
show_hud=no
# HUD position (top-left, top-right, bottom-left, bottom-right)
hud_position=top-left
# Auto-adjust cooldown in seconds (prevents rapid switching)
cooldown=10
```

### Integration Points with Existing Config

#### 1. `input.conf` — New Keybindings
```lua
# Toggle performance monitoring HUD
Ctrl+i script-binding auto-quality/toggle-hud

# Toggle auto-adjust on/off
Ctrl+a script-binding auto-quality/toggle-auto

# Manual quality cycle (overrides auto)
Ctrl+1 script-binding auto-quality/set-quality HighQuality
Ctrl+2 script-binding auto-quality/set-quality Balanced
Ctrl+3 script-binding auto-quality/set-quality Fast
```

#### 2. `profiles.conf` — New Adaptive Profile
The adaptive profile is NOT a traditional profile — it's managed by the Lua script dynamically. But we might add:
```ini
[Auto]
profile-desc=Adaptive quality (managed by auto-quality.lua)
# This profile is a placeholder; the script manages actual switching
```

#### 3. `uosc.conf` — New Control Button
```
controls=menu,gap,subtitles,gap,command:equalizer:script-binding auto-quality/toggle-hud?Performance,gap,...
```

#### 4. Communication with uosc for Manual Quality
The script responds to `script-message-to auto-quality set-quality <profile>` commands from uosc menu items or keybindings. On quality change, it sends feedback:
```lua
mp.commandv("script-message-to", "uosc", "flash-timeline")
mp.osd_message("Quality: Balanced", 2000)
```

### Alternatives Considered

| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| Custom `auto-quality.lua` script | Built-in `stats.lua` | stats.lua is read-only display. We need auto-adjust capability. |
| `vo-passes` + frame-drop-count | External CPU monitor | Frame timing is a direct, non-blocking measurement. External polling introduces latency and overhead. |
| `apply-profile` for switching | Manual `glsl-shaders` set | `apply-profile` is cleaner because profiles encapsulate all settings (deband, dither, scalers) not just shaders. |
| `mp.add_periodic_timer` | `mp.add_timeout` re-arming | Periodic timer is cleaner for fixed-interval monitoring. |
| uosc control button | Custom MODERNX element | uosc already supports `command:` control items that can trigger script-bindings. No uosc fork needed. |

### What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| `os.execute` / `io.popen` for CPU polling | Blocks the Lua thread, causes frame drops | `vo-passes` frame timing — direct and non-blocking |
| C plugin for monitoring | Massive over-engineering. Requires separate compilation/distribution. | Pure Lua script — same API access, zero compilation |
| `profile-cond` for adaptive quality | Evaluates on every property change, slow, no hysteresis | Lua script with `apply-profile` — full control, cooldowns, hysteresis |
| Modifying `uosc/main.lua` | Forking uosc breaks updates | `script-message-to` communication — clean integration boundary |
| Heavy logging to disk | File I/O during playback causes stutter | Minimal in-memory counters, optional logging |

### Installation

```bash
# NEW: Place auto-quality.lua in scripts directory
# cp auto-quality.lua ~~/scripts/

# NEW: Place auto-quality.conf in script-opts directory
# cp auto-quality.conf ~~/script-opts/

# Existing files remain unchanged:
# - ~~/shaders/FSRCNNX_x2_16-0-4-1.glsl
# - ~~/shaders/ravu_z_ar_r3.glsl
# - ~~/shaders/krigbl.glsl
# - ~~/shaders/CfL_Prediction.glsl
# - ~~/shaders/ssimds.glsl
# - ~~/scripts/autoload.lua
# - ~~/scripts/uosc/ (uosc OSC directory)
```

### Version Compatibility

| Component | Compatible With | Notes |
|-----------|-----------------|-------|
| `vo-passes` property | mpv v0.32+ (stable in v0.38+) | Available for `vo=gpu-next`. Returns nil for `vo=gpu`. **[HIGH confidence]** |
| `apply-profile` command | mpv v0.21+ | Core mpv feature, long stable. **[HIGH confidence]** |
| `profile-restore` option | mpv v0.33+ | Needed by conditional profiles, not used by auto-quality.lua directly. |
| `change-list` command | mpv v0.21+ | Standard way to manipulate list options at runtime. **[HIGH confidence]** |
| `script-binding` input syntax | mpv v0.33+ | Required for named script bindings usable from uosc. **[MEDIUM confidence]** |
| uosc v5.x | mpv v0.38+ | Current uosc version in use (5.10.0). **[HIGH confidence — verified in main.lua]** |

### Lua API Reference (Key Functions)

```lua
-- Performance properties (all synchronous, non-blocking)
mp.get_property("frame-drop-count")                 -- string: total VO dropped frames
mp.get_property("decoder-frame-drop-count")          -- string: decoder dropped frames
mp.get_property("vo-delayed-frame-count")            -- string: frames exceeding vsync
mp.get_property("mistimed-frame-count")              -- string: displayed at wrong time
mp.get_property("display-fps")                       -- string: monitor refresh rate
mp.get_property("container-fps")                     -- string: video framerate
mp.get_property_native("vo-passes")                  -- table: {frame={desc, last, avg, peak, count, samples}}
mp.get_property("estimated-display-fps")             -- string: average display FPS
mp.get_property("vsync-ratio")                       -- string: vsyncs per video frame
mp.get_property("avsync")                            -- string: audio/video sync diff
mp.get_property("speed")                             -- string: playback speed multiplier

-- Profile switching commands
mp.commandv("apply-profile", "HighQuality")          -- apply named profile
mp.commandv("apply-profile", "Balanced")
mp.commandv("apply-profile", "Fast")

-- Direct shader manipulation
mp.commandv("change-list", "glsl-shaders", "clr", "all")                       -- clear all
mp.commandv("change-list", "glsl-shaders", "append", "~~/shaders/ravu_z_ar_r3.glsl")

-- Display
mp.osd_message("Hello", 2000)                        -- temporary OSD message
local ov = mp.create_osd_overlay("ass-events")       -- persistent overlay
ov.data = ass_text
ov:update()

-- Timers
mp.add_periodic_timer(2, callback)                   -- every 2 seconds
mp.add_timeout(5, callback)                          -- one-shot after 5 seconds

-- Key bindings
mp.add_key_binding("Ctrl+i", "toggle-hud", fn)       -- named binding for script-message

-- Script messages (from uosc)
mp.register_script_message("set-quality", function(profile)
    mp.commandv("apply-profile", profile)
end)

-- Options
local opts = {monitor_interval=2}
mp.options.read_options(opts, "auto-quality")
```

### Sources

#### Primary (HIGH confidence)
- [mpv Manual — Properties](https://mpv.io/manual/master/#property-list) — `vo-passes`, `frame-drop-count`, `display-fps`, `vo-delayed-frame-count`
- [mpv Manual — List of Input Commands](https://mpv.io/manual/master/#list-of-input-commands) — `apply-profile`, `change-list`
- [mpv Lua Scripting Documentation](https://mpv.io/manual/master/#lua-scripting) — `mp.add_periodic_timer`, `mp.create_osd_overlay`, `mp.commandv`
- [mpv Manual — Runtime Profiles](https://mpv.io/manual/master/#runtime-profiles) — `profile-restore`, `apply-profile restore`
- [kevinlekiller/mpv_scripts/perfstats.lua](https://github.com/kevinlekiller/mpv_scripts/blob/master/perfstats/perfstats.lua) — Reference implementation for reading frame timing in Lua (118 lines, GPL-2.0)
- [mpv player/lua/stats.lua](https://github.com/mpv-player/mpv/blob/master/player/lua/stats.lua) — Built-in stats display, shows `vo-passes` access pattern
- [tomasklaen/uosc](https://github.com/tomasklaen/uosc) — uosc documentation for `command:` control items and `script-message-to` integration

#### Secondary (MEDIUM confidence)
- [mpv GitHub Issue #14824](https://github.com/mpv-player/mpv/issues/14824) — Confirms `vo-passes` works with `vo=gpu-next`, not `vo=gpu`
- [mpv GitHub Issue #17626](https://github.com/mpv-player/mpv/issues/17626) — Performance regression analysis confirming `vo-passes` timing accuracy
- [ferreum/mpv-skipsilence](https://github.com/ferreum/mpv-silence) — Reference for auto-adjust Lua patterns using `apply-profile` at runtime

#### Rejected Approaches (Documented for posterity)
- CPU load via `os.execute` — rejected due to blocking behavior and overhead (see what NOT to use)
- C plugin — rejected as over-engineered for this feature scope

---
*Stack research for: MPV Player Configuration — Adaptive Performance Monitoring*
*Researched: 2026-07-13*

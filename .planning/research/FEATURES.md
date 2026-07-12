# Feature Research: Adaptive Performance Monitoring for mpv

**Domain:** Real-time video playback performance monitoring and auto-quality adjustment for mpv media player
**Researched:** 2026-07-13
**Confidence:** HIGH

> **Note:** This project uses **uosc** (not ModernX) as the OSC UI, despite STACK.md mentioning ModernX. All input.conf bindings, script-opts, and scripts/ directory use uosc. This document assumes uosc integration.

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Show frame drop count during playback | mpv's built-in `stats.lua` (`i` key) has had this for years; users expect to see when performance degrades | LOW | mpv exposes `frame-drop-count` and `vo-delayed-frame-count` properties natively; trivial to display in OSD overlay |
| Show current FPS / render time | Gamer-adjacent users (the mpv power user demographic) expect an FPS counter; mpv provides `estimated-display-fps` and `vsync-ratio` properties | LOW | `vsync-ratio` > 1.0 indicates frames taking multiple vsyncs = render bottleneck |
| Manual quality profile switching via keybind | Users expect Ctrl+key or function key to cycle quality (Netflix doesn't offer this, but every power-user mpv config does) | LOW | Already partially done via `apply-profile` in profiles.conf; needs dedicated key and OSD feedback |
| Visual indicator that quality is being auto-adjusted | Users need to know *why* their video suddenly looks different; silent auto-adjust creates confusion | LOW | Brief OSD message like "Auto-Quality: Balanced (35ms render time)" is sufficient |
| Toggle auto-quality on/off | Users must be able to disable automatic adjustment when they want maximum quality regardless of performance | LOW | Single keybind + uosc button to toggle; default ON |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not required, but valuable.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Auto-adjust quality profiles based on real-time render performance | Mimics Netflix/YouTube ABR but for render performance (not network). No existing mpv script does this. | HIGH | Core innovation. Monitor `vo-delayed-frame-count` and `frame-drop-count` deltas per second, auto-switch HighQuality→Balanced→Fast when drops exceed threshold. Must implement hysteresis to avoid oscillation. |
| Visual HUD overlay with frame time graph | Users see a small unobtrusive graph (last 5-10 seconds of frame times) in corner of video, like Fraps/MSI Afterburner | MEDIUM | Render using `mp.add_forced_key_binding` + `mp.osd_message` with ASS drawing, or raw overlay. Must be toggleable and auto-hide after N seconds. |
| Gradient color-coding on stats (green/yellow/red for good/warning/critical) | At-a-glance understanding of health without reading numbers | LOW | Color thresholds: green (<16ms frame time), yellow (16-33ms), red (>33ms). Applied to OSD text and uosc badge. |
| uosc controls bar integration — performance badge + quality toggle button | Single button in the uosc controls bar shows current quality level and toggles auto-mode; badge shows frame drop count | MEDIUM | Use uosc's `set-button` API for a managed button. Badge updates every ~1s. Button click toggles auto-quality. Long-press or right-click opens quality menu. |
| Intelligent hysteresis — prevents rapid quality oscillation | Naive implementation would flicker between profiles on borderline content. Proper hysteresis makes it feel polished. | MEDIUM | Must track state duration: stay in current profile for minimum N seconds (e.g., 10s), require sustained improvement/decline before switching, use different thresholds for upshift vs downshift. |
| Per-scene adaptation (detect complex scenes vs static) | Action scenes need more GPU; a static dialog scene can handle higher quality. This is what Netflix's DO (Dynamically Optimized) encoding does. | HIGH | Track frame time variance. Sudden spike != sustained degradation. Only downshift after sustained delta (5+ consecutive samples above threshold). |
| Logging — record performance data to file | Enables users to tune their configs and understand performance patterns | LOW | Write CSV/JSON log of timestamp, profile, frame drops, render time. Append-only, max 1MB, auto-rotate. Can be used to recommend optimal default profile. |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create problems.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Show CPU/GPU utilization in OSD | "I want to know if my GPU is the bottleneck" | mpv has no native access to OS-level CPU/GPU utilization. Querying it requires external process calls (WMIC/PowerShell) which block Lua's single-threaded event loop and cause stutter. On Windows, this is particularly unreliable. | Use mpv's built-in render time metrics instead — they directly measure the render pipeline, which is a better proxy for performance bottlenecks than generic GPU load % |
| Aggressive polling (every frame) for max accuracy | "I want real-time data" | Polling every frame in Lua causes measurable overhead (Lua's event loop adds latency). Frame-perfect accuracy is meaningless for auto-adjust decisions which should be based on smoothed trends. | Poll at 2-4 Hz (every 250-500ms). Use a rolling average of the last 3-5 samples for decisions. This adds <1% CPU overhead and is imperceptible. |
| Visual sparklines / mini-chart overlaid on video | "Pretty graphs make it feel professional" | Continuous ASS redraw on every frame tick is expensive. mpv's OSD was not designed for real-time graphing at video framerate. Complex HUDs can cause the very frame drops they're trying to monitor. | Use a sparse OSD (update every 500ms to 1s). Use text-based bar visualization (`█████░░░`) instead of vector graphics. Or render to a separate overlay layer only when stats are visible. |
| Save user's last auto-quality decision as default | "Remember my preference per video" | Per-file or per-resolution persistence adds state management complexity. Users expect it to "just work" without config files per video. | Use a simple model: auto-quality always starts with the highest profile that the GPU can handle. Users intervene manually only when auto is OFF. Don't persist profile choice per file — it adds maintenance burden. |
| Network usage monitoring | "Netflix shows bandwidth, why can't mpv?" | mpv plays local files 95% of the time. Network stats are only meaningful for streaming URLs (yt-dlp). Dual-purpose monitoring adds complexity and confusion. | Keep the feature scope focused on **render performance**. Network ABR is a completely different system (managed by yt-dlp format selection, not render pipeline). |
| Automatic shader unloading mid-playback (not just profile switch) | "Save every millisecond" | Dynamically loading/unloading GLSL shaders during playback can cause visible pipeline stalls on some GPU drivers. mpv's `glsl-shaders` property change triggers a renderer re-init. | Use profile switching instead. Profiles are designed for atomic, clean transitions. Never hot-unload individual shaders — always go through `glsl-shaders-clr` + profile load. |

## Feature Dependencies

```
[Monitor Performance]
    └──requires──> [Read mpv performance properties]
                       └──requires──> [mpv v0.36+ with gpu-next]
    └──enhances──> [Auto Adjust Quality]
                          └──requires──> [Existing Quality Profiles (HighQuality/Balanced/Fast)]
                          └──requires──> [Hysteresis Logic]
                          └──enhances──> [uosc Controls Bar Integration]

[Auto Adjust Quality]
    └──requires──> [Manual Quality Switching Works]
    └──conflicts──> [Manual Quality Override] (when auto is ON and user manually switches)

[Toggle Monitoring On/Off]
    └──requires──> [Monitor Performance]

[Toggle Auto Quality On/Off]
    └──requires──> [Auto Adjust Quality]

[uosc Controls Bar Integration]
    └──requires──> [uosc v5.0+ with set-button API]
    └──enhances──> [Toggle Monitoring On/Off]
    └──enhances──> [Toggle Auto Quality On/Off]

[Manual Quality Adjustment via Keybind]
    └──requires──> [Existing Quality Profiles (HighQuality/Balanced/Fast)]

[Visual HUD Overlay]
    └──requires──> [Monitor Performance]
    └──conflicts──> [uosc Controls Bar Integration] (if both try to render stats, avoid duplication)
```

### Dependency Notes

- **Monitor Performance is the foundation:** Everything depends on reading `frame-drop-count`, `vo-delayed-frame-count`, `vsync-ratio`, and `estimated-display-fps` at regular intervals. If this doesn't work, nothing else does.
- **Quality profiles must exist before auto-adjustment:** The auto-adjust logic selects a profile and calls `apply-profile`. The HighQuality/Balanced/Fast profiles already exist in `profiles.conf` — this is the precondition that makes this milestone feasible.
- **Hysteresis prevents oscillation:** Without it, a borderline video would cause rapid cycling between profiles every polling interval (~500ms), which looks broken. Hysteresis is a **hard requirement** for the auto-adjust feature, not a nice-to-have.
- **Manual override conflicts with auto mode:** If user manually selects a profile while auto is ON, should auto resume? Decision: manual selection should **disable auto** (user intent wins), with OSD confirmation "Auto-Quality paused. Press Q to resume."
- **uosc integration is optional but enhances UX greatly:** The `set-button` API lets a third-party script add a fully themed button to the uosc controls bar. Without it, users must rely on keybind OSD only, which is less discoverable.

## MVP Definition

### Launch With (v1.1 Milestone)

Minimum viable product for the adaptive performance monitoring milestone.

- [x] **Existing Quality Profiles** — HighQuality/Balanced/Fast already defined in profiles.conf (precondition)
- [x] **Manual profile switching via keybind** — Partial (via OSD menu in input.conf, needs dedicated key)
- [ ] **Performance Monitor (Lua script)** — Core monitoring engine:
  - Poll `frame-drop-count`, `vo-delayed-frame-count`, `vsync-ratio`, `estimated-display-fps` at 2Hz
  - Rolling average of last 3 samples for stability
  - Exposure via script properties for other components to consume
- [ ] **Auto-Quality Engine** — Decision logic:
  - Downshift triggers: >3 dropped frames in 5s window OR avg render time > 30ms (for 24fps content) / >16ms (for 60fps)
  - Upshift triggers: 0 dropped frames for 10s AND avg render time < 50% of target
  - Hysteresis: minimum 8s between any quality change, direction-dependent thresholds
  - Profile mapping: HighQuality→Balanced→Fast (and reverse)
- [ ] **Keybind: toggle auto-quality** — `Ctrl+q` or similar to toggle auto-quality ON/OFF
- [ ] **Keybind: cycle quality profiles** — `Ctrl+w` or similar for manual override when auto is off
- [ ] **OSD feedback** — Brief message on each quality change: "Auto-Quality: Balanced (2 drops, 28ms render)"
- [ ] **Toggle monitoring display** — `Ctrl+Shift+i` to show/hide performance HUD

### Add After Validation (v1.2)

Features to add once core monitoring works.

- [ ] **uosc controls bar button** — Quality button with badge (frame drops), click toggles auto, right-click opens quality profiles menu via uosc's Menu API
- [ ] **Color-coded performance HUD** — Green/Yellow/Red indicators for quick assessment
- [ ] **Performance logging** — CSV log file for tuning diagnostics
- [ ] **Auto-adapt polling rate** — Lower polling frequency when performance is stable (saves CPU)

### Future Consideration (v2+)

Features to defer.

- [ ] **Per-video auto-quality persistence** — Remember that "this 4K HDR file needs Balanced" — adds complexity, unclear value vs just letting auto work
- [ ] **Display-sync aware adaptation** — Detect adaptive sync (GSync/FreeSync) and adjust thresholds — niche, complex
- [ ] **Machine learning-based scene complexity prediction** — Pre-analyze upcoming frames to pre-emptively adjust — overengineered for a config repo
- [ ] **Cross-process GPU utilization query** — Via NVML/ADLX — adds dependencies, brittle across GPU vendors

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Auto-quality with hysteresis | HIGH — core value of milestone | HIGH — decision logic, edge cases | P1 |
| Performance monitoring (poll mpv props) | HIGH — foundation for everything | LOW — ~50 lines of Lua | P1 |
| Keybind: toggle auto-quality on/off | HIGH — user control is essential | LOW — single input.conf line + script var | P1 |
| Keybind: manual quality cycle | HIGH — direct user control | LOW — already partially supported | P1 |
| OSD feedback on quality change | MEDIUM — users must know what's happening | LOW — single `show-text` command | P1 |
| Color-coded performance HUD overlay | MEDIUM — nice visibility | MEDIUM — ASS rendering | P2 |
| uosc controls bar integration | HIGH — discoverability, polished UX | MEDIUM — set-button API, badge update | P2 |
| Toggle HUD visibility (Ctrl+Shift+i) | MEDIUM — users want to hide clutter | LOW — script state toggle | P1 |
| Performance logging to file | LOW — debugging aid | LOW — file I/O in Lua | P3 |
| Intelligent per-scene adaptation | MEDIUM — smoother in action scenes | HIGH — complex signal processing | P3 |

**Priority key:**
- P1: Must have for milestone completion
- P2: Should have, adds polish and discoverability
- P3: Nice to have, future consideration

## Complete UX Flow

### Auto-Quality Flow

```
User starts playback
    │
    ▼
[Monitor] starts polling at 2Hz
    │
    ▼
Is auto-quality ON?
    ├── NO → Display current profile in HUD (if visible)
    │          User can manually cycle with Ctrl+w
    │
    └── YES → Evaluate every 500ms:
                  ├── SUSTAINED HIGH FRAME DROPS (>3 in 5s) → Downshift
                  │       HighQuality → Balanced → Fast
                  │       With hysteresis: stay 10s minimum per level
                  │
                  ├── SUSTAINED GOOD PERFORMANCE (0 drops, <50% target time for 10s) → Upshift
                  │       Fast → Balanced → HighQuality
                  │
                  └── STABLE → Do nothing

On quality change:
    → Show OSD: "Auto-Quality: Balanced (render: 28ms, drops: 2)"
    → If uosc button exists: update badge count + icon
    → Log event (if logging enabled)
```

### uosc Button States

```
[Default — auto is ON, no issues]
Icon: quality_level (based on current profile)
Badge: "" (no drops) or "2" (frame drops)
Tooltip: "Auto-Quality: HighQuality • Click to toggle auto"
Color: default

[Auto is ON, frame drops detected]
Icon: quality_level (current profile)
Badge: "3" (increments)
Tooltip: "Auto-Quality: Balanced (3 drops) • Click to toggle auto"
Color: yellow → red badge if severe

[Auto is OFF]
Icon: quality_level
Badge: "OFF"
Tooltip: "Auto-Quality: OFF (HighQuality) • Click to enable auto"
Color: grayed out / dimmed
```

### Keyboard Shortcuts

| Key | When | What |
|-----|------|------|
| `i` | Always | Toggle built-in mpv stats overlay (existing mpv default) |
| `Ctrl+Shift+i` | Always | Toggle custom light-weight performance HUD (our script) |
| `q` | Auto ON | Disable auto-quality, keep current profile |
| `q` | Auto OFF | Enable auto-quality |
| `Ctrl+w` | Auto OFF | Cycle quality profiles: HighQuality→Balanced→Fast (wraps) |
| `Ctrl+w` | Auto ON | Override profile manually (disables auto), then cycle |

### OSD Messages

| Event | Message | Duration |
|-------|---------|----------|
| Auto enabled | "Auto-Quality: ON" | 1.5s |
| Auto disabled | "Auto-Quality: OFF (HighQuality)" | 1.5s |
| Auto downshift | "Auto-Quality: Balanced (2 drops)" | 2s |
| Auto upshift | "Auto-Quality: HighQuality (stable)" | 2s |
| Manual profile change | "Profile: Fast (auto off)" | 2s |
| HUD toggled on | Shows HUD in corner | Persistent until toggle off |

## Technical Constraints

1. **Lua is single-threaded.** Any blocking operation (file reads, process calls) stalls the UI. All monitoring must be event-based or timer-based with minimal overhead.
2. **OSD rendering has performance cost.** Drawing complex ASS every tick adds GPU work. Keep HUD updates to max 2-4 Hz. Use text-only, no vector graphics.
3. **Window resize resets OSD position.** Must re-draw on window resize event.
4. **Profile switching triggers renderer re-init.** This can itself cause a frame drop. The auto-adjust must tolerate this (don't react to the drop caused by your own switch).
5. **mpv property availability varies by VO.** `vo-delayed-frame-count` requires `vo=gpu-next` (already configured). `vo-passes` timing data is gpu-next only.

## Sources

- [mpv manual — STATS page](https://mpv.io/manual/master/#stats) — Built-in stats overlay, frame drop display, key bindings (HIGH confidence)
- [mpv manual — Property List](https://mpv.io/manual/stable/#property-list) — `frame-drop-count`, `vo-delayed-frame-count`, `vsync-ratio`, `estimated-display-fps` (HIGH confidence)
- [mpv manual — Lua Scripting](https://mpv.io/manual/stable/#lua-scripting) — `mp.add_periodic_timer`, `mp.observe_property`, `mp.set_property`, `mp.osd_message` (HIGH confidence)
- [uosc Wiki — API for 3rd party scripts](https://github.com/tomasklaen/uosc/wiki) — `set-button` API, `set <prop> <value>`, Menu API (HIGH confidence)
- [mpv-player/mpv/stats.lua](https://github.com/mpv-player/mpv/blob/master/player/lua/stats.lua) — Built-in reference implementation for performance stats display (HIGH confidence)
- [Argon-/mpv-stats](https://github.com/Argon-/mpv-stats) — Community stats script, frame timing graphs, feature reference (MEDIUM confidence)
- [Netflix Tech Blog — Dynamically Optimized Encoding](https://netflixtechblog.com/all-of-netflixs-hdr-video-streaming-is-now-dynamically-optimized-e9e0cb15f2ba) — Reference for adaptive quality behavior, hysteresis patterns (MEDIUM confidence)
- [ABR streaming UX patterns — Bitmovin](https://bitmovin.com/blog/adaptive-streaming) — Industry standard for adaptive quality user experience (MEDIUM confidence)
- [hooke007/mpv_PlayKit — Performance Optimization](https://deepwiki.com/hooke007/mpv_PlayKit/8.5-performance-optimization) — Chinese community best practices for mpv performance (LOW confidence — single source)
- [he2a/mpv-scripts — sview.lua](https://github.com/he2a/mpv-scripts) — Reference for shader display in OSD, lightweight (MEDIUM confidence)

---
*Feature research for: Adaptive Performance Monitoring in mpv config*
*Researched: 2026-07-13*

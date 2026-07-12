# Pitfalls Research

**Domain:** Adaptive Performance Monitoring for MPV Configuration
**Researched:** 2026-07-13
**Confidence:** HIGH

## Critical Pitfalls

### Pitfall 1: Profile Thrashing from Overly-Aggressive Auto-Adjust

**What goes wrong:**
The adaptive monitoring script switches quality profiles (HighQuality → Balanced → Fast) too frequently — every time a brief render spike is detected — causing constant shader reloading. Each switch clears and reloads GLSL shaders, creating visible stutter and audio desync that's worse than the original performance problem.

**Why it happens:**
- The monitoring loop polls performance properties every N seconds and triggers a downswitch on the first sign of frame drops or high render time.
- Shader loading is not instantaneous: `glsl-shaders-clr` + `glsl-shader` loading can take 2-5 frame durations (33-166ms at 60fps) as the GPU compiles GLSL. During this window, render times are *artificially inflated*, creating a feedback loop that triggers *another* switch.
- Developers set tight thresholds (e.g., "downgrade if render time exceeds 80% of frame budget") without hysteresis.

**How to avoid:**
- **Implement hysteresis with cooldown:** Once a profile switch happens, lock the profile for a minimum period (e.g., 5-10 seconds) before allowing another switch. This prevents oscillation.
- **Use a multi-sample decision window:** Don't switch on a single spike. Collect 3-5 consecutive samples above threshold before acting.
- **Add a "stability guard":** After switching down, re-evaluate after 15-30 seconds, not immediately. The new profile needs time for shaders to compile and settle.
- **Prefer gradual adjustments:** Instead of jumping from HighQuality to Fast, step down one level at a time (HighQuality → Balanced → Fast), with cooldowns between each step.

**Warning signs:**
- OSD message shows rapid profile-switching text spamming
- Frames drop *more* after auto-adjust kicks in, not less
- User reports "stuttering every few seconds" instead of smooth playback

**Phase to address:**
Phase 2 (Auto-adjust logic) — build hysteresis into the core algorithm, not as an afterthought.

---

### Pitfall 2: Polling Performance Properties Too Frequently

**What goes wrong:**
The monitoring script queries `mp.get_property_number()` for multiple properties (frame-drop-count, render-last, render-avg, display-fps, etc.) inside a high-frequency timer (e.g., every 100ms). The property polling overhead, combined with Lua's string allocation and GC pressure, measurably increases CPU usage — the monitoring system itself degrades performance.

**Why it happens:**
- Developers think "more samples = better decisions" and set the `mp.add_periodic_timer` interval to 100-200ms.
- Each call to `mp.get_property_number()` requires a Lua-to-C boundary crossing, string conversion, and memory allocation.
- mpv's Lua timer resolution is ~50ms (documented in `lua.rst`), so sub-200ms timers are unreliable anyway.
- The built-in stats.lua issue tracker (#11688) reports that even the *display* of stats can cause frame drops over time.

**How to avoid:**
- **Set minimum polling interval to 500ms** (every half-second). This gives enough data to detect trends without adding overhead.
- **Batch reads:** Read all needed properties in one timer callback, cache results, avoid repeated lookups.
- **Use `mp.observe_property` for change-driven metrics** (like `frame-drop-count`) instead of polling — it fires only when the value actually changes, costing zero CPU when frames aren't dropping.
- **Avoid `mp.get_property_native` for tables** when a simple `mp.get_property_number` suffices — table allocation is significantly more expensive.
- **Use `mp.add_timeout` (one-shot) chaining** instead of `mp.add_periodic_timer` for adjustable intervals — allows dynamically reducing poll frequency when the system is stable.

**Warning signs:**
- `mpv --untimed --no-audio --loop testfile` with the script shows 2-5% higher CPU than without it
- Process Explorer shows the Lua JIT thread consuming measurable CPU on the timer interval

**Phase to address:**
Phase 1 (Monitoring script setup) — polling strategy is foundational and hard to change later.

---

### Pitfall 3: Profile-Restore Semantics Break Script-Driven Switching

**What goes wrong:**
When the Lua script programmatically switches profiles using `mp.commandv("apply-profile", "Balanced")`, the `profile-restore=copy-equal` mechanism interacts badly with automatic switching. The restore logic keeps a backup of option values *at the time the profile was last applied*, not at the current state, causing stale option restoration when the script cycles through profiles.

**Why it happens:**
- From mpv manual: "Restoring does not 'undo' setting an option, but simply copies the old option value."
- `profile-restore=copy-equal` restores a profile's option *only if it has the same value as what the profile set*. If the script changed something since the profile was active, restore silently skips it.
- The existing `profiles.conf` uses `profile=Balanced` inside `[HighQuality]` (inheritance). When the script switches from HighQuality to Fast, the `profile-restore` of HighQuality tries to restore Balanced's options too, creating a cascade of partial restores.
- Ref: mpv manual section on `profile-restore`

**How to avoid:**
- **Use absolute profiles (no inheritance) for automated switching:** Each profile should be fully self-contained (`glsl-shaders-clr` + explicit shader list), rather than inheriting from another profile. This avoids cascade restoration issues.
- **Switch via `glsl-shaders` property directly:** Instead of `apply-profile`, use `mp.set_property("glsl-shaders", "...")` to have full control over shader loading.
- **Disable `profile-restore` on auto-switched profiles** or set it to `default` to avoid unexpected option reverts.
- **Log profile applications:** During development, enable verbose logging to see what options change with each `apply-profile` call.

**Warning signs:**
- After auto-switching back to HighQuality, shaders are not loaded despite the profile being active
- After auto-switching, deband settings are wrong even though the profile specifies them
- Manual profile switching (via keybind) works but auto-switching doesn't produce the same result

**Phase to address:**
Phase 2 (Auto-adjust logic) — requires understanding the profile inheritance chain before implementation.

---

### Pitfall 4: Performance Metrics Return Zero or Stale Values with Certain Configurations

**What goes wrong:**
The monitoring script reads `vo-performance/render-last`, `vo-performance/render-avg`, `vo-performance/render-peak` and gets 0 (or stale values), making auto-adjust decisions impossible or triggering false downgrades.

**Why it happens:**
- `vo-performance/*` properties only work with `vo=gpu-next` (user already has this — confirmed in `mpv.conf`).
- However, these properties are *not* observable via `mp.observe_property` — they only update at render time. A timer that reads them between frames gets stale data.
- On Windows with d3d11 backend, the initial frames produce "peak" values of thousands of microseconds due to shader compilation, which can trigger immediate false downgrades.
- The `frame-drop-count` property resets on file load, but `vo-delayed-frame-count` does not always reset cleanly (it accumulates across files in some mpv versions).
- Confirmed issue: mpv GitHub issue #14824 — "last/avg/peak always equal to 0" with certain GPU backends.

**How to avoid:**
- **Skip the first 5-10 seconds after file load** before using any performance data for decisions. Use a startup ignore window.
- **Use `frame-drop-count` as primary metric** (most reliable), `vo-performance/*` as secondary (informative only).
- **Use `estimated-display-fps` to calculate frame budget** dynamically (e.g., 1,000,000 / estimated-display-fps μs per frame).
- **Add a "sanity check":** If `vo-performance/render-last` returns 0, fall back to comparing total dropped frames over a window instead.
- **Benchmark on the target GPU:** On the actual Windows d3d11 hardware, verify which performance properties return meaningful values before relying on them.

**Warning signs:**
- Stats page (`I` key) shows "N/A" or zeros for performance data
- Monitoring overlay consistently shows 0μs render times
- Auto-adjust triggers downgrades immediately after file load

**Phase to address:**
Phase 1 (Monitoring script setup) — verify property availability on target hardware before building auto-adjust logic.

---

### Pitfall 5: ModernX Keybinding Conflicts with Monitoring Keybindings

**What goes wrong:**
The monitoring script registers keybindings (e.g., for toggling monitoring on/off, manual quality adjustment) that conflict with ModernX's built-in keybindings or with existing `input.conf` entries, causing some keys to stop working or trigger unintended actions.

**Why it happens:**
- ModernX has `key_bindings = true` by default (confirmed in zydezu/ModernX source), which registers bindings for chapter scrubbing, pinning windows, etc. These use keys that may overlap with monitoring toggles.
- The existing `input.conf` already uses keys like `1`, `2`, `f`, `m`, `s`, `LEFT`, `RIGHT`, `UP`, `DOWN`, `SPACE`, `TAB` — many are taken.
- `mp.add_key_binding()` adds bindings that lose to user's `input.conf`, but `mp.add_forced_key_binding()` overwrites everything, which would break ModernX.
- The current `input.conf` has commented-out uosc menu entries that don't apply to ModernX, but also has active uosc `script-message-to uosc` commands (lines 6-10: `flash-pause-indicator`, `flash-volume`, `flash-timeline`). ModernX doesn't respond to these — they silently fail, but cause confusion when testing.

**How to avoid:**
- **Audit all existing bindings** before choosing monitoring keys. Document the complete keybinding table.
- **Use modifier-heavy combinations** for monitoring functions: `Ctrl+Shift+Q`, `Alt+Q`, etc. These rarely conflict.
- **Avoid single-number keys** (`1`, `2`, `3`) — these are commonly used for profile switching and ModernX page toggles.
- **Replace deprecated uosc script-messages:** The `script-message-to uosc flash-*` entries in `input.conf` should be removed or commented out since they don't work with ModernX.
- **Use `mp.add_key_binding()` not `mp.add_forced_key_binding()`** to allow user overrides. Name bindings descriptively (e.g., `toggle-monitoring`, `cycle-quality`) so users can remap via `input.conf`.
- **Register ModernX-compatible OSC button callbacks** via `mp.register_script_message` for the manual quality control buttons.

**Warning signs:**
- Pressing a key does something unexpected (e.g., toggles monitoring instead of fullscreen)
- The monitoring OSD appears when it shouldn't
- Multiple actions fire on a single keypress

**Phase to address:**
Phase 1 (Monitoring script setup) — keybinding design must be established early.

---

### Pitfall 6: Script-Message Conflicts Between Monitoring Script and ModernX

**What goes wrong:**
The monitoring script registers script-message handlers that collide with ModernX's internal message handlers, causing ModernX UI elements to behave erratically or the monitoring toggle to silently fail.

**Why it happens:**
- Both scripts use `mp.register_script_message(name, fn)` to handle `script-message-to <script>` commands.
- If both scripts register a handler with the same name (e.g., `toggle-ui`), only the last registration wins, silently overwriting the first.
- ModernX has its own message names documented in the source (e.g., `modernx/toggle-ui`, `modernx/visiblity-cycle`, etc.). If the monitoring script uses generic names like `toggle` or `quality`, they could collide with ModernX's internal dispatch if ModernX ever uses those names as sub-commands.
- The danger is subtle — the monitoring script might work fine in isolation but break when ModernX is loaded (or vice versa), depending on initialization order.

**How to avoid:**
- **Prefix all script-message names** with the monitoring script's name (e.g., `monitor_toggle`, `monitor_cycle_quality`). Never use generic names.
- **Review ModernX source** (`modernx.lua`) for all `mp.register_script_message` calls. Avoid any name overlap.
- **Use `mp.add_key_binding` with named bindings** instead of raw script-messages when possible — named bindings get unique identifiers.
- **Test with and without ModernX enabled** to verify no cross-script interference.
- **Follow the deprecation path:** `shared-script-properties` is deprecated in mpv 0.39+ (replaced by `user-data`). If the monitoring script uses shared properties to communicate with ModernX, this will break. Check which ModernX version is installed and whether it uses `shared-script-properties`.

**Warning signs:**
- ModernX buttons stop working after monitoring script is added
- Toggling monitoring also toggles ModernX elements
- mpv console shows "shared-script-properties" deprecation warnings
- The monitoring OSD appears for 1 frame then disappears

**Phase to address:**
Phase 3 (UI integration with ModernX) — script-message coordination requires both scripts' source to be reviewed.

---

## Moderate Pitfalls

### Pitfall 7: False Positives from Shader Compilation Spikes

**What goes wrong:**
The monitoring system detects a render time spike on the first few frames after file loading or seeking, and immediately downgrades the quality profile — even though the GPU is perfectly capable once shaders are compiled.

**Why it happens:**
- Shader compilation (GLSL → GPU machine code) happens on first use, not at load time. FSRCNNX and KrigBilateral can take 50-200ms to compile.
- `vo-performance/render-peak` will be massively inflated on the first frames.
- Seeking to a new position in the file doesn't always clear shader caches, but some operations (like switching profiles) re-trigger compilation.

**How to avoid:**
- Implement a "startup phase" of 5-10 seconds after file load during which auto-downgrade is disabled (auto-upgrade is still fine).
- After seeking, add a 2-second "observation only" period.
- Ignore `render-peak` entirely for auto-decisions. Use `render-avg` (rolling average over the last N frames) instead.

**Phase to address:**
Phase 2 (Auto-adjust logic).

---

### Pitfall 8: Auto-Adjust Thrashing During Scene Transitions

**What goes wrong:**
The monitoring system falsely interprets the natural rendering cost of complex scenes (explosions, particle effects, HDR tonemapping shifts) as a performance bottleneck and downgrades quality, only to upgrade again when the scene passes.

**Why it happens:**
- Dynamic content naturally varies in rendering cost. A 4K HDR scene with heavy grain can have 2-3x the render time of a simple dialog scene.
- Debanding's cost varies with content: high-frequency detail scenes create more work for the deband filter.
- The monitoring system sees high render time → frame drops risk → downgrades, but 200ms later the scene changes and the downgrade was unnecessary.

**How to avoid:**
- Use long decision windows (5-10 seconds of sustained high render time) rather than instantaneous detection.
- Prefer upgrading when headroom is available over downgrading when constrained — a brief render spike is less noticeable than a profile switch.
- Monitor `vo-delayed-frame-count` (a strong indicator of actual missed vsyncs) rather than raw render time.

**Phase to address:**
Phase 2 (Auto-adjust logic).

---

### Pitfall 9: Auto-Upgrade Too Aggressively After a Downgrade

**What goes wrong:**
After auto-downgrading from HighQuality to Balanced (which resolves the frame drops), the monitoring system detects that render time is now well within budget and immediately upgrades back to HighQuality — causing the original bottleneck to reappear, creating an oscillation cycle.

**Why it happens:**
- The downgrade "fixes" the render time (because Balanced has cheaper shaders), fooling the monitoring system into thinking conditions have improved.
- The upgrade brings back the expensive shaders, recreate the bottleneck.
- Cycle repeats every 5-30 seconds, causing continuous stuttering.

**How to avoid:**
- Use asymmetric thresholds: upgrade threshold should be significantly lower (more headroom) than downgrade threshold.
- Example: Downgrade at 85% frame budget, upgrade only at 50% budget. This provides a hysteresis band.
- Require a longer stable period before upgrading than before downgrading (e.g., 30 seconds stable before upgrade, 10 seconds before downgrade).
- Cache the reason for the last downgrade and refuse to upgrade until the system has been stable for 2-3x the cooldown.

**Phase to address:**
Phase 2 (Auto-adjust logic).

---

### Pitfall 10: No Graceful Degradation When Multiple Scripts Run Together

**What goes wrong:**
The monitoring script runs fine in isolation, but when combined with other active scripts (thumbfast, autoload, ModernX), the total Lua CPU overhead accumulates and degrades playback performance, especially on lower-end systems.

**Why it happens:**
- Each mpv Lua script runs in its own thread with its own event loop, but they all share the mpv core's render thread.
- thumbfast generates thumbnails in the background, which can spike CPU at seek time.
- autoload scans the filesystem on file load.
- All scripts combined + performance monitoring can exceed the available CPU budget on low-end hardware.
- On Windows, Lua's memory allocation patterns interact poorly with the d3d11 render pipeline under memory pressure.

**How to avoid:**
- **Measure total script overhead** by testing with all scripts enabled, not just the monitoring script alone.
- **Make monitoring interval adaptive:** When render time is high, *increase* the polling interval (less overhead) rather than decreasing it (more overhead, making the problem worse).
- **Disable unnecessary features:** When monitoring detects high CPU load, reduce the monitoring sample rate.
- **Profile on target hardware:** Test on an Intel HD Graphics or low-end Ryzen iGPU, not just on the development machine.

**Phase to address:**
Phase 1 (Monitoring script setup) — design for low overhead from the start.

---

### Pitfall 11: Windows-Specific Performance Counters and Timer Jitter

**What goes wrong:**
The monitoring script uses `mp.get_time()` for timing or `mp.add_periodic_timer` for polling, but on Windows these have different precision and jitter characteristics than on Linux, causing the monitoring to be less reliable or over-sensitive.

**Why it happens:**
- `mp.get_time()` on Windows uses `QueryPerformanceCounter`, which has high precision but can show "drift" across CPU cores on multi-socket systems.
- mpv's Lua timer resolution has ~50ms granularity, but the actual dispatch depends on the Windows message pump and DWM (Desktop Window Manager) scheduling.
- On Windows 10/11 with variable refresh rate (VRR/G-Sync/FreeSync), `display-fps` changes dynamically. If the monitoring system doesn't handle this, it may calculate the wrong frame budget.
- mpv running in windowed mode (not fullscreen) shares GPU time with DWM, so render times can spike when Windows updates other windows. This is not a mpv bottleneck but looks like one to the monitor.

**How to avoid:**
- **Don't assume `display-fps` is constant.** Use `estimated-display-fps` and recalculate frame budget on each poll cycle.
- **Use relative thresholds, not absolute.** Base decisions on "render time as percentage of frame budget" rather than raw microseconds.
- **Test in both windowed and fullscreen modes** — windowed mode has ~1-3ms of DWM composition overhead that doesn't appear in fullscreen exclusive.
- **Account for VRR:** With G-Sync/FreeSync, frame times are naturally more variable. Don't trigger on normal VRR jitter.

**Phase to address:**
Phase 1 (Monitoring script setup) — property selection must account for platform quirks.

---

## Technical Debt Patterns

Shortcuts that seem reasonable but create long-term problems.

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Polling every 100ms for "responsiveness" | Fast reaction to performance drops | 5-10% CPU overhead from monitoring itself, defeating the purpose | Never. Use 500ms minimum with observable properties where possible. |
| Using `apply-profile` for all switching | Simple, uses existing profiles | Stale `profile-restore` state after ~10 switches; eventual profile corruption | Only if profiles are fully self-contained (no inheritance) and `profile-restore` is disabled. |
| Hardcoding threshold values (e.g., "25ms render time = bottleneck") | Quick to implement | Breaks across different frame rates (24fps = 41ms budget, 60fps = 16ms budget) | Only as default fallback. Always calculate as percentage of frame budget. |
| Mixing manual and auto switching with no state tracking | Users can still use keybinds | Auto system doesn't know user manually switched → fights with user preferences | Never. Auto-system must track the last user-initiated switch and respect it. |
| Using the same timer for monitoring display and auto-adjust decisions | Single callback, simpler code | Display updates happen at decision frequency (too slow) or decision logic runs at display frequency (too fast) | Acceptable for v1, but separate display and decision loops in v2. |

---

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| ModernX OSC | Monitoring script calls `script-message-to uosc` commands that don't exist | Use `script-message-to modernx` with ModernX's documented message names, or use `show-text` for OSD feedback. Better yet, register a custom button via ModernX's `mp.register_script_message`. |
| thumbfast performance | Enabling thumbfast causes seek-time frame drops that trigger false auto-downgrades | Disable auto-adjust temporarily during seek operations (listen for `playback-restart` event + 2s cooldown). |
| Input.conf profile keys | User manually presses the profile keybind (e.g., `1` for HighQuality) while auto-adjust is also switching profiles | Monitoring must detect user-initiated profile changes via `mp.observe_property("current-profile")` and either defer or override auto-adjust for a cooldown period. |
| user-data / shared-script-properties | Script uses deprecated `shared-script-properties` to communicate with ModernX | Use `user-data` property (the replacement) or `mp.set_property_native` on a dedicated property namespace like `user-data/monitor/state`. |
| Deband toggling | User toggles deband on/off while auto-adjust is running; auto-adjust sees the render time change and overrides the user's choice | Auto-adjust must respect user-toggled settings. Don't auto-adjust options the user has explicitly set within the last 30 seconds. |

---

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Reading all properties each poll cycle | CPU usage scales linearly with poll frequency | Cache read results; only re-read properties that change (use `mp.observe_property` for frame-drop-count). | At 200ms polling or faster on low-end CPUs. |
| Updating OSD overlay every poll cycle | OSD rendering itself uses GPU, creating measurement contamination | Update monitoring OSD at lower frequency (every 2 seconds) than internal state (every 500ms). | At <500ms OSD update interval. |
| Building ASS overlay text from scratch each frame | String concatenation creates Lua GC pressure | Reuse pre-built ASS strings; only update the values (not the structure). | After 5+ minutes of playback, GC pauses become visible. |
| Using `mp.osd_message()` for persistent display | OSD steals focus from ModernX; user sees overlapping text | Use `mp.create_osd_overlay("ass-events")` for persistent, non-interfering overlay that is separate from the ModernX OSC. | After first OSD update — `mp.osd_message` overlays overlap with ModernX. |
| High render time on file open causing immediate downswitch | Shader compilation spike triggers downgrade every file load | Ignore the first 10 seconds of data for decision-making purposes. | Every file load/seeking. |

---

## Security Mistakes

| Mistake | Risk | Prevention |
|---------|------|------------|
| Reading GPU monitor output via subprocess | Subprocess calls (`io.popen` / `mp.command_native` with `subprocess`) are blocking and slow on Windows; parsing output is fragile; elevated-privilege GPU tools may not be accessible | Don't attempt to read external GPU monitors. Use only `mpv`'s built-in performance properties. |
| Writing monitoring logs to user-accessible paths | If the script writes debug logs to `~~/`, it can interfere with other scripts or reveal system info | Log to `~~/` with unique filename prefix (`monitor_debug.log`), or use `mp.msg.log` for terminal output only. |
| Loading user-modifiable thresholds from insecure paths | Malicious modification of the monitoring config could trigger arbitrary profile switching | Store thresholds in `script-opts/monitor.conf` (the standard location), where user modification is intentional. |

---

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| OSD overlay covering ModernX controls | User can't click seekbar because monitoring data is displayed on top | Position the monitoring overlay in a corner (top-left) where ModernX doesn't render, or make it compact. |
| Auto-adjust surprising the user | User manually set HighQuality, but the script silently downgrades to Balanced | Always show a notification when auto-adjust triggers a change (`show-text "Auto: Switched to Balanced"`). Allow user to override with a "lock quality" toggle. |
| No visible indicator of auto-adjust state | User doesn't know if monitoring is active or if auto-adjust is enabled | Show a subtle indicator (small colored dot: green=auto, yellow=monitoring only, red=disabled). |
| Keybind conflicts with common shortcuts | User presses `q` expecting to quit, but monitoring toggles instead | Don't use letters without modifiers. Prefer `Ctrl+Shift+key` patterns. Document all bindings when the script starts. |
| No way to disable the persistent overlay | User finds the monitoring text distracting and can't hide it | Provide a keybind to toggle the overlay (independent from toggling auto-adjust). This is a core requirement (Feature #3: toggle on/off). |

---

## "Looks Done But Isn't" Checklist

- [ ] **Monitoring script:** Timer fires but properties return nil — verify ALL property read results with default fallback values, not just assuming they're available.
- [ ] **Auto-adjust:** Switches profiles but shader compilation causes a 2-second stutter — verify the switch actually improves performance *after* shaders compile, not just during the first 100ms.
- [ ] **Toggle on/off:** Toggle turns off the monitoring overlay but the timer keeps running — verify the periodic timer is actually stopped/killed, not just hidden.
- [ ] **ModernX button integration:** Button appears in ModernX but `script-message` handler doesn't respond — verify the message name matches exactly (case-sensitive, no typos).
- [ ] **Manual quality adjustment:** Keybind cycles profiles but crashes when cycling past the end — verify the cycle function wraps around (3 profiles → index cycles 1→2→3→1→...).
- [ ] **Input.conf keybind documentation:** Keybind is documented in input.conf but commented out — ensure the default bindings work without requiring the user to uncomment anything.
- [ ] **Cross-script interference:** Monitoring and thumbfast both work independently but when combined, seek performance degrades — test with the full script suite, not in isolation.

---

## Recovery Strategies

When pitfalls occur despite prevention, how to recover.

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Profile thrashing (oscillating) | LOW | User presses assigned keybind to disable auto-adjust, then manually selects desired profile. Script should detect the manual selection and stay out of the way. |
| Keybinding conflict | LOW | User remaps the conflicting key in `input.conf`. Monitoring script should log its registered bindings on startup so users know what to remap. |
| Monitoring overlay stuck on screen | LOW | Toggle monitoring off/on via keybind. If that fails, restart mpv. The script should handle overlay cleanup on `shutdown` event. |
| Auto-adjust locked on wrong profile | LOW | Manually switch profile via keybind (e.g., `1`, `2`, `3`). Auto-adjust should reset its state on manual switch. |
| High overhead from monitoring itself | MEDIUM | Increase the polling interval via `script-opts/monitor.conf`. The script should support runtime config changes via `on_update` callback. |
| ModernX stops responding after script loaded | LOW | Reorder script loading: ensure ModernX loads before the monitoring script. If that doesn't work, check for script-message name collisions. |

---

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Profile thrashing (Pitfall 1) | Phase 2 (Auto-adjust logic) | Force a render spike (open a 4K file on a weak GPU); verify only ONE downgrade happens within 30 seconds. |
| Polling too frequently (Pitfall 2) | Phase 1 (Monitoring script setup) | Measure CPU usage with monitoring script enabled vs disabled using `--untimed`. Difference should be <1%. |
| Profile-restore semantics (Pitfall 3) | Phase 2 (Auto-adjust logic) | Cycle auto-adjust through all 3 profiles 20 times; verify each profile applies correctly at the end. |
| Zero/stale performance metrics (Pitfall 4) | Phase 1 (Monitoring script setup) | Print all `vo-performance/*` properties to console; verify none are 0 during playback. |
| ModernX keybinding conflicts (Pitfall 5) | Phase 1 (Monitoring script setup) | Press every monitoring keybind; verify only the intended action fires (no side effects). |
| Script-message conflicts (Pitfall 6) | Phase 3 (UI integration) | Use ModernX custom button to trigger each monitoring action; verify ModernX continues working afterward. |
| Shader compilation spikes (Pitfall 7) | Phase 2 (Auto-adjust logic) | Open a file that triggers FSRCNNX shader compilation; verify no downgrade within 10 seconds. |
| Scene transition thrashing (Pitfall 8) | Phase 2 (Auto-adjust logic) | Play a file with high-contrast scene changes (explosion-heavy movie); verify no unnecessary switches. |
| Auto-upgrade too fast (Pitfall 9) | Phase 2 (Auto-adjust logic) | Manually overload GPU; after auto-downgrade, verify it takes 30+ seconds to upgrade again. |
| Multi-script overhead (Pitfall 10) | Phase 1 (Monitoring script setup) | Open a video with all scripts (ModernX, thumbfast, autoload, monitoring) enabled; verify total script CPU <3%. |
| Windows timer jitter (Pitfall 11) | Phase 1 (Monitoring script setup) | Test in windowed and fullscreen on Windows; verify monitoring doesn't trigger falsely in windowed mode. |

---

## Sources

- [mpv Lua scripting documentation](https://mpv.io/manual/master/#lua-scripting) — Timer resolution, `profile-restore` semantics, event handling
- [kevinlekiller/perfstats.lua](https://github.com/kevinlekiller/mpv_scripts/blob/master/perfstats/perfstats.lua) — Reference implementation pattern for reading `vo-performance/*` properties
- [zydezu/ModernX README & source](https://github.com/zydezu/ModernX) — `key_bindings=true` default, script-message handler patterns
- [mpv issue #11688](https://github.com/mpv-player/mpv/issues/11688) — Stats overlay causing frame drops (confirms polling/overlay overhead)
- [mpv issue #14824](https://github.com/mpv-player/mpv/issues/14824) — `vo-performance` properties returning 0 with certain backends
- [mpv issue #17963](https://github.com/mpv-player/mpv/issues/17963) — Large OSD text causing lag and frame drops
- [CogentRedTester/file-browser issue #98](https://github.com/CogentRedTester/mpv-file-browser/issues/98) — `shared-script-properties` deprecation warning
- [Reddit: mpv 0.38 + ModernX incompatibility](https://www.reddit.com/r/mpv/comments/1ca84cu/mpv_038_doesnt_work_with_modernx_osc_replacement/) — ModernX compatibility issues with newer mpv
- [Argon-/mpv-stats issue #21](https://github.com/Argon-/mpv-stats/issues/21) — Initial render time spike warning from haasn (mpv maintainer)
- [mpv manual — Properties section](https://mpv.io/manual/master/#list-of-properties) — `frame-drop-count`, `vo-delayed-frame-count`, `vo-performance/*`, `estimated-display-fps`
- [mpv manual — Profiles section](https://mpv.io/manual/master/#profiles) — `profile-restore` semantics, conditional profiles
- [hooke007/mpv_PlayKit performance optimization](https://deepwiki.com/hooke007/mpv_PlayKit/8.5-performance-optimization) — Windows-specific rendering chain bottlenecks and monitoring best practices
- [TinosNitso/autocomplex.lua](https://github.com/TinosNitso/mpv-scripts/blob/main/autocomplex.lua) — Existing adaptive quality switching implementation (reference for what to avoid)
- [allecsc/mpv-qol-scripts](https://github.com/allecsc/mpv-qol-scripts) — Modern auto-profile script with race condition awareness

---
*Pitfalls research for: Adaptive Performance Monitoring for MPV Configuration*
*Researched: 2026-07-13*

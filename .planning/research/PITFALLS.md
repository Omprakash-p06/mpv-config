# Pitfalls Research

**Domain:** MPV Player Configuration
**Researched:** 2026-07-12
**Confidence:** HIGH

## Critical Pitfalls

### Pitfall 1: Hardware Decoding (Copy vs Native)

**What goes wrong:**
Using native hardware decoding (`hwdec=d3d11va`) can cause shader integration to fail or render black screens because shaders cannot access raw frame buffers in GPU memory without copies.

**Why it happens:**
Native hardware decoding directly outputs frames to the screen display buffer bypassing the post-processing filter chain.

**How to avoid:**
Use copy-back hardware decoding (`hwdec=d3d11va-copy`) which copies frames back to system memory so shaders can manipulate them, or use the newer, optimized `hwdec=auto-safe` with `vo=gpu-next`.

**Warning signs:**
Shaders loaded but no visual difference observed, or errors logged in console output.

**Phase to address:**
Phase 1 (Core configuration setup).

---

### Pitfall 2: High GPU Overhead and Frame Drops

**What goes wrong:**
Applying FSRCNNX or high-iteration shaders on weak or battery-saving GPUs causes rendering time to exceed frame budgets (e.g., >33.3ms for 30fps), leading to stuttering, audio desync, and massive frame drops.

**Why it happens:**
Developers test configs on high-end desktop GPUs and assume they work everywhere.

**How to avoid:**
Configure performance profiles (HighQuality, Balanced, Fast) and assign easy hotkeys to cycle through them.

**Warning signs:**
Frame drop counter climbing in mpv stats overlay (toggle with `I` key).

**Phase to address:**
Phase 2 (Shader profiling).

---

### Pitfall 3: UI Script Collisions

**What goes wrong:**
Loading both ModernX OSC and default OSC simultaneously causes overlapping UI elements, visual clutter, and button conflicts.

**Why it happens:**
Developers forget to disable the built-in player OSC when loading custom Lua OSC scripts.

**How to avoid:**
Add `osc=no` and `border=no` in `mpv.conf` explicitly to disable the default OSC overlay and window borders before launching ModernX.

**Warning signs:**
Two seekbars or sets of playback buttons rendering on top of each other.

**Phase to address:**
Phase 1 (UI Setup).

---

## Technical Debt Patterns

Shortcuts that seem reasonable but create long-term problems.

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Copying shaders directly to mpv root | Fast test setup | Messy root folder, path references get cluttered | Never. Shaders should always live in a dedicated `shaders/` directory. |
| Hardcoding display target peak | Fast HDR-to-SDR tonemapping setup | Broken colors when changing monitors or screens | Acceptable for private configs, but should use dynamic or relative hints for sharing. |

## Integration Gotchas

Common mistakes when connecting to external services.

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| thumbfast | Loading thumbfast manually with another OSC | Verify ModernX scripts automatically bootstrap or support thumbfast and only copy `thumbfast.lua` into scripts folder. |
| Font loading | Forgetting to download fonts to `fonts/` folder | Ensure Material Icons font is packaged with the config so the OSC works out-of-the-box. |

## Performance Traps

Patterns that work at small scale but fail as usage grows.

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Heavy debanding | High GPU usage on 4K content | Disable debanding by default, toggle only when color banding is visible. | Breaks on 4K @ 60fps files on mid-range GPUs. |

## Security Mistakes

Domain-specific security issues beyond general web security.

| Mistake | Risk | Prevention |
|---------|------|------------|
| Loading untrusted lua scripts | Remote code execution or keylogging | Only download scripts from verified developers (cyl0, zydezu, po5) and audit scripts before use. |

## UX Pitfalls

Common user experience mistakes in this domain.

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Hidden controls | User cannot find toggle buttons or info overlay | Provide a quick-start guide or keybind map in README.md. |

## "Looks Done But Isn't" Checklist

Things that appear complete but are missing critical pieces.

- [ ] **ModernX UI:** Often missing custom icons — verify `Material-Design-Iconic-Font.ttf` is placed in `fonts/`.
- [ ] **Shaders:** Look loaded but don't apply — check if `vo=gpu-next` is active and `hwdec` copy mode is correct.
- [ ] **Audio Downmixing:** Dialogue is too quiet in films — test with 5.1/7.1 content and verify downmixing filter toggles.

## Recovery Strategies

When pitfalls occur despite prevention, how to recover.

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Extreme Stuttering | LOW | Press keybind to switch back to `Fast` profile; check console for shader compile errors. |

## Pitfall-to-Phase Mapping

How roadmap phases should address these pitfalls.

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Native hwdec shader failure | Phase 1 | Load video, check shader list (`stderr`), verify shaders modify output. |
| Default OSC duplicate | Phase 1 | Open video and confirm only ModernX UI is visible. |
| GPU Stuttering | Phase 2 | Open stats overlay (`I` key) and check rendering times for each quality profile. |

## Sources

- [mpv Github issues for gpu-next + hwdec](https://github.com/mpv-player/mpv/issues)
- [ModernX bug reports on zydezu/ModernX](https://github.com/zydezu/ModernX/issues)

---
*Pitfalls research for: MPV Player Configuration*
*Researched: 2026-07-12*

# Phase 1: Core Configuration and ModernX UI - Research

**Researched:** 2026-07-12
**Domain:** mpv player configuration, ModernX OSC, basic playback preferences.
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

No user constraints - all decisions at Claude's discretion.
</user_constraints>

<research_summary>
## Summary

This phase lays the foundation of our premium mpv environment. We aim to configure the core player settings in `mpv.conf` (such as hardware acceleration, cache sizes, window size, and subtitle styling) and replace the default player interface with the Netflix-like ModernX OSC.

The standard approach is to use the `zydezu/ModernX` fork, which is the most active and updated version of the ModernX controller. We must disable the default OSC (`osc=no` and `border=no`) and place the `modernx.lua` file inside the player's `scripts/` folder, and the required iconic fonts in the `fonts/` folder. For hardware decoding, we will configure copy-back mode (`hwdec=d3d11va-copy` or `auto-safe` with `vo=gpu-next`) to ensure compatibility with custom shaders in Phase 2.

**Primary recommendation:** Initialize modular config files (`mpv.conf`, `input.conf`, `profiles.conf`) in the root, disable default OSC/border, copy ModernX UI script to `scripts/`, and place `Material-Design-Iconic-Font.ttf` in `fonts/` so it is loaded locally.
</research_summary>

<standard_stack>
## Standard Stack

The established libraries/tools for this domain:

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| mpv player | v0.38+ | Media player engine | Standard, highly efficient open-source player. |
| ModernX OSC | zydezu/ModernX | Netflix-style user interface | Beautiful, highly responsive, minimalist player control overlay. |
| Material Design Iconic Font | v2.2.0 | Icon rendering in OSC | Required by ModernX to display playback and setting icons. |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| autoload.lua | Latest | Auto-playlist adjacent files | Standard quality-of-life script to automatically play the next video in a folder. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| ModernX | uosc | uosc is highly customizable but does not have a default Netflix-like layout. ModernX matches the user's specific visual preference out-of-the-box. |

**Installation:**
No package manager is used. Files must be placed in:
- `~~/scripts/modernx.lua`
- `~~/fonts/Material-Design-Iconic-Font.ttf`
- `~~/scripts/autoload.lua`
</standard_stack>

<architecture_patterns>
## Architecture Patterns

### Recommended Project Structure
```
.
├── mpv.conf                  # Core configuration
├── input.conf                # User hotkeys and profile triggers
├── profiles.conf             # Profile configurations (HighQuality, Balanced, Fast)
├── fonts/                    # Local fonts folder
│   └── Material-Design-Iconic-Font.ttf
└── scripts/                  # Extensions and OSC
    ├── modernx.lua
    └── autoload.lua
```

### Pattern 1: Disabling Built-in OSC
**What:** Turn off the standard controller and window borders.
**When to use:** Required when utilizing custom UI overlays (ModernX, uosc, etc.) to prevent duplicate controls.
**Example:**
```text
# mpv.conf
osc=no
border=no
```

### Pattern 2: Local Font Loading
**What:** mpv automatically scans a subfolder named `fonts/` inside the config folder and loads fonts locally.
**When to use:** Always. Avoids requiring the user to install custom fonts system-wide.

### Anti-Patterns to Avoid
- **Leaving default OSC active:** Causes overlaps and breaks player interaction.
- **Native hwdec (Direct3D11va) with custom shaders:** Prevents shaders from accessing the video frames. Use `hwdec=d3d11va-copy` or `auto-safe` instead.
</architecture_patterns>

<dont_hand_roll>
## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Custom player controls overlay | Canvas/OSD-based Lua rendering script | ModernX OSC | Overwhelming UI coordinate calculations, drag-and-drop seek logic, and slider layouts are already perfected in ModernX. |
| Playlist loading | Custom next-file auto loader | `autoload.lua` | Auto-loading handles edge cases like numerical order sorting, skipping non-video files, and folder boundaries. |
</dont_hand_roll>

<common_pitfalls>
## Common Pitfalls

### Pitfall 1: Missing Font Files
**What goes wrong:** ModernX controls render as blank rectangles or weird character glyphs.
**Why it happens:** The required font file (`Material-Design-Iconic-Font.ttf`) is missing from the `fonts/` folder.
**How to avoid:** Explicitly copy the font file to `~~/fonts/` during setup.
**Warning signs:** Checkboxes, play/pause buttons, and gear icons display as rectangles.

### Pitfall 2: Window Border and Drag-and-Drop
**What goes wrong:** Drag-and-drop or window resizing doesn't work after disabling window borders.
**Why it happens:** Some OSC scripts don't handle mouse drag areas correctly when `border=no` is active.
**How to avoid:** ModernX has built-in window drag support. Ensure `modernx.conf` (or default scripts) supports window dragging.
</common_pitfalls>

<code_examples>
## Code Examples

### Basic mpv.conf for Phase 1
```text
# General Playback Settings
vo=gpu-next
gpu-api=d3d11
hwdec=auto-safe

# UI Disabling for ModernX
osc=no
border=no

# Behavior
keep-open=yes
save-position-on-quit=yes
autofit=75%x75%
```

### input.conf basic bindings
```text
# Volume and Seeks
WHEEL_UP      add volume 2
WHEEL_DOWN    add volume -2
UP            add volume 2
DOWN          add volume -2
RIGHT         seek 5
LEFT          seek -5
SPACE         cycle pause
```
</code_examples>

<sota_updates>
## State of the Art (2024-2025)

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `vo=gpu` | `vo=gpu-next` | 2023+ | `gpu-next` handles Dolby Vision profile 5, improves HDR-to-SDR tonemapping, and supports advanced shader pipelines using libplacebo. |
| System fonts | Local `fonts/` folder | v0.33+ | Prevents requiring administrative rights to install fonts on the OS. |
</sota_updates>

<open_questions>
## Open Questions

1. **Which version of ModernX is best?**
   - What we know: `zydezu/ModernX` is the most active and updated fork.
   - What's unclear: If there are any performance regressions on low-end machines.
   - Recommendation: Use `zydezu/ModernX` as it has the best performance settings and layout support.
</open_questions>

<sources>
## Sources

### Primary (HIGH confidence)
- [zydezu/ModernX repo](https://github.com/zydezu/ModernX) — Official instructions.
- [mpv Manual](https://mpv.io/manual/master/) — Config parameters verification.
- [mpv-player/scripts/autoload.lua](https://github.com/mpv-player/mpv/blob/master/TOOLS/lua/autoload.lua) — Autoload script.

### Secondary (MEDIUM confidence)
- Zabooby and tuilakhanh configs — basic `mpv.conf` templates.
</sources>

<metadata>
## Metadata

**Research scope:**
- Core technology: mpv core, Lua scripts
- Ecosystem: ModernX OSC, autoload
- Patterns: border=no, local font loading, copy-back hwdec
- Pitfalls: Missing fonts, native hwdec shader blocks

**Confidence breakdown:**
- Standard stack: HIGH — all tools are industry standards for mpv users.
- Architecture: HIGH — follows standard mpv directory layouts.
- Pitfalls: HIGH — well-documented user interface issues.
- Code examples: HIGH — extracted directly from manuals.

**Research date:** 2026-07-12
**Valid until:** 2026-08-12
</metadata>

---

*Phase: 01-core-configuration-and-modernx-ui*
*Research completed: 2026-07-12*
*Ready for planning: yes*

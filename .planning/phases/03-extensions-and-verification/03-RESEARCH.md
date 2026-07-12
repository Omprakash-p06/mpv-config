# Phase 3: Extensions and Verification - Research

**Researched:** 2026-07-12
**Domain:** mpv plugins (thumbfast), player validation.
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

No user constraints - all decisions at Claude's discretion.
</user_constraints>

<research_summary>
## Summary

This phase covers installing `thumbfast` (a high-performance, hover seekbar thumbnail generator script) to complete the premium Netflix-like video browsing interface, and running validation procedures to ensure that the entire configuration functions smoothly.

**Primary recommendation:** Copy `thumbfast.lua` into `scripts/` and `thumbfast.conf` into `script-opts/` from the cloned external configurations. Run manual checks on a video file to confirm seekbar previews, shader compilation, and downmixing are performing flawlessly.
</research_summary>

<standard_stack>
## Standard Stack

### thumbfast Plugin
- `scripts/thumbfast.lua`: The main background worker that spawns sub-processes of mpv to generate thumbnails dynamically during seekbar hover.
- `script-opts/thumbfast.conf`: The configuration options for thumbfast (e.g. setting thumbnail size, socket name, hardware decoding options, etc.).

**Installation:**
Place:
- `~~/scripts/thumbfast.lua`
- `~~/script-opts/thumbfast.conf`
</standard_stack>

<architecture_patterns>
## Architecture Patterns

### Recommended Project Structure
```
.
├── script-opts/
│   └── thumbfast.conf
└── scripts/
    └── thumbfast.lua
```

### ModernX + thumbfast Integration
ModernX OSC has built-in integration support for `thumbfast`. When ModernX initializes, it check if `thumbfast` script is running and automatically renders the generated thumbnail frame above the timeline seekbar on hover. No special wiring code is needed.
</architecture_patterns>

<dont_hand_roll>
## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Hover Seekbar Previews | Custom frame extraction | `thumbfast` | thumbfast handles asynchronous background process management, caching, and GPU/CPU decoding pipelines efficiently. |
</dont_hand_roll>

<common_pitfalls>
## Common Pitfalls

### Pitfall 1: Black/stuck thumbnails
**What goes wrong:** Seekbar previews show blank black squares or fail to update when scrubbing rapidly.
**Why it happens:** Hardware decoding conflicts or slow thumbnail extraction.
**How to avoid:** Configure `thumbfast.conf` with `hwdec=yes` (matches system rendering hardware decoding) or `direct_io=no` if pipeline stall issues occur.
</common_pitfalls>

<sources>
## Sources

### Primary (HIGH confidence)
- Zabooby scripts: `external_configs/Zabooby/portable_config/scripts/thumbfast.lua`
- tuilakhanh script-opts: `external_configs/tuilakhanh/script-opts/thumbfast.conf`
</sources>

<metadata>
## Metadata

**Research scope:**
- Core technology: mpv extensions
- Ecosystem: thumbfast
- Patterns: ModernX timeline hover integration

**Research date:** 2026-07-12
**Valid until:** 2026-08-12
</metadata>

---

*Phase: 03-extensions-and-verification*
*Research completed: 2026-07-12*
*Ready for planning: yes*

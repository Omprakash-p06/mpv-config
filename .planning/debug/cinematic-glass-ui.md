# Debug: cinematic-glass-ui

## Status: RESOLVED (commit 8c06fa9)

## Root Cause Analysis

**Issue**: Player UI looks broken — controls are invisible/hard to find, no seekbar visible, wrong layout

### Symptoms Identified from Screenshots

1. **Screenshot 1 (paused)**: 
   - macOS colored dot buttons on top-left ✓ 
   - Title shown top-right ✓ 
   - BUT: Tiny white fragments at bottom corners (progress dots) — seekbar is completely invisible
   - Center shows: Small white triangle fragment + gray blob in middle of video — this is from our broken PauseIndicator where the play_arrow center was shifted by +0.05 offset making it misaligned

2. **Screenshot 2 (hover)**:
   - Controls row visible at very bottom: `< fileIcon volIcon gear >` 
   - Only 5 icons visible, no subtitles label working
   - Bottom timeline: tiny dots at far left and far right — the progress bar line has **zero opacity** due to `opacity=timeline=0.0`

### Root Cause

**Bug 1: `opacity=timeline=0.0` kills everything**
- Setting `timeline=0.0` makes the ENTIRE timeline background transparent, but the progress fill (position) has `opacity=position=1` by default
- However the progress track itself is invisible, making only two small anti-alias edge pixels visible

**Bug 2: Controls config uses non-existent/wrong shorthand**
- `cycle:volume_up:mute:no/yes=volume_off!` — this creates a volume cycle button but `volume_up` and `volume_off` may not be valid icon names in this build
- `command:settings:script-binding quality_menu/video_formats_toggle?Quality` — the `settings` icon shows as a gear but quality_menu binding may not be loading

**Bug 3: PauseIndicator center play arrow offset**
- `cx + circle_size * 0.05` shifts the play icon right inside the circle, making it look misaligned

**Bug 4: Design philosophy mismatch**
- User wants: Windows-style — □ ✕ controls on the RIGHT, not macOS circles on left
- User wants: Large centered play circle (70px diameter) flanked by prev/next
- User wants: Progress bar BELOW center controls area (not at screen edge)
- User wants: Subtitle (CC) + Volume + Settings in a bottom utility row

### Fix Plan

1. **Revert `opacity=timeline=0.0`** → Set to `opacity=controls=0,timeline=0.9`
2. **Fix `progress=always`** with `progress_size=4` and `progress_line_width=4` for visible thin bar
3. **Redesign controls** = `space,prev,play-pause,next,space` with `controls_size=52`
4. **Move subtitles + mute + settings to separate bottom utility elements** using uosc's built-in layout
5. **Revert TopBar** to standard Windows-style thin buttons on the right
6. **Fix PauseIndicator** - remove the center overlay entirely (use static mode), rely on the play-pause control button in Controls row
7. **Set `pause_indicator=static`** so it shows permanently while paused, not just flash
8. **Set `top_bar_controls=right`** for Windows — □ ✕ style

## Resolution

→ FIXING NOW

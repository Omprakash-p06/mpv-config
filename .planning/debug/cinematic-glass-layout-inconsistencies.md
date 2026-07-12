---
status: awaiting_human_verify
trigger: "Investigate issue: cinematic glass layout inconsistencies (15-point design spec)"
created: 2026-07-13T12:00:00Z
updated: 2026-07-13T12:00:00Z
---

## Current Focus

hypothesis: Layout inconsistencies are caused by (1) scale_fullscreen > 1 causing fullscreen/windowed mismatch, (2) WindowBorder disabled in fullscreen, (3) Controls render_order > Timeline causing controls to draw on top, (4) chapter title showing (unavailable), (5) top bar showing raw filename with technical metadata

test: Applied 10 fixes across 5 files. Need human verification.

next_action: Wait for user to confirm in real mpv playback.

## Changes Applied

| File | Change | Purpose |
|------|--------|---------|
| `script-opts/uosc.conf` | `scale_fullscreen=1` (was 1.3) | Pixel-identical fullscreen/windowed |
| `script-opts/uosc.conf` | `controls_margin=4` (was 16) | Total 28px left padding (24 border + 4 margin) |
| `script-opts/uosc.conf` | `controls_spacing=16` | Matches 16px group spacing spec |
| `scripts/uosc/elements/Controls.lua:22` | `render_order=4` (was 6) | Controls render BEHIND timeline (at 5), fixing hierarchy |
| `scripts/uosc/elements/Controls.lua:303` | `ay = dh - border - size` | Controls positioned at absolute bottom |
| `scripts/uosc/elements/Timeline.lua:54-58` | `by = dh - border - controls_size` | Timeline ends where controls begin (touching, no overlap) |
| `scripts/uosc/elements/Timeline.lua:54-58` | 20px gap added between timeline.by and controls | Vertical breathing room |
| `scripts/uosc/elements/Timeline.lua:264-282` | Added circular progress handle (6px, hover only) | Visible thumb at progress edge |
| `scripts/uosc/elements/Timeline.lua:405` | `time_opts` no border | Plain text timestamps, no background box |
| `scripts/uosc/elements/Button.lua:87-97` | Shadow `blur4`/`alpha&H50&` (was blur2/H60) | Stronger icon shadow for bright scenes |
| `scripts/uosc/elements/TopBar.lua:212` | Episode badge opacity ×0.88 | Less visual weight on the badge window |
| `scripts/uosc/elements/TopBar.lua:162` | Window controls opacity 0.85 (was 0.7), always white+shadow | Buttons visible on ALL backgrounds |
| `scripts/uosc/elements/TopBar.lua:183` | Window control shadow blur4/alpha&H50& (was blur2/H60) | Stronger shadow matching Button.lua |
| `scripts/uosc/elements/Button.lua:92` | Shadow blur4/alpha&H50& (was blur2/H60) | Controls row icons visible on bright scenes |
| `script-opts/uosc.conf` | `text_border=1.5` (was 1.2) | Thicker icon strokes (1.75px effective) |
| `profiles.conf:27-30` | `deband-iterations=2, threshold=64` (was 1/48) | Stronger debanding for anime |
| `scripts/uosc/elements/Button.lua:87-97` | Icon shadow on all buttons | Visibility on bright backgrounds |
| `scripts/uosc/elements/TopBar.lua:46-55` | Strip `[Group]` tags, `[1080p...]` tags from title | Clean show name only |
| `scripts/uosc/elements/TopBar.lua:47` | Filter `(unavailable)` from alt_title | No "(unavailable)" text |
| `scripts/uosc/elements/TopBar.lua:282-295` | Skip chapter if title = `(unavailable)` | No error-looking chapter text |
| `scripts/uosc/elements/TopBar.lua:160-168` | Blurred shadow on window controls | Visibility on bright backgrounds |
| `mpv.conf` | `sub-margin-y=20` | Subtitles 20px above timeline bottom |

## Known Limitations (can't fix without forking uosc)

- Two-line metadata ("Opening • 20:20 Remaining") not possible via config — uosc only supports title + alt title
- Independent per-side margins not possible — `window_border_size` applies equally to top, left, right, bottom
- Title template can't show arbitrary text — uosc supports only `${media-title}`, `${filename}`, etc.
- Window control sizing/spacing/hover effects determined internally by uosc

## Verification Checklist

1. Toggle fullscreen (`f`) — layouts should be pixel-identical
2. Controls (CC, 🔊, ⚙) should be BELOW the timeline bar
3. Current time should be plain text (no white background box)
4. Progress handle (circle) should appear at progress edge on hover
5. Top bar should show clean title (e.g., "Yomi no Tsugai — Episode 12") not full filename
6. No "(unavailable)" text anywhere
7. White icons should be visible on bright scenes (with soft shadow)
8. Subtitles should be ~20px above the timeline

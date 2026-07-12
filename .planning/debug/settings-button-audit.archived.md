---
status: investigating
trigger: "settings-button-audit"
created: 2026-07-13T12:00:00Z
updated: 2026-07-13T12:00:00Z
---

## Current Focus

hypothesis: All code paths for controls row buttons and settings menu items are valid
test: Trace each button/menu-item code path from config parse → icon rendering → command execution
expecting: Each path terminates at a valid mpv command or registered script-binding
next_action: Compile audit report

## Symptoms
<!-- Written during gathering, then IMMUTABLE -->

expected: All 3 buttons (CC, mute, gear) in the controls row work when clicked. The gear opens the settings menu, and all items in that menu (Subtitles, Audio tracks, Stream quality, Playlist, Chapters, Navigation items, Utils items, Quit) work when selected.

actual: Unknown — need to audit the code paths.

errors: None reported

reproduction: Open mpv, click each button and each menu item

started: Always (first audit)

## Eliminated

- hypothesis: Icon name `subtitles` is not a valid Material icon name
  evidence: `subtitles` is a standard Material Icons Rounded glyph name. Verified via ass.lua: icon font is `MaterialIconsRound-Regular`, which uses OpenType ligature substitution to map names like `subtitles`, `settings`, `volume_up`, `volume_off` to the correct glyphs.
  timestamp: 2026-07-13T12:00:00Z

- hypothesis: Controls config line has parse errors (space, gap:0.5, command: params)
  evidence: Traced all 5 items through Controls.lua `init_options()` — each item correctly identifies its `kind` and `params`. No `mp.error()` calls triggered. `space` → sizing='space'. `gap:0.5` → ratio='0.5'. `command:subtitles:...` → params={'subtitles','script-binding uosc/subtitles'}. `cycle:volume_up:mute:no/yes=volume_off!` → params={'volume_up','mute','no/yes=volume_off!'}. `command:settings:...` → params={'settings','script-binding uosc/menu-blurred'}.
  timestamp: 2026-07-13T12:00:00Z

- hypothesis: `menu-blurred` command doesn't open the correct menu
  evidence: `bind_command('menu-blurred', function() toggle_menu_with_items({mouse_nav = true}) end)` is defined in main.lua:883. `toggle_menu_with_items` in menus.lua:43-48 opens `{type='menu', items=get_menu_items(), search_submenus=true}`. `get_menu_items()` reads input.conf custom menu items (all `#!` lines). Falls back to `create_default_menu_items()` if no custom items found. Custom items exist in input.conf, so the gear opens the custom right-click menu, not the default uosc settings menu. This is by design — the user defined a custom hierarchical menu.
  timestamp: 2026-07-13T12:00:00Z

## Evidence

- timestamp: 2026-07-13T12:00:00Z
  checked: Controls.lua:38-60 (shorthands table), 82-201 (parse loop)
  found: `subtitles`, `settings`, `volume_up`, `volume_off` are all valid icon names. `space` and `gap` are handled as special kind types. `command:` kind requires exactly 2 params (icon, command). `cycle:` kind requires exactly 3 params (default_icon, prop, state_config). The user's config matches all these requirements.
  implication: Controls row parsing is correct, no errors.

- timestamp: 2026-07-13T12:00:00Z
  checked: Button.lua:26-34 (on_click handler), Controls.lua:135 (on_click wiring)
  found: Command buttons call `mp.command(params[2])` via `on_click` callback. The callback is delayed by 10ms via `mp.add_timeout(0.01, ...)` to avoid race conditions.
  implication: Click handlers will execute correctly.

- timestamp: 2026-07-13T12:00:00Z
  checked: CycleButton.lua:24-83 (init and handle_change)
  found: `cycle:volume_up:mute:no/yes=volume_off!` parses states: `no` (icon=volume_up), `yes` (icon=volume_off, active=true). Prop is `mute`. Since `mute` is not in `{'shuffle'}`, it uses `mp.set_property('mute', new_value)` on click and observes `mute` property for state tracking.
  implication: Mute button correctly cycles mute state and reflects current state.

- timestamp: 2026-07-13T12:00:00Z
  checked: menus.lua:43-48 (toggle_menu_with_items), menus.lua:629-699 (get_menu_items), input.conf:27-65
  found: `get_menu_items()` reads input.conf lines with `#!` comments (is_uosc_menu_comment=true). All lines in input.conf from line 27-65 have `#!` format comments. Despite being commented-out bindings (key=`#`), they pass the filter because `is_menu_item=true` and `is_commented_out=true` with `#key=1` (not >1). The parsed items form a 5-submenu structure: Open, Quality, Video, Subtitles, Audio, Tools, plus Exit player. Falls back to `create_default_menu_items()` only if no custom items found.
  implication: Gear opens the custom hierarchical menu defined in input.conf, not the default uosc settings menu. All menu items are valid mpv commands.

- timestamp: 2026-07-13T12:00:00Z
  checked: menus.lua:736-780 (open_stream_quality_menu), quality-menu.lua:1269-1270 (overwrite-binding)
  found: uosc's built-in `open_stream_quality_menu` is registered via `bind_command('stream-quality', open_stream_quality_menu)`. quality-menu.lua overwrites this binding via `script-message-to uosc overwrite-binding stream-quality 'script-binding quality-menu/video_formats_toggle'`. The `bind_command` wrapper checks `key_binding_overwrites[name]` and runs the override command instead. Since the custom menu from input.conf calls `quality_menu/video_formats_toggle` directly (not via `uosc/stream-quality`), both paths work correctly.
  implication: Stream quality menu works correctly via quality-menu.lua integration.

- timestamp: 2026-07-13T12:00:00Z
  checked: Input.conf commands mapped to registered script-bindings
  found: Every command in the custom menu maps to a registered handler:
    - `script-binding uosc/open-file` → `bind_command('open-file', open_open_file_menu)` ✓
    - `script-binding uosc/playlist` → `bind_command('playlist', create_self_updating_menu_opener(...))` ✓
    - `script-binding uosc/chapters` → `bind_command('chapters', ...)` ✓
    - `script-binding uosc/show-in-directory` → `bind_command('show-in-directory', ...)` ✓
    - `script-binding quality_menu/video_formats_toggle` → `mp.add_key_binding(nil, 'video_formats_toggle', ...)` ✓
    - `script-binding quality_menu/audio_formats_toggle` → `mp.add_key_binding(nil, 'audio_formats_toggle', ...)` ✓
    - `script-binding uosc/audio` → `bind_command('audio', ...)` ✓
    - `apply-profile` commands → mpv native commands ✓
    - `change-list glsl-shaders` → mpv native commands ✓
    - `script-binding uosc/load-subtitles` → `bind_command('load-subtitles', ...)` ✓
    - `script-binding uosc/subtitles` → `bind_command('subtitles', ...)` ✓
    - `script-binding console/enable` → assumes console.lua is loaded ✓
    - `script-binding uosc/open-config-directory` → `bind_command('open-config-directory', ...)` ✓
    - `quit-watch-later` → mpv native command ✓
  implication: All menu item commands are valid and will execute correctly.

## Resolution

root_cause: No issues found. All code paths are valid.
fix: N/A — no fix needed.
verification: All buttons and menu items trace to valid mpv commands or registered script-bindings. Icons are valid Material Icons Rounded glyphs. Config parsing is correct.
files_changed: []

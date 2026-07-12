# Coding Conventions

**Analysis Date:** 2026-07-13

## Overview

This codebase is an mpv media player configuration running on Windows. It contains two distinct coding cultures:

1. **Custom project scripts** (`scripts/quality-menu.lua`, `scripts/autoload.lua`) — procedural/functional Lua with inline local functions
2. **Upstream uosc package** (`scripts/uosc/`) — object-oriented Lua with Class-based inheritance, LuaLS annotations, and modular element architecture
3. **Configuration files** (`mpv.conf`, `profiles.conf`, `input.conf`, `script-opts/*.conf`) — flat key-value with `#` comments

---

## Naming Patterns

### Files

- **Lua scripts:** `snake_case.lua` — `autoload.lua`, `quality-menu.lua`, `thumbfast.lua`
- **uosc files:** `PascalCase.lua` for elements (`Element.lua`, `Timeline.lua`, `Controls.lua`, `Volume.lua`), `snake_case.lua` for lib utilities (`std.lua`, `utils.lua`, `buttons.lua`, `ass.lua`, `text.lua`, `intl.lua`, `char_conv.lua`, `menus.lua`)
- **Config files:** `snake_case.conf` — `uosc.conf`, `thumbfast.conf`, `quality-menu.conf`
- **Config root:** `kebab-case.conf` — `mpv.conf`, `input.conf`, `profiles.conf`

### Functions

**Custom scripts (quality-menu.lua, autoload.lua):**
- `snake_case` — `reload_resume()`, `get_url()`, `string_split()`, `strip_minus()`, `parse_predefined()`, `process_json()`, `download_formats()`, `menu_open()`, `menu_close()`, `toggle_menu()`
- Top-level functions assigned to variables for forward reference: `local menu_open; ... function menu_open() ... end`
- Private helpers defined as `local function` inside `do ... end` blocks or as nested locals

**uosc scripts:**
- Methods use `snake_case` — `Element:init()`, `Element:destroy()`, `Element:flash()`, `Timeline:update_dimensions()`, `Controls:init_options()`
- Private/local functions use `snake_case` — `trim()`, `split()`, `clamp()`, `ease_out_quart()`, `padnum()`, `sort_lua()`
- Event handlers use descriptive names like `handle_options()`, `callback()`

### Variables

**All Lua:**
- `snake_case` for locals: `local menu_open`, `local osd_timer`, `local current_url`
- `UPPER_CASE` for constants: `MAX_ENTRIES = 5000`, `MAX_DIR_STACK = 20`, `EXTENSIONS_VIDEO_DEFAULT`, `QUARTER_PI_SIN`
- Single-letter parameters in utility functions used sparingly

**uosc:**
- `self` for class instances
- Prefixed with underscore for internal state: `self._disposers`, `self._key_bindings`, `self._flash_out_timer`, `self._kill_tween`

### Types (uosc LuaLS annotations)

- `---@alias` for type aliases: `Format`, `Data`, `UIState`, `Point`, `Rect`, `Hitbox`, `ButtonData`, `ComplexBindingInfo`, `MenuData`
- `---@class` for class definitions: `Element`, `Timeline`, `Controls`, `CircularBuffer`
- `---@param`, `---@return`, `---@type` annotations throughout uosc code:

```lua
---@param option_string string
---@param option_name string
---@return Format[]
local function parse_predefined(option_string, option_name)
```

```lua
---@class Element : Class
local Element = class()

---@param id string
---@param props? ElementProps
function Element:init(id, props)
```

---

## Code Style

### Formatting

**No formatter detected.** No `.editorconfig`, `.prettierrc`, or `stylua.toml` exists.

**Observed styles:**

| Style | Custom scripts | uosc scripts |
|-------|---------------|--------------|
| Indentation | 4 spaces | Tabs |
| Line endings | Mixed | Mixed |
| Max line length | ~100 chars (variable) | ~120 chars (variable) |
| Spaces around operators | `a + b` (yes) | `a + b` (yes) |
| Spaces after commas | `func(a, b)` | `func(a, b)` |
| Spaces inside braces | `{a, b}` (no) | `{a, b}` (no) |

**quality-menu.lua** uses consistent 4-space indentation with spaces throughout.

**uosc** uses tab indentation consistently across all files.

### Linting

**No linter detected.** No `.luacheckrc`, `.eslintrc*`, or similar config files present.

LuaLS diagnostic suppression comments are used in quality-menu.lua:
```lua
---@diagnostic disable-next-line: param-type-mismatch
opts.columns_video = parse_columns(opts.columns_video)
```

---

## Import Organization

**Pattern: `require` at module top before any logic:**

```lua
local mp = require 'mp'
local utils = require 'mp.utils'
local msg = require 'mp.msg'
local assdraw = require 'mp.assdraw'
local opt = require('mp.options')
```

**uosc style (no `local` on certain requires):**
```lua
assdraw = require('mp.assdraw')
opt = require('mp.options')
utils = require('mp.utils')
msg = require('mp.msg')
```

**Order within uosc:**
1. Built-in mpv modules (`mp.assdraw`, `mp.options`, `mp.utils`, `mp.msg`)
2. Require `lib/std` first
3. Local lib modules (`lib/intl`, `lib/char_conv`)
4. Element modules (`elements/Element`, `elements/Button`, etc.)

**Path Aliases:**
- No path aliases used. Plain relative paths: `require('lib/std')`, `require('elements/Element')`

---

## Error Handling

### Lua Scripts

**Pattern: Guard clauses with early return:**
```lua
-- quality-menu.lua
local function get_url()
    local path = mp.get_property('path')
    if not path then return nil end
    -- ...
end

-- autoload.lua
local function find_and_add_entries()
    local aborted = mp.get_property_native("playback-abort")
    if aborted then
        msg.debug("stopping: playback aborted")
        return
    end
    -- ...
end
```

**Error logging uses `msg` module:**
```lua
msg.error('Error while parsing JSON: ' .. error)
msg.warn('It appears that your ytdl version is severely out of date.')
msg.verbose('found ytdl at: ' .. ytdl_mcd)
msg.info('fetching available formats...')
msg.trace("scanning: " .. path)
msg.debug("stopping: autoload disabled")
```

**User-facing errors via OSD:**
```lua
osd_message('fetching formats failed...', 2)
```

**`pcall` not used anywhere in custom code.** uosc uses `pcall(require, 'ffi')` in one location (`utils.lua` line 19).

**Nil-safe field access:**
```lua
local ytdl_mcd = mp.find_config_file(opts.ytdl_ver)
if not (ytdl_mcd == nil) then
```

```lua
-- Safe chaining
return id or (formats[1] or {}).id or ''
```

### Config Files

**Validation at option parsing stage:**
```lua
-- mpv.conf: `profile=Balanced` — run-time error if missing
opt.read_options(opts, 'quality-menu')
```

```lua
-- Thumbfast version-aware patterns:
local pre_0_30_0 = mp.command_native_async == nil
local pre_0_33_0 = true
```

---

## Logging

**Framework:** mpv's built-in `mp.msg` module (levels: `trace`, `debug`, `verbose`, `info`, `warn`, `error`)

**Patterns:**
```lua
msg.info('fetching available formats...')
msg.verbose('calling ytdl with command: ' .. table.concat(command, ' '))
msg.error('failed to parse JSON data: ' .. err)
msg.trace("scanning: " .. path)
```

**uosc uses shortened import:**
```lua
msg = require('mp.msg')
msg.warn('`total_time` is deprecated. Use `destination_time` instead.')
msg.error(error)
```

**Config files use `# comment` style — no logging in configs.**

---

## Comments

**Header Comments:**
```lua
-- quality-menu 4.1.1 - 2023-Oct-22
-- https://github.com/christoph-heinrich/mpv-quality-menu
```

```lua
--[[ uosc | https://github.com/tomasklaen/uosc ]]
```

```lua
-- This script automatically loads playlist entries before and after the
-- currently played file.
```

```lua
-- thumbfast.lua
--
-- High-performance on-the-fly thumbnailer
--
-- Built for easy integration in third-party UIs.
```

**Section comments in config files:**
```ini
# ==========================================
# Cinematic Glass MPV Configuration
# ==========================================

# ---------- Video & Rendering ----------
# ---------- Interface & Window ----------
```

**Inline comments explain rationale:**
```lua
-- workaround mpv bug, setting to hidden does not cause a redraw
-- https://github.com/mpv-player/mpv/issues/10227
```

```lua
-- Tries to determine live stream vs. pre-recorded VOD.
```

**JSDoc/TSDoc-style annotations in uosc only:**
```lua
---@param option_string string
---@param option_name string
---@return Format[]
```

```lua
---@alias Format { properties: {[string]: string}, id: string, label?: string, title?: string, hint?: string }
```

---

## Function Design

**Size:** Functions range from 3 lines to ~150 lines. No strict limit.

**Parameters:** Typically 1–5 parameters. Named tables used for complex options:

```lua
-- quality-menu.lua
local function bind_keys(keys, name, func, opts) end

-- uosc
function ass_mt:icon(x, y, size, name, opts) end
function Element:init(id, props) end
```

**Return Values:** Single return value is standard. Error + result tuple not used.

---

## Module Design

**Custom scripts:**
- Single file modules
- No explicit exports; top-level functions registered via `mp.add_key_binding()`, `mp.register_event()`, `mp.register_script_message()`
- `require 'mp.options'` pattern: `opt.read_options(opts, script_name)`

**uosc modules:**
- `Element.lua` returns the Element class: `return Element`
- Lib modules define global functions (no `local`): `function trim() ... end`
- `buttons.lua` uses table-based namespace with a `buttons` table exposing `subscribe`, `unsubscribe`, `set`, `trigger`

---

## String Handling

**Pattern: Lua string patterns (not regex):**
```lua
-- quality-menu.lua
str:match('^[%w]-://[-a-zA-Z0-9@:%._\\+~#=]+%.')

-- autoload.lua
path:match("%.([^%.]+)$") or "nomatch"

-- uosc
str:match('^%a[%w.+-]-://')
```

**String concatenation prefers `..` operator over `string.format()`:**
```lua
msg.verbose('found ytdl at: ' .. ytdl_mcd)
```

**`string.format()` used for aligned/typed output:**
```lua
string.format('%.1fMiB', size)
string.format('\\alpha&H%X&', opacity_to_alpha(opacity.main * fraction))
```

---

## Table Patterns

**Tables as option containers:**
```lua
local opts = {
    up_binding = 'UP WHEEL_UP',
    fetch_formats = true,
    -- ...
}
opt.read_options(opts, 'quality-menu')
```

**Tables as sets:**
```lua
local function Set(t)
    local set = {}
    for _, v in pairs(t) do set[v] = true end
    return set
end
local EXTENSIONS_VIDEO_DEFAULT = Set { '3g2', '3gp', 'avi', ... }
```

**Tables as arrays with manual index:**
```lua
formats[#formats + 1] = format
```

**Tables as state machines (quality-menu.lua):**
```lua
local states = {
    video_menu = { type = 'video', is_video = true },
    audio_menu = { type = 'audio', is_video = false },
}
states.video_menu.to_fetching = states.video_fetching
```

---

## Config File Conventions

**Format:** `key=value` (no spaces around `=`), `#` for comments

**`mpv.conf`:** Flat key=value, comments with `#`, include directive for profiles:
```ini
include="~~/profiles.conf"
vo=gpu-next
gpu-api=d3d11
```

**`profiles.conf`:** Section-based `[ProfileName]` with `profile-cond` and `profile-restore`:
```ini
[HighQuality]
profile-desc=Ultra quality rendering with advanced shaders
profile=Balanced
glsl-shaders-clr
glsl-shader="~~/shaders/FSRCNNX_x2_16-0-4-1.glsl"
```

**`input.conf`:** `key    action; action2` with `#!` for menu structure:
```ini
SPACE         cycle pause; script-message-to uosc flash-pause-indicator
# script-binding quality_menu/video_formats_toggle  #! Quality > Stream Video Quality (Q)
```

**`script-opts/*.conf`:** `key=value` with `#` comments, no quotes needed for values.

---

## Event & Key Binding Patterns

**`mp.add_key_binding(nil, name, func):`**
```lua
mp.add_key_binding(nil, 'video_formats_toggle', video_formats_toggle)
mp.add_forced_key_binding(key, name, func, opts)
```

**`mp.register_event(event, callback):`**
```lua
mp.register_event('start-file', function() ... end)
mp.register_event('file-loaded', function() ... end)
```

**`mp.observe_property(name, type, callback):`**
```lua
mp.observe_property('osd-dimensions', 'native', update_dimensions)
```

**`mp.add_periodic_timer` / `mp.add_timeout`:** Used in uosc for animations and render loop.

**`script-message-to` for cross-script IPC:**
```lua
mp.commandv('script-message-to', 'uosc', 'flash-timeline')
```

---

## OOP Patterns (uosc only)

**Class system defined in `lib/std.lua`:**
```lua
---@class Class
Class = {}
function Class:new(...)
    local object = setmetatable({}, {__index = self})
    object:init(...)
    return object
end
function Class:init(...) end
function Class:destroy() end
function class(parent) return setmetatable({}, {__index = parent or Class}) end
```

**Inheritance:**
```lua
local Element = require('elements/Element')
local Timeline = class(Element)
function Timeline:new() return Class.new(self) end
function Timeline:init()
    Element.init(self, 'timeline', {render_order = 5})
end
```

**Method stubs with `:maybe()` pattern:**
```lua
function Element:maybe(name, ...)
    if self[name] then return self[name](self, ...) end
end
```

---

## Platform Targeting

**Windows-first idioms:**
```lua
if state.platform == 'windows' then
    -- win32 API via FFI
end
local separator = state.platform == 'windows' and '\\' or '/'
```

```
gpu-api=d3d11           -- mpv.conf: Direct3D 11 on Windows
hwdec=auto-safe         -- Safe hardware decoding
```

---

*Convention analysis: 2026-07-13*

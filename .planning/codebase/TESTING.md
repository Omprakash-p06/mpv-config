# Testing Patterns

**Analysis Date:** 2026-07-13

## Test Framework

**No test framework detected.**

The codebase contains zero test infrastructure:

- No Lua testing framework (busted, lunit, or similar) installed or configured
- No test runner config files (`busted`, `.busted`, or similar)
- No CI/CD pipeline configuration (`.github/workflows/`, `.gitlab-ci.yml`, or similar)
- No test files found (`*.test.lua`, `*.spec.lua`, `*_test.lua`, `*_spec.lua`)
- No coverage tooling configured

## Test File Organization

**Not applicable.** No test files or test directories exist anywhere in the repository. The `scripts/` and `scripts/uosc/` directories contain only production source code.

## Run Commands

**Not applicable.** There are no run scripts, Makefiles, or `package.json` test scripts configured.

## Test Structure

**Not applicable.** No test suites exist.

## Mocking

**Not applicable.** No mocking framework or patterns exist.

## Fixtures and Factories

**Not applicable.** No test data fixtures or factories exist.

## Coverage

**No coverage requirements defined.**

## Test Types

### Unit Tests
- **Not present.** No unit tests exist for any Lua module.

### Integration Tests
- **Not present.** No integration tests exist.

### E2E Tests
- **Not present.** No E2E tests exist.

## Testing Gaps

### Custom Lua Scripts (Untested)

| Script | Lines | Risk Level | Notes |
|--------|-------|------------|-------|
| `scripts/quality-menu.lua` | 1284 | High | Complex JSON parsing, async subprocess calls, UI rendering, state machine logic |
| `scripts/autoload.lua` | 418 | Medium | Directory scanning, sorting, playlist manipulation |
| `scripts/thumbfast.lua` | 951 | High | Subprocess management, Windows direct IO, version compatibility branching |
| `scripts/uosc/main.lua` | 1255 | High | Event handling, config serialization, element lifecycle |
| `scripts/uosc/lib/utils.lua` | 991 | High | Path normalization, file I/O, FFI interop, animation system |
| `scripts/uosc/lib/std.lua` | 375 | Medium | Utility functions, class system, easing functions |
| `scripts/uosc/lib/menus.lua` | 1137 | High | Menu state machine, track management, key bindings |
| `scripts/uosc/lib/text.lua` | 573 | Medium | Unicode text measurement, wrapping |
| `scripts/uosc/lib/ass.lua` | 268 | Medium | ASS drawing extensions |
| `scripts/uosc/elements/*.lua` | ~200 each | Medium | 15 element files, each with render, event, animation logic |

### Configuration Files (Untestable by Automation)

| File | Lines | Notes |
|------|-------|-------|
| `mpv.conf` | 46 | Runtime-tested only |
| `profiles.conf` | 81 | Conditional profile logic only tested by playing media |
| `input.conf` | 65 | Key binding correctness verified manually |
| `script-opts/uosc.conf` | 220 | Option values validated by uosc at startup |
| `script-opts/quality-menu.conf` | 103 | Option values validated by quality-menu at startup |
| `script-opts/thumbfast.conf` | 41 | Option values validated by thumbfast at startup |

## Risk Assessment

### Highest Risk Untested Areas

1. **Async subprocess calls** — `quality-menu.lua` lines 652–657, `thumbfast.lua` async paths — no test coverage for callback behavior
2. **Version compatibility branches** — `thumbfast.lua` version-gated code paths (`pre_0_30_0`, `pre_0_33_0`) — only one path ever exercised per mpv version
3. **FFI/Windows API calls** — `scripts/uosc/lib/utils.lua` FFI interop with `shlwapi.dll` — platform-specific code, only testable on Windows
4. **State machine transitions** — `quality-menu.lua` `states` table with `to_fetching`, `to_menu`, `to_other_type` — untested state transitions
5. **JSON parsing error paths** — `quality-menu.lua` error handling for malformed yt-dlp output — only tested by feeding real API responses
6. **Config option interactions** — complex option combinations in `uosc.conf` can produce undefined behavior at runtime

## Recommendations for Adding Tests

### Framework Suggestion

**Use `busted`** (most popular Lua testing framework) for unit testing Lua modules:
```bash
# Install via luarocks
luarocks install busted
```

### Directory Structure

```
tests/
  unit/
    quality-menu_spec.lua
    autoload_spec.lua
  integration/
    thumbfast_spec.lua
  fixtures/
    yt-dlp-response.json
    video-files/
```

### What Should Be Tested First

1. **quality-menu.lua** `process_json()` function — pure function, deterministic, good unit test candidate
2. **autoload.lua** `Set()`, `Split()`, `FindOrPastTheEnd()` — small utility functions with clear inputs/outputs
3. **std.lua** utility functions — `trim()`, `clamp()`, `split()`, `comma_split()` — pure, deterministic
4. **ass.lua** extensions — `serialize_rgba()`, `opacity_to_alpha()` — simple pure functions

### What Cannot Be Easily Tested

- mpv property interactions (`mp.get_property`, `mp.set_property`) — require a running mpv instance
- OSD rendering (`osd:update()`, `assdraw.ass_new()`) — requires mpv GL context
- Subprocess calls (`mp.command_native_async`) — requires external binaries
- `input.conf` key binding declarations — tested by playing media

## Current "Testing" Approach

**Manual runtime testing is the only quality assurance method:**

1. Playing various media files (SD, HD, 4K, audio-only, streams)
2. Visual inspection of OSD rendering quality
3. Observing frame drops via mpv's built-in statistics (`i` key)
4. Verifying profile switching (`y` key cycles HighQuality → Balanced → Fast)
5. Checking that conditional profiles activate (4K content triggers `ssimds.glsl`)

---

*Testing analysis: 2026-07-13*

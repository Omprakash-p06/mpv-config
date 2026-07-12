# Codebase Concerns Map

This document tracks tech debt, performance constraints, and compatibility notes.

## Technical Debt & Fragility
- **Core UI Modification**: We have custom-modified `scripts/uosc/elements/TopBar.lua` and `scripts/uosc/elements/PauseIndicator.lua`. Upgrading uosc by overwriting the `uosc/` folder will erase these macOS window buttons and play/rewind center indicator customizations.
- **Portability of mpv_path**: On Windows, we've set `mpv_path=mpv.exe` inside `thumbfast.conf` so it resolves against the executing directory. If the player folder structure is moved, `thumbfast` may fail to launch if the working directory of the launcher changes.

## Performance Concerns
- **GPU Overhead on 4K Upscaling**: `FSRCNNX` shader in the `HighQuality` profile is computationally expensive and can drop frames on entry-level or integrated graphics processors during upscaling. The user should toggle to `Balanced` or `Fast` profiles using the `y` key if stuttering occurs.

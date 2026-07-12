# Codebase Testing Map

This document outlines verification guidelines for player layouts and post-processing configurations.

## Manual Playback Validation
- **Subprocess Verification**: Ensure `thumbfast.lua` spawns child processes successfully on Windows. Seekbar scrubbing must display thumbnail boxes above the line without raising IPC errors.
- **Controls Alignment**: Hover near the bottom margin. Check if the controls (previous, subtitles, mute, quality selector, next) align centered with spacing.
- **Center Controls Verification**: Pause playback. Ensure large circular `[<<] (>) [>>]` indicators render centered on the video screen.
- **Window Decoration**: Ensure window borders are absent (`border=no`), and three macOS circular dot buttons (red, yellow, green) are drawn on the top-left in fullscreen or windowed mode.

## Shaders Verification
- Inspect shader compilation output using the mpv console (press `` ` `` key).
- Verify that quality cycling hotkey (`y`) loads the corresponding shaders.

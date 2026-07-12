# Codebase Integrations Map

This document maps external service interactions and CLI subprocess dependencies.

## Subprocess Integrations
- **yt-dlp**: Triggered via `ytdl_hook` and `quality-menu.lua` to fetch streaming formats from YouTube and other video hosters. Exposes formats menu inside the player.
- **mpv.exe (Child Process)**: Spawned by `thumbfast.lua` to pre-render seekbar preview frames in background pipe.

## Pipe / IPC Integrations
- **direct_io**: On Windows, `thumbfast.lua` communicates with its spawned child process via a named pipe `\\.\pipe\thumbfast[PID]` using native Windows API functions to write frame rendering requests.
- **OpenSubtitles API**: Integrated within `uosc` to allow searching and downloading subtitle tracks on the fly.

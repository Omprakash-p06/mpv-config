# Codebase Architecture Map

This document outlines the architectural structure, UI framework layers, and control flows.

## Structural Design Pattern
- **Declarative Player Configuration**: Startup settings are configured declaratively in `mpv.conf`, `input.conf`, and `profiles.conf`.
- **Event-Driven Lua Controllers**: Scripts run inside the mpv Lua runtime, observing property changes (such as `pause`, `playback-time`, `track-list`) and redrawing UI components dynamically using ASS canvas draws.

## UI Abstraction Layer (uosc)
- **TopBar Element**: Renders window controls (custom macOS-style colored dot buttons on left) and file title.
- **Controls Element**: Renders centered control layouts (previous, subtitles, mute, quality selector, next) on mouse hover.
- **Timeline Element**: Renders the progress seekbar as a thin white line, calling out to `thumbfast` on scrub hover.
- **PauseIndicator Element**: Custom-tuned to display large center controls (`[<<] (>) [>>]`) on playback pause.

## Data Flow Diagram
```mermaid
graph TD
    User([User Mouse/Keyboard]) -->|Triggers Hotkey| InputConf[input.conf]
    InputConf -->|Executes Action| MPV[mpv Core]
    MPV -->|Emits Property Change| Scripts[Lua Scripts]
    Scripts -->|uosc/PauseIndicator| CenterUI[Center Controls]
    Scripts -->|uosc/TopBar| WindowUI[macOS Circles]
    Scripts -->|quality-menu| StreamUI[Formats Menu]
    Scripts -->|thumbfast| SeekPreview[Thumbnails Overlay]
```

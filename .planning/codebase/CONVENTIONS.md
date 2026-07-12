# Codebase Conventions Map

This document tracks code standards and style configurations.

## MPV Configurations
- **Key-Value Syntax**: Use `key=value` format in `.conf` files.
- **Hierarchical Menus**: Define context menu items in `input.conf` using comments ending in `#!` (e.g., `# command #! Category > Subcategory > Item`).

## Lua Scripting Standards
- **Global Objects**: Use the global `mp` object for mpv APIs.
- **Local Modules**: Require modules locally (`local utils = require 'mp.utils'`).
- **Dynamic Styling**: Style UI assets dynamically by calculating coordinates with `state.scale`.

## UI Style Tokens (uosc)
- **Border Radius**: Set to `border_radius=12` for matching rounded elements.
- **Spacing / Margins**: Keep padding proportional to `scale` factor.
- **Colors**: Use modern dark palette (`background=0e0e10`).

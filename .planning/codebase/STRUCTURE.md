# Codebase Structure Map

This document describes the directory organization and key file locations.

## Workspace Tree
```
mpv-config/
├── mpv.conf                      # Primary player config
├── input.conf                    # Keymaps and context menu format
├── profiles.conf                 # Shaders and audio profiles
├── README.md                     # Setup instructions
├── .gitignore                    # Version control excludes
├── script-opts/                  # Plugin parameters
│   ├── uosc.conf                 # UI style configuration
│   ├── thumbfast.conf            # Previews configuration
│   └── quality-menu.conf         # Format list configuration
├── scripts/                      # Lua controllers
│   ├── autoload.lua              # Directory loader
│   ├── thumbfast.lua             # Background preview worker
│   ├── quality-menu.lua          # Format list renderer
│   └── uosc/                     # uosc UI engine
└── shaders/                      # Real-time GLSL video shaders
    ├── FSRCNNX_x2_16-0-4-1.glsl  # High-quality Luma
    ├── ravu_z_ar_r3.glsl         # Medium-quality Luma
    ├── krigbl.glsl               # High-quality Chroma
    ├── CfL_Prediction.glsl       # Medium-quality Chroma
    └── ssimds.glsl               # 4K Downscaler
```

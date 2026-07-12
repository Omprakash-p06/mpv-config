<!-- GSD:project-start source:PROJECT.md -->
## Project

**Netflix-grade MPV Configuration**

A highly optimized, performance-balanced configuration for the mpv video player on Windows. It combines high-fidelity video rendering settings (upscaling, debanding, 10-bit color) with a modern Netflix-style user interface (ModernX OSC) to deliver a premium viewing experience without overloading the GPU.

**Core Value:** Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

### Constraints

- **Performance**: Shaders and rendering profiles must not overload typical user GPUs or cause dropped frames.
- **Platform**: Targeted for mpv on Windows.
- **Maintainability**: Configuration files must be clean, modular, and well-documented.
<!-- GSD:project-end -->

<!-- GSD:stack-start source:research/STACK.md -->
## Technology Stack

## Recommended Stack
### Core Technologies
| Technology | Version | Purpose | Why Recommended |
|------------|---------|---------|-----------------|
| MPV Player | v0.38+ | Core media engine | Provides state-of-the-art video/audio decoding and modern `vo=gpu-next` rendering API. |
| libplacebo | Latest | GPU rendering library | Backend for `vo=gpu-next` offering advanced scaling, debanding, and HDR/Dolby Vision tone mapping. |
| ModernX OSC | zydezu/ModernX | Netflix-like minimalist UI | A clean, modern On-Screen Controller (OSC) that matches the user's Netflix UI requirements. |
| thumbfast | Latest | Timeline thumbnail previews | High-performance, lua-based thumbnail generator supporting hovering previews in ModernX. |
### Supporting Shaders
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| FSRCNNX | 16-0-4-1 | High-fidelity luma upscaling | Used in `HighQuality` profile for pristine upscaling of SD/HD content (computationally heavy). |
| Ravu (Zoom) | r3 | High-performance upscaling | Used in `Balanced` profile. Highly efficient alternative to neural shaders. |
| KrigBilateral | Latest | Bilateral chroma upscaler | Used in `HighQuality` profile to upscale chroma channel using luma channel as reference. |
| CfL Prediction | Latest | Chroma From Luma prediction | Used in `Balanced` profile. Extremely lightweight chroma scaling. |
| SSimDownscaler | Latest | Downscaling with SSIM metric | Used for scaling 4K content down to 1080p SDR displays without haloing. |
### Development Tools
| Tool | Purpose | Notes |
|------|---------|-------|
| git | Config version control | Used to track changes, rollback configs, and manage custom shader scripts easily. |
## Installation
# Since mpv configuration is script and config-based rather than npm-based, we download the scripts:
# 1. Download modernx.lua into ~~/scripts/
# 2. Download thumbfast.lua into ~~/scripts/
# 3. Download .glsl shader files (FSRCNNX, Ravu, KrigBilateral, CfL, SSimDownscaler) into ~~/shaders/
## Alternatives Considered
| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| ModernX OSC | uosc | If the user needs highly customizable overlay menus and a more developer-focused UI. |
| Ravu (Zoom) | NNEDI3 | Only if the GPU has native NNEDI3 hardware/software support and Ravu exhibits artifacts (rare). |
## What NOT to Use
| Avoid | Why | Use Instead |
|-------|-----|-------------|
| Legacy vo=gpu | Slower, lacks Dolby Vision P5 tonemapping, and has inferior HDR/SDR handling. | `vo=gpu-next` |
| Heavy Anime4K | Heavy Anime4K shader chains introduce massive ringing and artificial looks for normal movies/live action. | FSRCNNX + KrigBilateral |
| Standard mpv OSC | Outdated design, does not look modern or minimalist. | ModernX |
## Stack Patterns by Variant
- Use `Balanced` or `Fast` profiles.
- Keep shader loading conditional or disabled (default to Lanczos scaling).
- Enable `HighQuality` profile.
- Load `FSRCNNX` and `KrigBilateral` shader chains.
## Version Compatibility
| Package A | Compatible With | Notes |
|-----------|-----------------|-------|
| ModernX (zydezu) | mpv v0.37.0+ | Requires modern lua script execution context in latest mpv. |
## Sources
- [zydezu/ModernX Repo](https://github.com/zydezu/ModernX) — Verified installation steps and requirements.
- [Zabooby's mpv-config](https://github.com/Zabooby/mpv-config/) — Shader selection and conditional profiles.
- [tuilakhanh's mpv-config](https://github.com/tuilakhanh/mpv-config/) — Balanced/Fast scaling fallback setups.
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->
## Conventions

Conventions not yet established. Will populate as patterns emerge during development.
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->
## Architecture

Architecture not yet mapped. Follow existing patterns found in the codebase.
<!-- GSD:architecture-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd:quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd:debug` for investigation and bug fixing
- `/gsd:execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->



<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd:profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->

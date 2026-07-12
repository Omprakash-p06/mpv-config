# Phase 2: Shaders, Quality Profiles, and Fine-Tuning - Research

**Researched:** 2026-07-12
**Domain:** mpv shaders, quality profiles, debanding parameters, audio downmixing.
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

No user constraints - all decisions at Claude's discretion.
</user_constraints>

<research_summary>
## Summary

This phase focuses on configuring dynamic quality profiles, advanced video scaling shaders, debanding parameters, and stereo downmixing filters. Our objective is to deliver a premium viewing experience matching high-fidelity streams, while allowing the user to select the appropriate GPU load.

The recommended approach is to define three profiles in `profiles.conf`: `HighQuality`, `Balanced`, and `Fast`. `HighQuality` utilizes the heavier neural network shaders (`FSRCNNX_x2_16-0-4-1.glsl` and `krigbl.glsl` for chroma upscaling). `Balanced` relies on `ravu_z_ar_r3.glsl` (or Lancaster/EWA-Lanczos) and `CfL_Prediction.glsl`. `Fast` strips all custom shaders and uses standard bilinear/bicubic scaling to conserve GPU. Additionally, we will configure temporal dithering and 10-bit color representation, setup custom audio downmixing filters (adapted from Zabooby and tuilakhanh configurations) for 5.1 and 7.1 audio tracks, and add keybindings in `input.conf` to cycle profiles and toggle debanding.

**Primary recommendation:** Integrate upscaling and downscaling shaders in `shaders/` directory, write quality profiles in `profiles.conf`, configure 10-bit color depth, configure 5.1/7.1 audio downmixing, and expose hotkeys in `input.conf` to toggle features.
</research_summary>

<standard_stack>
## Standard Stack

The established libraries/tools for this domain:

### Core Shaders
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| FSRCNNX_x2_16-0-4-1.glsl | Latest | Luma upscaling (heavy) | Unmatched crispness and detail reconstruction for live-action content. |
| ravu_z_ar_r3.glsl | Latest | Luma upscaling (medium) | Very high quality upscaler with lower GPU overhead than neural shaders. |
| krigbl.glsl | Latest | Chroma upscaling (heavy) | Krig Bilateral upscaling uses luma channel to compute missing chroma pixels. |
| CfL_Prediction.glsl | Latest | Chroma upscaling (light) | Chroma from Luma prediction is highly efficient and lightweight. |
| ssimds.glsl | Latest | Downscaling | High quality downscaler utilizing the structural similarity index (SSIM). |

### Supporting Filters
| Component | Function | Purpose |
|-----------|----------|---------|
| libavfilter (speechnorm / loudnorm / lowpass) | Audio filter | Built-in filters used for downmixing multi-channel audio to stereo while preserving dialogue. |

**Installation:**
Shader files must be downloaded/placed in:
- `~~/shaders/FSRCNNX_x2_16-0-4-1.glsl`
- `~~/shaders/ravu_z_ar_r3.glsl`
- `~~/shaders/krigbl.glsl`
- `~~/shaders/CfL_Prediction.glsl`
- `~~/shaders/ssimds.glsl`
</standard_stack>

<architecture_patterns>
## Architecture Patterns

### Recommended Project Structure
```
.
├── profiles.conf             # Quality and conditional profiles
├── input.conf                # Exposing hotkeys for profile switching
└── shaders/                  # Location of GLSL shaders
    ├── FSRCNNX_x2_16-0-4-1.glsl
    ├── ravu_z_ar_r3.glsl
    ├── krigbl.glsl
    ├── CfL_Prediction.glsl
    └── ssimds.glsl
```

### Pattern 1: Quality Profiles
**What:** Define explicitly named profiles inside `profiles.conf` that modify rendering parameters, clear prior shaders, and load specific shader chains.
**Example:**
```text
[HighQuality]
glsl-shaders-clr
glsl-shader="~~/shaders/FSRCNNX_x2_16-0-4-1.glsl"
glsl-shader="~~/shaders/krigbl.glsl"
dither-depth=10
temporal-dither=yes

[Balanced]
glsl-shaders-clr
glsl-shader="~~/shaders/ravu_z_ar_r3.glsl"
glsl-shader="~~/shaders/CfL_Prediction.glsl"
dither-depth=auto
temporal-dither=yes

[Fast]
glsl-shaders-clr
scale=bilinear
cscale=bilinear
dscale=bilinear
dither=no
```

### Pattern 2: Audio Downmixing Filters
**What:** Apply dynamic downmixing and normalization to stereo outputs using libavfilter lowpass and pan matrix parameters to ensure dialogue is audible on standard headphone/speakers.
**Example:**
```text
# Lowpass on LFE channel (subwoofer) combined with pan matrix for FL and FR channels
af=lavfi="lowpass=c=LFE:f=120,volume=1.6,pan=stereo|FL=0.5*FC+0.707*FL+0.707*BL+0.5*LFE|FR=0.5*FC+0.707*FR+0.707*BR+0.5*LFE"
```

### Anti-Patterns to Avoid
- **Forgetting to clear shaders in profiles:** If `glsl-shaders-clr` is omitted, switching profiles will keep appending shaders to the active chain, causing crashes or extremely low performance.
- **Applying high-quality shaders on 4K files:** High-end shaders are meant for upscaling lower resolutions (like 1080p -> 4K). Running upscalers on a native 4K display is unnecessary and causes lags. We should use `profile-cond` to disable upscalers on 4K content.
</architecture_patterns>

<dont_hand_roll>
## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Downmix matrices | Manual simple channels mapping | Standard lowpass + pan matrix filter formulas | Standard formulas account for phase offsets, LFE subwoofer lowpass, and center channel dialogue mapping. |
| Debanding algorithm | Custom debanding shaders | Built-in mpv `deband` settings | Built-in debanding is highly optimized on GPU and allows adjusting threshold, iterations, range, and dynamic grain. |
</dont_hand_roll>

<common_pitfalls>
## Common Pitfalls

### Pitfall 1: Deband blurring details
**What goes wrong:** Fine film textures look smoothed out or "plastic" when deband is active.
**Why it happens:** Deband-iterations or deband-threshold settings are configured too high.
**How to avoid:** Use a balanced default configuration (`deband-iterations=1`, `deband-threshold=64`, `deband-range=16`, `deband-grain=24`) and keep debanding off by default, allowing the user to toggle it.

### Pitfall 2: Audio clipping in downmixes
**What goes wrong:** Very loud sounds clip or distort during action sequences.
**Why it happens:** Sum of channels in pan matrix exceeds 1.0 without proper attenuation or clipping normalization.
**How to avoid:** Scale coefficients appropriately (e.g. using `volume=1.6` with attenuated coefficients).
</common_pitfalls>

<code_examples>
## Code Examples

### Custom Profile Cycling Hotkey
```text
# input.conf
y cycle-values profile "HighQuality" "Balanced" "Fast"
h cycle deband
```

### 4K Downscaling Conditional Profile
```text
# profiles.conf
[4k-Downscaling]
profile-cond=(height >= 2160 or width >= 3840)
profile-restore=copy-equal
glsl-shaders-clr
glsl-shader="~~/shaders/ssimds.glsl"
linear-downscaling=no
```
</code_examples>

<sota_updates>
## State of the Art (2024-2025)

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Custom deband shaders | Built-in deband with gpu-next | v0.37+ | Built-in deband has been optimized inside `vo=gpu-next` and provides better performance than custom hooks. |
</sota_updates>

<open_questions>
## Open Questions

1. **How to acquire shader files programmatically during execution?**
   - We cloned Zabooby and tuilakhanh configurations, which contain these shaders. We can copy the `.glsl` files directly from their local directories.
</open_questions>

<sources>
## Sources

### Primary (HIGH confidence)
- Zabooby profiles: `external_configs/Zabooby/portable_config/profiles.conf`
- tuilakhanh profiles: `external_configs/tuilakhanh/profiles.conf`
- mpv Official Documentation — Audio Filters & Debanding sections.
</sources>

<metadata>
## Metadata

**Research scope:**
- Core technology: mpv shaders, audio downmixing
- Ecosystem: FSRCNNX, KrigBilateral, CfL, Ravu, ssimds
- Patterns: Profile cycling, dynamic downmixing
- Pitfalls: Deband blur, audio clipping, shader leak

**Confidence breakdown:**
- Standard stack: HIGH — uses widely-recognized shader assets.
- Architecture: HIGH — profiles.conf mapping is standard.
- Pitfalls: HIGH — well-documented audio/video configuration issues.

**Research date:** 2026-07-12
**Valid until:** 2026-08-12
</metadata>

---

*Phase: 02-shaders-quality-profiles-and-fine-tuning*
*Research completed: 2026-07-12*
*Ready for planning: yes*

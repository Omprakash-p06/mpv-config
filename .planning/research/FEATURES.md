# Feature Research

**Domain:** MPV Player Configuration
**Researched:** 2026-07-12
**Confidence:** HIGH

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Clean Playback | Smooth, stutter-free video playback | LOW | Enabled via optimized buffer, cache, and hardware decoding. |
| Basic OSC Controls | Pause, Play, Seek, Volume, Fullscreen | LOW | Handled by ModernX OSC. |
| Subtitle Loading | Automatic and manual subtitle load | LOW | Priority set to load local sub/subs/subtitles folders. |
| Audio Downmixing | Stereo downmixing for multi-channel audio | MEDIUM | Prevents quiet dialogue in 5.1/7.1 files. |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not required, but valuable.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| ModernX Netflix UI | Minimalist, dark-mode, modern look | MEDIUM | Custom layout matching Netflix, with hover states. |
| Performance Profiles | Switch between HighQuality/Balanced/Fast | MEDIUM | Configured in `profiles.conf` dynamically. |
| Banding Masking | Remove color banding in dark scenes | MEDIUM | Custom debanding config toggleable via hotkey. |
| Timeline Thumbnails | Visual seek previews on hover | HIGH | Integrated using `thumbfast.lua` script. |
| Advanced Color Handling | 10-bit output, HDR-to-SDR tonemapping | MEDIUM | Prevents banding; matches Dolby Vision specifications. |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create problems.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Force 60 FPS Interpolation | Smooth motion / soap opera effect | High GPU usage; introduces artifacts and destroys artistic intent | Use `tscale=oversample` and `video-sync=display-resample` for judder-free 24fps instead. |
| Always-on Deband | Removes banding | Blurs fine details and uses unnecessary GPU | Enable it dynamically via a fast keybind (`h`) or conditional profiling. |
| Anime4K for movies | Makes details pop | Destroys natural film grain, adds ringing and cartoonish lines to live-action | Use `FSRCNNX` or `Ravu` + `adasharp` for realistic sharpening. |

## Feature Dependencies

```
[ModernX UI]
    └──requires──> [thumbfast] (for visual seek thumbnails)
    └──requires──> [Material Fonts] (for icon rendering)

[HighQuality Profile] ──enhances──> [Advanced Color & Debanding]
```

### Dependency Notes

- **ModernX requires thumbfast:** ModernX OSC checks for `thumbfast` script to render the hover thumbnail window on the seekbar.
- **ModernX requires Material Fonts:** The OSC layout uses special font-icon glyphs from Material Iconic Font to render player buttons.
- **HighQuality Profile enhances Color & Debanding:** The rendering pipeline handles 10-bit rendering, advanced upscaling, and debanding under specific profiles.

## MVP Definition

### Launch With (v1)

Minimum viable product — what's needed to validate the concept.

- [ ] ModernX OSC UI integration (with custom font settings)
- [ ] Essential playback configurations (hardware acceleration, subtitle settings, cache size)
- [ ] Dynamic HighQuality / Balanced / Fast profile definitions
- [ ] Built-in high-quality debanding profile & toggle hotkey
- [ ] 10-bit color depth configuration & temporal dithering

### Add After Validation (v1.x)

Features to add once core is working.

- [ ] `thumbfast` integration for seek timeline preview
- [ ] SSimDownscaler for 4K to 1080p display downscaling
- [ ] CfL (Chroma from Luma) and KrigBilateral integration

### Future Consideration (v2+)

Features to defer until product-market fit is established.

- [ ] Automated shader profile switching based on video file metadata (resolution, frame rate, extension)
- [ ] Interactive custom menu overlay using uosc in combination with ModernX

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| ModernX OSC UI | HIGH | MEDIUM | P1 |
| HighQuality/Balanced Profiles | HIGH | MEDIUM | P1 |
| Debanding Configuration | HIGH | LOW | P1 |
| 10-bit & Dithering | MEDIUM | LOW | P1 |
| thumbfast integration | MEDIUM | HIGH | P2 |
| Advanced Scaling Shaders | HIGH | HIGH | P2 |

**Priority key:**
- P1: Must have for launch
- P2: Should have, add when possible
- P3: Nice to have, future consideration

## Competitor Feature Analysis

| Feature | Zabooby Config | tuilakhanh Config | Our Approach |
|---------|----------------|-------------------|--------------|
| OSC UI | Uses uosc | Uses uosc | Uses ModernX for Netflix-style minimalist UI |
| Shaders | Neural & Heavy Shaders | Light & Balanced Shaders | Dynamic Quality Profiles (HighQuality/Balanced/Fast) |
| Profiles | Conditional on display res | Explicit quality profiles | HighQuality/Balanced/Fast explicit profiles |

## Sources

- [Zabooby's profiles.conf](https://github.com/Zabooby/mpv-config/blob/master/portable_config/profiles.conf)
- [tuilakhanh's profiles.conf](https://github.com/tuilakhanh/mpv-config/blob/master/profiles.conf)
- [ModernX Readme and Configuration Instructions](https://github.com/zydezu/ModernX#configuration)

---
*Feature research for: MPV Player Configuration*
*Researched: 2026-07-12*

---
status: awaiting_human_verify
trigger: "profiles-not-applying - User reports upscaling/quality profiles don't work, banding still visible"
created: 2026-07-13T10:00:00Z
updated: 2026-07-13T10:01:00Z
---

## Current Focus

hypothesis: 4k-Downscaling conditional profile's glsl-shaders-clr destroys base profile shaders
test: Verify profiles.conf line 78 glsl-shaders-clr in [4k-Downscaling] overrides Balanced/HighQuality shaders
expecting: Confirmed that glsl-shaders-clr in 4k-Downscaling wipes all shaders loaded by the active quality profile
next_action: Fix profiles.conf and input.conf

## Symptoms

expected: profile=Balanced loads ravu_z_ar_r3.glsl + lanczos scaling + deband. Switching profiles changes quality visibly.
actual: No visible difference between profiles. Banding visible. No upscaling improvement. No "Close Console" in Tools menu.
errors: None reported
reproduction: Play any video, check Settings > Video > Profiles, switch between them. No visible change.
timeline: Since profile=Balanced was added to mpv.conf

## Eliminated

- hypothesis: [placeholder]
  evidence: [placeholder]
  timestamp: [placeholder]

## Evidence

- timestamp: 2026-07-13T10:00:00Z
  checked: profiles.conf line 75-80 — [4k-Downscaling] conditional profile
  found: Contains `glsl-shaders-clr` (line 78) that clears ALL shaders when 4K content is detected. Then only loads ssimds.glsl. This destroys ravu/CfL loaded by Balanced profile.
  implication: For any 4K content, the Balanced/HighQuality profile shaders are silently wiped out by the 4k-Downscaling conditional profile.

- timestamp: 2026-07-13T10:00:01Z
  checked: profiles.conf line 76 — profile-cond
  found: Condition `(height >= 2160 or width >= 3840)` matches most modern 4K content. No display resolution check — applies even when user has a 4K display (no downscaling needed).
  implication: Profile triggers too broadly. Activates even when display resolution equals video resolution.

- timestamp: 2026-07-13T10:00:02Z
  checked: input.conf lines 38-40 — menu profile switching
  found: Menu uses `apply-profile <name>` but does NOT re-apply 4k-Downscaling after switching profiles. When user switches profiles while 4K content plays, the 4k-Downscaling profile's ssimds.glsl is lost (the profile was only applied once at startup).
  implication: After manually switching profiles, 4K content loses the SSIM downscaler entirely.

- timestamp: 2026-07-13T10:00:03Z
  checked: input.conf lines 62-65 — Tools menu
  found: Only `script-binding console/enable` present. No close or toggle console option.
  implication: Missing "Close Console" / "Toggle Console" option.

- timestamp: 2026-07-13T10:00:04Z
  checked: mpv.conf line 6 — include directive
  found: `include="~~/profiles.conf"` at line 6, before `profile=Balanced` at line 13. Ordering is correct.
  implication: Profile definitions are loaded before profile=Balanced is applied. No issue here.

## Resolution

root_cause: The [4k-Downscaling] conditional profile (profiles.conf:78) uses glsl-shaders-clr which clears ALL shaders loaded by the active quality profile. For 4K content, this silently destroys ravu/CfL (Balanced) or FSRCNNX/krigbl (HighQuality) shaders, leaving only the SSIM downscaler active. Users see no upscaling improvement because their upscaling shaders are being wiped out by the conditional profile.

fix: 1) Remove glsl-shaders-clr from [4k-Downscaling] to preserve base profile shaders. 2) Update menu profile-switching commands to also re-apply 4k-Downscaling (preserves SSIM downscaler). 3) Add Close Console/Toggle Console to Tools menu.

verification: [pending]

files_changed:
  - profiles.conf (remove glsl-shaders-clr from [4k-Downscaling])
  - input.conf (update menu commands, add console toggle)

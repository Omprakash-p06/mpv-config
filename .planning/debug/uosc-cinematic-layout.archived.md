---
status: awaiting_human_verify
trigger: "Investigate issue: uosc cinematic glass layout and subtitle placement"
created: 2026-07-13T00:00:00Z
updated: 2026-07-13T00:00:00Z
---

## Current Focus
<!-- OVERWRITE on each update - reflects NOW -->

hypothesis: The fullscreen/windowed mismatch is caused by uosc using a reduced fullscreen scale override, the subtitle height is being pushed up by mpv subtitle margin settings, and thumbfast is failing because it is pointed at a non-matching mpv executable name for this Windows layout.
test: Compare the current uosc and mpv subtitle settings against the defaults, then verify the thumbfast child-process path.
expecting: Restoring fullscreen scale, lowering the subtitle margin, and fixing the thumbfast executable name should produce a consistent overlay and remove the subprocess error.
next_action: Wait for the user to confirm the UI now looks correct in real playback.

## Symptoms
<!-- Written during gathering, then IMMUTABLE -->

expected: A single coherent cinematic overlay in both fullscreen and windowed modes, with the progress bar above the subtitle/audio/settings buttons, concise top title, and subtitles lower in the frame instead of competing with the scene.
actual: Fullscreen and windowed uosc overlays look different; the fullscreen overlay uses a smaller control layout and the progress bar ends up at the bottom beneath the buttons. Subtitles are too high in the video. The overlay also shows `thumbfast: ERROR! cannot create mpv subprocess`.
errors: `thumbfast: ERROR! cannot create mpv subprocess`
reproduction: Start playback in fullscreen and compare the uosc overlay to windowed mode; scrub/hover to trigger thumbfast; observe subtitle placement during anime playback.
started: after the recent uosc config edits; visible in attached screenshots

## Eliminated
<!-- APPEND only - prevents re-investigating -->

## Evidence
<!-- APPEND only - facts discovered -->

- timestamp: 2026-07-13T00:00:00Z
	checked: uosc fullscreen scale in [script-opts/uosc.conf](script-opts/uosc.conf) and the render path in [scripts/uosc/main.lua](scripts/uosc/main.lua)
	found: `scale_fullscreen` was pinned to `1`, overriding uosc's default `1.3` fullscreen scale branch.
	implication: Fullscreen was forced into a smaller geometry than the intended cinematic layout.

- timestamp: 2026-07-13T00:00:00Z
	checked: subtitle settings in [mpv.conf](mpv.conf) and the mpv subtitle options in the manual
	found: There was no subtitle margin tuning in the player config; mpv's subtitle margin option is `sub-margin-y`, and lowering it is the direct way to move subtitles closer to the bottom edge.
	implication: Subtitle placement can be nudged downward without changing the actual subtitle style.

- timestamp: 2026-07-13T00:00:00Z
	checked: [script-opts/thumbfast.conf](script-opts/thumbfast.conf) against the workspace file layout
	found: Thumbfast was configured to spawn `mpv.exe`, but the workspace exposes `mpv.com` and no matching `mpv.exe` file in the config tree.
	implication: The thumbnailer was trying to launch the wrong executable name for this setup, producing the subprocess error.

## Resolution
<!-- OVERWRITE as understanding evolves -->

root_cause: uosc fullscreen mode was forced to a smaller scale than intended, subtitle margins were not tuned for the cinematic bottom placement the layout expects, and thumbfast was configured to launch `mpv.exe` even though this workspace uses `mpv.com`.
fix: Restored `scale_fullscreen=1.3` in uosc config, added `sub-margin-y=20` to mpv subtitle styling, and changed thumbfast's `mpv_path` to `mpv.com`.
verification: Passed `git diff --check` on the touched config files; runtime playback still needs human confirmation in mpv.
files_changed: ["script-opts/uosc.conf", "mpv.conf", "script-opts/thumbfast.conf"]

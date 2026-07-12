---
gsd_state_version: 1.0
milestone: v1.1
milestone_name: Adaptive Performance Monitoring
status: Roadmap defined
stopped_at: Roadmap created for v1.1 with phases 4-7.
last_updated: "2026-07-13T10:00:00.000Z"
last_activity: 2026-07-13
progress:
  total_phases: 7
  completed_phases: 3
  total_plans: 5
  completed_plans: 5
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-07-12 after starting milestone v1.1)

**Core value:** Provide a premium, cinematic viewing experience through optimized video rendering and a modern UI, while ensuring the configuration runs smoothly on standard GPU hardware.

**Current focus:** Milestone v1.1 — Adaptive Performance Monitoring

## Current Position

Phase: 4
Plan: Not started
Status: Roadmap defined
Last activity: 2026-07-13

Progress: ████████████████░░░░░░░░░░░░ 3/7 phases (43%)

## Performance Metrics

**Velocity:**

- Total plans completed: 5 (v1.0)
- v1.0 execution time: ~2 hours
- v1.1 phases: 4 planned

**Recent Trend:**

- Last 5 plans: Completed (v1.0)
- Trend: Stable

*Updated after each plan completion*

## Accumulated Context

### Decisions

| Decision | Rationale | Phase |
|----------|-----------|-------|
| uosc for OSC UI | User selected uosc for its ultra-minimalist design and modular configuration | v1.0 |
| Balanced Shader Profiles | User wants high quality without overloading GPU, necessitating structured quality profiles | v1.0 |
| Single script approach (`auto-quality.lua`) | One self-contained Lua script handles all monitoring, decisions, and UI communication — no C plugins or external tools | v1.1 |
| Hysteresis built into auto-adjust from day one | Prevents oscillation between quality profiles; N consecutive samples + cooldown required before switching | v1.1 |
| Asymmetric thresholds | Downgrades react faster (3 samples, ~6s) than upgrades (6 samples, ~12s) — prefers staying on lower quality if borderline | v1.1 |
| mpv native APIs only for monitoring | Uses `vo-passes`, `frame-drop-count`, `estimated-display-fps` — no external CPU/GPU polling which causes stutter on Windows | v1.1 |
| Manual selection pins profile | User intent is respected — auto-adjust is suppressed when user manually picks a profile | v1.1 |
| uosc control bar integration via `command:` items | Uses uosc's existing API for custom buttons; no fork or modification of uosc source needed | v1.1 |

### Corrected Historical Decisions

| Correction | Previous (Incorrect) | Correct |
|------------|----------------------|---------|
| OSC UI | ModernX | uosc |

### Pending Todos

None yet — roadmap defined, awaiting phase execution.

### Blockers/Concerns

None yet.

### Key Risks

1. **`vo-passes` property availability:** Must verify `vo-passes` returns meaningful timing data with `vo=gpu-next` on Windows/d3d11. If nil/zero, fall back to `frame-drop-count` and `estimated-display-fps` as primary metrics.
2. **uosc `command:` control items API:** Custom button with badge update requires confirming uosc's `script-message-to` API supports badge counts on `command:` items.
3. **Profile inheritance and `profile-restore`:** Existing profiles use inheritance (e.g., `profile=Balanced` in `[HighQuality]`). Auto-switching via `apply-profile` may interact badly with `profile-restore` semantics — needs testing.

## Session Continuity

Last session: 2026-07-13
Stopped at: Roadmap created for v1.1 milestone.
Resume file: None
Next action: Plan and execute Phase 4 (Monitoring Core & Configuration)

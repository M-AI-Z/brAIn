# G-001 — Playable Room and Deterministic Guardian

**Status: complete (2026-07-18).** The filename preserves the earlier
walking-simulation goal history; the completed objective expanded it to the
first narrow guardian prototype. Stop before G-002.

## Outcome

One compact top-down room contains a four-direction player, solid boundary
walls, a visible closed protected doorway, and a visible deterministic guardian.
The guardian exposes structured records suitable for a later inspector. This is
an early Door Keeper simulation, not the full configurable vertical slice.

## Implemented scope

- Fixed 60 Hz domain movement with authoritative room-bound collision.
- Presentation-only WASD/arrow input and Godot-primitives drawing.
- Guardian perceptions: player position, guarded-area distance, observation,
  warning, and blocking thresholds.
- Explicit idle, observe, warn, block, and return states/actions.
- Serializable decision records on each meaningful fixed tick.
- Complete `R` reset of positions, state, tick, sequence, evidence, and counter.
- Bounded evidence history of the most recent 3,600 records.
- Safe recovery from invalid numeric authoritative state.

## Decision-record contract

Every record contains simulation tick, sequence number, observed player
position, distance to the guarded area, active guardian state, candidate actions,
selected action, explicit reason code, relevant thresholds, observation/warning/
blocking membership, deterministic seed marker (`none`), and
`randomness_used: false`. Collision and guardian position are additional
observable fields. Records contain no private chain-of-thought.

## Acceptance audit

| # | Criterion | Current evidence |
|---|---|---|
| 1 | Launches in Godot 4.6.3 Compatibility | Headless launch exits 0; graphical Compatibility scene launch and rendering are manually verified. |
| 2 | Player moves in four directions | Fixed-step movement tests pass; manual interaction confirms controls work as intended. |
| 3 | Walls prevent leaving room | Domain bounds test and manual wall-collision interaction pass. |
| 4 | Visible guardian protects visible doorway | Automated render and manual graphical evidence confirm a readable room, distinct player/guardian, protected door, visible thresholds, and populated evidence panel. |
| 5 | Deterministic perception-driven behaviour | Pure policy and threshold tests pass. |
| 6 | Idle, observe, warn, block, return | All five states pass automated threshold/return tests and manual interaction. |
| 7 | Same interaction repeats same decisions | Fresh/reset replay tests compare full record streams; manual replay works as intended. |
| 8 | Every meaningful decision creates evidence | One structured record per fixed step; contract tests pass. |
| 9 | Evidence separate from presentation | Three `RefCounted` domain scripts; `Node2D` presentation reads records only. |
| 10 | Reset restores complete initial state | Reset test covers positions, state, tick, sequence, and evidence; manual reset/replay works as intended. |
| 11 | Automated tests and repository validation | Domain suite passes 41 assertions; repository validator passes 105 checks. |
| 12 | No API/network/paid service | No integration or dependency introduced; validator checks network markers. |
| 13 | No unregistered asset/dependency | Only original code and built-in primitives/font; registers updated. |
| 14 | Controls and limitations documented | README and scenario document updated. |
| 15 | Narrow G-001 scope | One room and one fixed guardian; no generic framework. |
| 16 | Brain Builder, GPT-5.6 guide, full inspector absent | Explicit non-goals; no such runtime code exists. |

## Automated evidence to date

- Godot 4.6.3 version check: exit 0,
  `4.6.3.stable.official.7d41c59c4`.
- Headless Compatibility editor/import: exit 0; filesystem scan, script-class
  registration, and editor layout all completed. The certificate/AppData
  settings errors are restricted-environment warnings, not project failures.
- Godot 4.6.3 Compatibility deterministic suite: exit 0,
  `G-001 deterministic tests passed: 41 assertions.` It covers identical fresh
  and reset replay, four-direction fixed-step/diagonal movement, thresholds,
  return, evidence, complete reset, wall bounds, and invalid-state recovery.
- Bounded headless Compatibility main scene: exit 0,
  `brAIn G-001 playable room launched`.
- Compatibility Movie Maker render: exit 0, OpenGL 3.3 Compatibility on the
  NVIDIA T550; a 1280×720 frame was inspected. An initial evidence-panel overflow
  and escaping range arcs were corrected, then the rerender was readable.
- Repository validation: 105 checks passed after generated capture media was
  removed; no media asset is retained in the repository.
- `git diff --check`: exit 0 with no output.
- Independent audit: 41 files, zero external media, package manifests, likely
  secrets, network/API code, or temporary files.
- The Windows certificate-store warning remains environmental and does not
  indicate a project parse, test, or launch failure.

## Manual checklist and evidence

Use normal Godot 4.6.3 Compatibility mode, not Recovery Mode:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --editor --path 'C:\Users\User\Documents\brAIn'
```

1. Run `game/main.tscn` and confirm the whole room and evidence panel are readable.
2. Move with both horizontal and vertical controls; confirm diagonal movement is
   not faster than cardinal movement.
3. Hold movement into each wall and confirm the player cannot leave the room.
4. Approach the red protected doorway and observe idle → observe → warn → block.
5. Confirm the amber guardian visibly moves toward the blocking position.
6. Move away and observe return, then idle at the marked post.
7. Note a tick, action, reason, distance, and thresholds in the evidence panel;
   confirm the selected action is marked among candidates and randomness is none.
8. Press `R`; confirm both entities and status reset, then repeat the same route
   and confirm the same state sequence.

The checklist was completed successfully on 2026-07-18.

## Interactive evidence — 2026-07-18

Manually verified in Godot 4.6.3 Compatibility mode:

- the scene launches and renders;
- the room is readable and player/guardian are visually distinct;
- the protected doorway and observation/warning/blocking thresholds are clear;
- the evidence panel is populated;
- at 241.7 px the guardian entered `WARN`, selected `issue_warning`, reported
  `player_inside_warning_range`, and showed the selection among candidates.
- four-direction movement, wall collision, approach through observe/warn/block,
  guardian movement, return-to-post, reset, and repeated interaction all worked
  as intended;
- no debugger warning or error remained after the narrow shadowed-parameter fix.

The debugger reported `SHADOWED_VARIABLE_BASE_CLASS` at `main.gd:174` because
the `_text` parameter `position` shadowed `Node2D.position`. The parameter and
its only use were renamed to `world_position` without changing behaviour. The
post-fix headless editor/import and bounded launch reported no GDScript warning,
parse error, or script error. The post-fix interactive scene also worked as
intended with no errors.

## Completion status

All automated, headless, structural, licensing, secrets, rendered-frame, and
interactive evidence passes. Every G-001 acceptance criterion is satisfied.
The milestone is complete; G-002 was not begun.

## Non-goals and limitations

- The door remains closed; there is no access policy, dialogue, key, trust,
  deception, or configurable guardian.
- The evidence panel shows only the latest record; full inspector/replay UI is
  later work, while the domain retains a bounded record history.
- Collision is intentionally one rectangular authoritative clamp, not a generic
  world collision framework.
- No Brain Builder, GPT-5.6 guide, account, network, backend, telemetry,
  multiplayer, procedural content, or production artwork.

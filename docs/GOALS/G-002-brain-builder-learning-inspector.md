# G-002 — Brain Builder and Learning Inspector

Status: complete (2026-07-20)

## Outcome

The Door Keeper now supports a bounded, configurable guardian and an offline
learning workflow: **Build → Simulate → Experience → Inspect → Improve**. The
simulation remains deterministic and authoritative; explanations consume saved
evidence and never choose actions.

## Implemented acceptance surface

- Three ordered distance ranges, warn/block priorities, a confidence gate, and
  per-run intrusion memory have bounded validation and safe relational repair.
- Balanced, Overprotective, and Easily Distracted presets plus draft/apply and
  restore-default flows are available. Applying changes resets the run; normal
  reset preserves the active configuration.
- Every decision records raw observations, computed candidate scores, selected
  outcome, reason, active configuration, thresholds, and memory flags.
- Student, Teacher, and Professional local explanations are deterministic,
  offline, and grounded in the same record.
- Run snapshots preserve configuration, initial state, transitions, final
  state, warning/block counts, protected-area outcome, and latest evidence.
  Experiments can be saved, pinned as baseline, and compared.
- Learning concepts identify threshold sensitivity and configurations that can
  become overprotective or under-protective.
- The optional GPT-5.6 boundary is disabled by default. It defines the model
  alias, environment credential name, bounded request schema, and mock tests,
  but intentionally includes no production network transport. Local templates
  remain the unconditional fallback.

## Automated evidence

Automated implementation audit on 2026-07-18, using only
`Godot_v4.6.3-stable_win64_console.exe`:

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check Version`
  — exit 0; `4.6.3.stable.official.7d41c59c4`.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G001`
  — exit 0; `G-001 deterministic tests passed: 41 assertions.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G002`
  — exit 0; explicit headless `gl_compatibility`; launch marker followed by
  `G-002 deterministic tests passed: 106 assertions.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check EditorImport`
  — exit 0; filesystem scan completed and `Editor layout ready.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check MainLaunch`
  — exit 0; `brAIn G-002 Brain Builder launched` and bounded after two frames.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate.ps1`
  — exit 0; `Repository validation passed: 223 checks.`
- clean audit-log `Select-String` scan for `SCRIPT ERROR|WARNING:|ERROR:`
  — exit 0; no GDScript warnings or errors.
- `git diff --check` — exit 0; no output.

An invalid standard-graphical-executable attempt was excluded as environmental
test evidence. Its stale PID 39952 was stopped; follow-up inspection found no
Godot process or `.godot` lock/temp/crash artifact. `tools/run-godot-checks.ps1`
now rejects any automation executable not ending in `_console.exe`. An initial
sandboxed editor run also lacked AppData write access; it was superseded by the
clean exit-0 user-level run above and is not project-failure evidence.

The presentation-bearing integration test initially lacked an explicit renderer
flag even though it was intended to be headless. That run is excluded after an
observed environmental graphical crash. The helper now constructs it with both
`--headless` and `--rendering-method gl_compatibility`; the single requested
rerun exited 0; the final expanded suite reached 100 assertions. Repository search found no window-capable
documented command without Compatibility, and the validator enforces this rule.

A separate attempted headless Movie Maker PNG capture included Compatibility
but crashed inside Godot's dummy headless texture storage before producing a
frame. It is invalid environmental evidence, was not retried, and caused no
application change. Its empty audio/log artifacts and all related processes were
removed. Rendered readability remains exclusively in the manual checklist.

On 2026-07-19, the first full human checklist pass found two presentation issues:
item 14 had no clearly visible explanation and `A` conflicted with movement;
item 18 did not visibly confirm baseline pinning. The narrow correction changes
audience selection to `Q`, adds a dedicated bordered explanation area, removes
silent auto-pinning on save, and displays both `#N PINNED` and a pin notice after
`B`. The non-rendering structural suite now covers these states and passes 106
assertions. On 2026-07-20, human Compatibility-mode re-verification passed both
corrected items: `Q` cycled all three visible explanations without moving the
player, `B` visibly pinned the latest baseline, and the Debugger remained free
of warnings and errors. All 20 manual items now have successful evidence.

## Manual validation checklist

Interactive validation is not inferred from headless checks. Using the console
executable with `--rendering-method gl_compatibility` (never Recovery Mode), a
human must record pass/fail and notes for every item:

1. [yes] Launch the project in Godot 4.6.3 Compatibility mode at 1280×720 and
   confirm the Debugger begins with no warning or error.
2. [yes] Press `1`; confirm Brain Builder is readable and clearly distinguishes
   DRAFT from APPLIED configuration.
3. [yes] Select every parameter; confirm its label, value, and concise educational
   description are visible.
4. [yes] Cycle and apply Balanced Guardian; record an evidence point and outcome.
5. [yes] Cycle and apply Overprotective Guardian; replay the same route and record
   a meaningfully earlier/more persistent response.
6. [yes] Cycle and apply Easily Distracted Guardian; replay the same route and
   record a meaningfully later or suppressed response.
7. [yes] Edit one numeric setting with arrows; confirm it cannot exceed visible
   safe bounds and remains DRAFT until `Enter`.
8. [yes] Create an invalid range relationship; apply it and confirm the UI reports
   safe correction and the applied ranges remain block < warning < observation.
9. [yes] Confirm `Enter` applies the entire draft atomically and resets the run.
10. [yes] Trigger intrusion memory, press `R`, and confirm Reset clears run memory,
    evidence, positions, and counters while preserving the applied brain.
11. [yes] Press `Backspace`; confirm documented Balanced defaults are applied and
    the experiment state resets.
12. [yes] Press `2`/`3`; approach, retreat, and challenge the guardian; confirm the
    room remains playable and configured arcs/actions agree.
13. [yes] Press `4`; verify state, player position, distance, memory, randomness,
    candidate scores, thresholds, active configuration, action, reason, and
    interpretation are legible and internally consistent.
14. [yes] Press `Q` through Student, Teacher, and Professional; confirm each local
    explanation is understandable, distinct, evidence-grounded, and does not
    claim consciousness or hidden thought.
15. [yes] Confirm the visible provider remains `LOCAL • OFFLINE`, no API key is
    needed, and no network prompt or request occurs during launch/reset/play.
16. [yes] With no credentials configured, confirm the documented optional-provider
    state falls back locally; do not attempt a paid call because G-002 has no
    production transport.
17. [yes] Press `5`, then `E`; confirm a structured run is saved and the bounded
    saved count changes.
18. [yes] Press `B`; confirm the latest experiment ID is visibly pinned as baseline.
19. [yes] Change/apply one brain parameter, replay the same route, save, press `C`,
    and verify changed settings, transition/action deltas, outcome status, and
    evidence-based conclusion agree with both runs.
20. [yes] Recheck all five numbered modes, controls, provider/audience/baseline
    status, and target-resolution readability; finish with zero Debugger warnings
    or errors and record any environmental limitation separately.

This checklist has direct human Compatibility-mode evidence for every item.
G-002 is complete; stop before G-003.

## Acceptance evidence matrix

| # | Criterion | Current evidence |
|---:|---|---|
| 1–6 | bounded editing, correction, presets, behavioral change, reset/defaults | configuration schema + focused deterministic tests |
| 7–9 | inspector separation, all audiences, three concepts | presentation modes + evidence/explanation/concept tests |
| 10–13 | structured records, baseline, comparison of inputs/behavior/outcome | immutable bounded record/manager tests and JSON sample |
| 14 | complete five-phase loop | numbered presentation modes, bounded launch, and passed interactive checklist items 2–19 |
| 15–19 | offline core, isolated optional provider, fallback, no policy control or automatic calls | no transport, disabled schema boundary, output validation/mock/no-call tests, architecture validator |
| 20–22 | G-001 preserved, checks/headless launch pass | 41-assertion regression, G-002 suite, repository validator, editor/import and two-frame launch |
| 23 | complete manual Compatibility checklist | all 20 steps passed in human Compatibility-mode validation |
| 24 | no GDScript warnings/errors | clean automated log scan and passed manual Debugger confirmation |
| 25–26 | registers/docs accurate; no unregistered additions | asset/dependency scans and mandated document set |
| 27 | no G-003 | roadmap, repository scope, and diff inspection |

# G-003A — Demo UX and Onboarding

Status: complete (2026-07-20)

## Outcome

Make the completed Door Keeper learning slice understandable and reliably
demonstrable by a first-time user without changing deterministic simulation.
This sub-goal stops before export packaging, Devpost copy, video/screenshot
plans, final G-003 audit, or any post-hackathon feature.

## Ranked implementation

Required for submission readiness in this slice:

- four-step, session-local onboarding with skip and Help reopen;
- seven-gate Balanced-to-Overprotective guide driven by real application state;
- explicit edited/applied, baseline/comparison, provider, and feedback states;
- focused regression tests and this human checklist.

Required for demo quality:

- active-tab text markers, clearer Improve/Compare naming, contextual next action;
- readable feedback for edit, apply, correction, reset, defaults, record, pin,
  unavailable comparison, ready comparison, audience, Help, and guide actions;
- plain evidence/rule/threshold/score microcopy and visible offline fallback.

Optional polish deliberately deferred:

- mouse-first widgets, animation, sound, downloaded art/font/icon assets;
- generalized tutorial framework or persistent onboarding account state.

## Implemented behavior

- First launch pauses simulation behind four concise onboarding cards. `Enter`
  or Right advances, `Esc` skips, and `H` reopens Help for the session.
- `G` starts the canonical guide and `Esc` dismisses it. The guide cannot
  advance from button presses alone. It observes applied profile, a recorded
  warn/block decision, Inspect mode, a pinned Balanced experiment, applied
  Overprotective reset, new replay evidence, and a real comparison.
- At 350 px, Balanced observes while Overprotective warns because its documented
  warning range is 420 px. The comparison remains deterministic and evidence-led.
- Draft/apply state uses `[UNAPPLIED EDITS]` or `[DRAFT = APPLIED]` text. Tabs
  use a `>` marker. Baseline and comparison use explicit textual states.
- Local/offline and unavailable GPT-5.6 states remain visible. Generated wording
  still cannot mutate simulation state.

## Automated evidence

Pre-change baseline on 2026-07-20:

- G-001: exit 0; 41 assertions passed.
- G-002: exit 0; 106 assertions passed.

Final automated checkpoint on 2026-07-20:

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G001`
  — exit 0; `G-001 deterministic tests passed: 41 assertions.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G002`
  — exit 0; `G-002 deterministic tests passed: 107 assertions.` The one new
  assertion verifies onboarding exists before the fixture explicitly skips it.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G003A`
  — exit 0; `G-003A demo UX tests passed: 73 assertions.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check EditorImport`
  — exit 0; filesystem/class scan completed and `Editor layout ready.`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check MainLaunch`
  — exit 0; `brAIn G-003A demo UX launched` and bounded after two frames.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate.ps1`
  — exit 0; `Repository validation passed: 265 checks.`
- final Godot log scan for `SCRIPT ERROR|WARNING:|ERROR:` — exit 0; none found.
- GDScript network scan — exit 0; no network transport found.
- secret-like file scan — exit 0; none found.
- temporary/log/media scan — initially found the two stale root-level G-001
  logs created during earlier validation; those exact temporary files were
  removed, then the scan exited 0 with no unexpected files outside `.godot`.
- `git diff --check` — exit 0; no output.

Final autonomous interaction and regression checkpoint on 2026-07-20:

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G003AInteraction`
  — exit 0; Godot 4.6.3, OpenGL 3.3 Compatibility, Windows display server;
  `G-003A autonomous interaction checks passed: 30/30.` Five distinct
  1280x720 frames were captured and inspected. Per-check evidence and
  limitations are in `G-003A-interaction-validation.md`.
- final sequential `G001`, `G002`, `G003A`, `EditorImport`, and `MainLaunch`
  checks — each exit 0; 41, 107, and 73 assertions, `Editor layout ready.`, and
  `brAIn G-003A demo UX launched`.
- repository validator — exit 0; `Repository validation passed: 300 checks.`
- six final logs scanned for `SCRIPT ERROR|WARNING:|ERROR:` — exit 0; zero hits.
- network transport, secret-like file, and product-media scans — exit 0; zero hits.
- `git diff --check` — exit 0; no output.

Automated evidence satisfies state, determinism, regression, offline, copy,
feedback, and boundary criteria. Human readability, clipping/overlap, first-time
comprehension, and visual navigation remain intentionally unclaimed until the
checklist below is executed.

## Prior human Compatibility-mode evidence

Use Godot 4.6.3 through the pinned console executable with
`--rendering-method gl_compatibility`. Record `[yes]` or `[no]`; do not use
Recovery Mode.

1. [y] Fresh launch opens onboarding step 1/4 before simulation movement begins.
2. [y] Step 1 explains that the user designs a deterministic guardian policy.
3. [y] Steps 2–4 accurately explain the five-stage loop, WASD/arrows, `R`, `1–5`,
   `Q`, `E`, `B`, `C`, local/offline operation, `H`, and `G`.
4. [y] `Esc` skips onboarding without trapping input.
5. [y] `H` reopens onboarding at step 1 and it can be completed with Enter/Right.
6. [y] `G` starts the guide; its progress and next action are readable.
7. [y] The guide does not advance from Balanced test until a real warn/block
   decision is recorded.
8. [y] Opening Inspect after that decision advances the evidence-review gate.
9. [y] Pressing `E` alone does not satisfy pinning; `B` pins the recorded Balanced
   run and advances the guide.
10. [y] Applying Overprotective through Build resets the run and advances only
    when that profile is actually active.
11. [y] At the same approximately 350 px evidence point, Balanced observes while
    Overprotective warns, demonstrating a meaningful earlier intervention.
12. [y] Recording the replay and pressing `C` produces a real comparison and
    completes the guide.
13. [y] The comparison conclusion identifies changed thresholds/behavior using
    recorded evidence rather than unsupported narrative.
14. [y] `Esc` dismisses the guide and `G` can restart it; normal modes remain usable.
15. [y] Brain Builder visibly distinguishes `[UNAPPLIED EDITS]` from
    `[DRAFT = APPLIED]`.
16. [y] Apply, invalid correction, reset, restore defaults, experiment record,
    baseline pin, and comparison each show brief readable feedback.
17. [y] Baseline `[none]`/`#N PINNED` and comparison
    `[UNAVAILABLE]`/`[AVAILABLE]` states are unambiguous without colour.
18. [y] Active navigation has a visible `>` marker and numbered keyboard shortcut.
19. [y] Inspector keeps raw evidence/computed values/outcome separate from the
    bordered educational explanation.
20. [y] Student, Teacher, and Professional explanations remain factual when
    cycled with `Q`.
21. [y] Provider status visibly states local offline active and GPT-5.6 unavailable;
    no key or network request is required.
22. [y] All primary keyboard routes (`1–5`, WASD/arrows, `R`, `Q`, `H`, `G`,
    `Esc`, Builder keys, `E/B/C`) remain usable with no navigation trap.
23. [y] At 1280×720 there is no major clipping/overlap; text, feedback, guide,
    onboarding, evidence, and comparison are readable without rapid/timed text.
24. [y] Debugger shows zero GDScript warnings/errors through a complete canonical
    run, immediate guide restart/dismiss, reset, and application exit.

These 24 human results were supplied before the autonomous completion audit.
They are corroborating evidence, not a required action for completion. The
authoritative autonomous audit now attempts 30 checks and records per-check
method, evidence, identifier, result, and limitation in
`docs/GOALS/G-003A-interaction-validation.md`. All 30 passed in the final
Godot 4.6.3 Compatibility-rendered run; no human checklist remains unresolved.

## Acceptance evidence matrix

| Criteria | Evidence |
|---|---|
| 1–3 | focused tests plus autonomous I01–I05 and onboarding capture |
| 4–6 | seven real-state gates plus I06–I14 canonical interaction flow |
| 7–9, 13–14 | I15–I22 state, feedback, navigation, and rendered evidence |
| 10–11 | I23–I24 structured boundary and factual-copy assertions |
| 12, 18–20 | I27–I30 captures/lifecycle plus clean final logs and regressions |
| 15–16 | I25–I26 local fallback and simulation-immutability assertions |
| 17 | final G-001 41/41 and G-002 107/107 assertions |
| 21 | 30-check autonomous record with method/evidence/result/limitation |
| 22 | scope audit: G-003B/C/D and post-hackathon work unstarted |

## Known limitations

- Five 1280x720 Compatibility-rendered captures support layout/readability;
  learning retention and fine typographic taste remain inherently subjective.
- Primary controls are keyboard-first custom-drawn UI rather than mouse-focusable
  native widgets. Focus is conveyed through text markers and current-mode labels.
- Onboarding/guide progress is session-local by design.
- GPT-5.6 remains schema/mock-only and unavailable; local explanations are the
  complete demo path.

G-003A is complete. Stop before G-003B; beginning it requires a separate goal.

# G-003A autonomous interaction validation

Date: 2026-07-20

## Method and command

The real presentation was driven with deterministic `InputEventKey` objects by
`tests/run_g003a_interaction_checks.gd`. The sole rendered run used the pinned
Godot 4.6.3 console executable, the verified Windows Compatibility renderer,
and a self-terminating SceneTree script:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G003AInteraction
```

The helper expanded this to the console executable with
`--rendering-method gl_compatibility --path <repo> --script
res://tests/run_g003a_interaction_checks.gd` and a repository-local log file.
Exit code: `0`.

Runtime evidence:

- Godot `4.6.3.stable.official.7d41c59c4`;
- OpenGL `3.3.0`, NVIDIA `573.44`, renderer `Compatibility`;
- presentation launch marker: `brAIn G-003A demo UX launched`;
- result: `G-003A autonomous interaction checks passed: 30/30.`
- display server: Windows; viewport: 1280x720.

Five ignored validation captures were inspected directly under
`.godot/g003a-interaction`: onboarding, active guide, Inspector, completed
comparison, and edited Builder. They showed a centered readable onboarding
modal, distinct player/guardian/door and threshold arcs, textual active-state
markers, separated evidence/explanation regions, and readable Builder/Compare
states. The first rendered attempt exposed an overflowing guide-completion
toast; its copy was shortened and the final capture confirmed the overlap was
removed.

Final capture SHA-256 values, in the order above:

1. `2c426421fc6e2f799d973ed295a9e558eb1ce72558418c1c2b9ea0e86d8e1e25`
2. `75d1ecc51ac37aca9d2c8e59e8d0112ca8c821414708cce73e9f18890aa7d084`
3. `0b77876f8377e8c13e73bc83daefa5c38369db8eac30ff3adee1261691b6dccd`
4. `c516609e9bc88617455ae81e46fb46e9fc15675647807dd3fa934ebceed7db93`
5. `be8ba4a5f3065b8462b956ed6a9b451927e46b540b127c1f766a4d4d3c35fb70`

## Thirty interaction checks

Every check records its method, exact evidence, test identifier, result, and
limitation. No check depends on a person filling in a checklist.

| ID | Check | Method | Exact evidence | Test identifier | Result | Limitation |
|---|---|---|---|---|---|---|
| I01 | Onboarding opens before simulation | Rendered frame plus state | `01-onboarding.png`; visible step 1/4; `simulation_tick=0` | `run_g003a_interaction_checks.gd::I01` | PASS | Frame supports layout; state proves pause. |
| I02 | Door Keeper purpose is explained | Copy assertion plus frame | `ONBOARDING_STEPS` and onboarding capture | `::I02` | PASS | Comprehension inferred from concise wording. |
| I03 | Real loop and controls are described | Copy assertion | All five stages and documented controls present | `::I03` | PASS | Does not measure recall. |
| I04 | Escape skips onboarding | Scripted key | Escape dismissed and emitted skip feedback | `::I04` | PASS | Godot event, not OS injection. |
| I05 | Help reopens and keyboard completes | Scripted keys | H reopened step 1; Enter/Right completed four cards | `::I05` | PASS | Direct Godot events. |
| I06 | Guide shows progress and next action | Input, frame, state | `02-guide.png`; active at 2/7 with instruction | `::I06` | PASS | Readability supported by capture, not user study. |
| I07 | Decision gate rejects false evidence | State assertion | Button-like field did not advance `balanced_decision` | `::I07` | PASS | Real evidence exercised by I08. |
| I08 | Inspect follows a real decision | Simulation, input, frame | Balanced warning in `03-inspector.png`; guide reached pin gate | `::I08` | PASS | Position set deterministically. |
| I09 | Record and pin remain distinct | Input and state | E saved without advancing; B pinned Balanced #1 | `::I09` | PASS | None. |
| I10 | Overprotective must be applied/reset | Builder input and state | Draft did not advance; Enter applied, reset to tick 0, advanced | `::I10` | PASS | Preset cycling deterministic. |
| I11 | 350 px comparison is meaningful | Paired simulation | Balanced `observe`; Overprotective `issue_warning`; identical position | `::I11` | PASS | Direct state, not real-time movement. |
| I12 | Replay completes comparison | Canonical flow and frame | Experiment #2 vs #1; guide 7/7 in `04-comparison.png` | `::I12` | PASS | Fixed point preserves reproducibility. |
| I13 | Lesson uses recorded evidence | Structured assertion | 7 configuration changes; conclusion says raised warning range applied earlier | `::I13` | PASS | Semantic quality uses bounded vocabulary/provenance. |
| I14 | Guide dismiss/restart is escapable | Keyboard route | Escape dismissed; G restarted; 1-5 reached Improve | `::I14` | PASS | None. |
| I15 | Draft/applied states differ visibly | Edit, state, frame | Builder capture shows DRAFT/APPLIED and `[UNAPPLIED EDITS]` | `::I15` | PASS | Salience inferred from explicit text. |
| I16 | Apply confirms synchronization | Builder input and state | Enter synchronized state; exact apply feedback emitted | `::I16` | PASS | None. |
| I17 | Invalid ranges are corrected visibly | Apply and validation state | Invalid ordering corrected and announced | `::I17` | PASS | Synthetic invalid draft. |
| I18 | Reset preserves applied configuration | Reset and state | Tick reset, profile preserved, feedback explains preservation | `::I18` | PASS | None. |
| I19 | Restore applies Balanced defaults | Builder input and state | Applied and draft profiles Balanced; exact restore feedback | `::I19` | PASS | None. |
| I20 | Record/pin/compare give feedback | Improve input and state | E recorded; B pinned; C ready from recorded evidence | `::I20` | PASS | Duration state-tested, not user-timed. |
| I21 | Availability states are explicit | State and source | Pinned baseline and successful comparison map to textual states | `::I21` | PASS | Available state rendered in comparison capture. |
| I22 | Navigation is not color-only | Source and frames | Active tab includes `>`, number, and label | `::I22` | PASS | No automated OCR. |
| I23 | Evidence and interpretation are separate | Evidence, source, frame | Raw values/outcome precede bordered explanation | `::I23` | PASS | Pixel capture and source jointly prove boundary. |
| I24 | Audience explanations stay factual | Local output assertions | Three non-empty outputs omit anthropomorphic claims | `::I24` | PASS | Bounded evidence/prohibited-claim check. |
| I25 | Offline fallback is active | Adapter, status, state | `local_template`; `ok=true`; state unchanged; GPT unavailable | `::I25` | PASS | Network scan is separate evidence. |
| I26 | Optional GPT cannot mutate simulation | Mock boundary | Synthetic GPT output left snapshot byte-identical | `::I26` | PASS | No hosted request. |
| I27 | Primary keyboard route has no trap | Scripted route | Esc/H/G/1-5/E/B/C/R/Q completed responsively | `::I27` | PASS | WASD covered by G-001. |
| I28 | Frames are 1280x720 | Compatibility capture | Five PNGs exactly 1280x720 | `::I28` | PASS | Resolution alone is not subjective readability. |
| I29 | Rendered states are distinct | Hashes and inspection | Five non-empty distinct frame hashes | `::I29` | PASS | Subtle typography remains subjective. |
| I30 | Rendered lifecycle completes cleanly | Bounded lifecycle | Presentation remained responsive through all scripted states | `::I30` | PASS | External log scan establishes warnings/errors. |

## Residual limitations

- A deterministic interaction test cannot measure learning retention or every
  first-time user's interpretation. The copy/state assertions and rendered
  evidence are strong enough for this bounded prototype.
- Captures prove the specified 1280x720 Windows Compatibility configuration,
  not every display scale, GPU, or operating system.
- Fine typographic taste remains subjective. No submission-critical behavior or
  layout check is unverified.
- No exported build was created or tested because export packaging is outside
  G-003A. The project scene itself is the authoritative runnable artifact.

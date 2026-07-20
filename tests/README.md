# Tests

Run the deterministic G-001 suite with Godot 4.6.3 Compatibility:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --path . --script res://tests/run_g001_tests.gd
```

Repository structure and policy checks remain in `tools/validate.ps1`.

Run the additive G-002 suite with the same pinned engine:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g002_tests.gd
```

This covers safe ranges, presets, applied/reset semantics, deterministic
configured replay, scored policy, intrusion memory, evidence, three explanation
audiences, optional-provider fallback, mock success/failure, concepts, and
experiment baseline comparison. Historical human evidence is recorded in the
completed G-002 goal; future acceptance checks default to autonomous evidence.

Run the G-003A onboarding and canonical-demo UX suite headlessly with the
required Compatibility renderer:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g003a_tests.gd
```

It validates first launch, skip/reopen, real-state guide gates, the deterministic
Balanced-to-Overprotective route, draft/applied and availability states,
feedback, offline fallback, provider immutability, copy, and keyboard escape
routes. It does not claim visual readability.

Run the sole bounded rendered interaction audit only for the final G-003A
checkpoint. It forces Compatibility, drives 30 deterministic interactions,
captures five ignored 1280x720 frames, and quits itself:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G003AInteraction
```

Its per-check report is written to `.godot/g003a-interaction`. The durable final
evidence is recorded in `docs/GOALS/G-003A-interaction-validation.md`.

The G-003B public-input driver sends Godot input events through the scene tree,
moves the player through physics frames, completes the canonical experiment
twice, and checks for state leakage:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G003BDemo
```

It is excluded from the Windows export and has no production entry point.

Run the deterministic G-004 Curiosity Engine suite headlessly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G004
```

It verifies the pre-evidence question/hypothesis contract, all three outcome
classifications, non-punitive and idempotent XP, complete notebook fields,
local persistence, concept unlocks, custom hypotheses, and one next experiment.

The bounded G-004 rendered audit drives the real application through public
Godot input, completes a deliberately contradicted investigation, captures the
evidence-first result, Notebook, Knowledge Graph, and restored notebook, then
removes its test-only persistence file:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G004Interaction
```

Its seven ignored 1280x720 captures and 20-check JSON report are written to
`.godot/g004-interaction`. Both G-004 drivers are excluded from export.

G-005 adds a 33-assertion deterministic suite, a three-investigation public-
input driver, and one bounded Compatibility-rendered audit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G005
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G005Demo
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G005Interaction
```

The drivers verify publication, bounded motion and audio, notebook browsing,
graph navigation, three outcome classes, evidence-derived reflection,
persistence, and six distinct 1280x720 states. Test scripts remain excluded
from export and write fixtures/captures only under `.godot`.

G-006 adds exact journey/report derivation, public navigation/export, and
Compatibility-rendered ending validation:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G006
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G006Journey
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G006Interaction
```

It verifies requested counts, timeline provenance, honest empty-state export,
safe HTML escaping, deterministic report hashing, three-page public
navigation, explicit export, fresh-state restoration, and rendered layout.

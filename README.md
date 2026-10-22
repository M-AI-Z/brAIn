# brAIn

brAIn is an inspectable AI creation sandbox for learning how bounded intelligent
agents make decisions. Learners build an agent, simulate it, enter its world,
inspect structured decision evidence, and improve the design.

The project is being prepared for the OpenAI Build Week Devpost hackathon in the
Education category. Its single initial vertical slice is **The Door Keeper**:
a learner can configure, challenge, inspect, compare, and refine a guard agent
at a doorway. The Curiosity Engine makes every investigation start with
a prediction, reveals evidence before explanation, records discoveries in a
persistent, browsable notebook, and expands a connected evidence-earned
Knowledge Graph. After three investigations, The Scientist's Journey presents
an evidence-derived profile, timeline, final reflection, and local report.

**brAIn doesn't reward being right. It rewards learning why.** Research XP is
earned only for completing a new investigation, comparing evidence, and first
concept unlocks. It is not spendable currency, and repeated clicks or elapsed
time earn nothing.

## Gameplay and investigation

The Door Keeper: configure a guardian, predict its behaviour, then test the prediction and inspect the evidence.

<img src="docs/media/01-playable-environment.png" alt="brAIn Experience view showing the cyan player, amber guardian and protected doorway, with the Balanced Guardian in WARN state." width="1280">

**Playable environment.** The Balanced Guardian warns as the player approaches the protected doorway; the displayed distance is 296 px.

<details>
<summary>Decision Inspector — observations, scores and selected action</summary>

<img src="docs/media/02-decision-inspector.png" alt="brAIn Learning Inspector showing the observed player position, decision scores, thresholds and the selected issue_warning action." width="1280">

The same decision is inspectable: `issue_warning` scores 0.75 versus 0.40 for `observe_player`. Recorded observations and thresholds precede the local educational explanation.

</details>

<details>
<summary>Knowledge Graph — learning from recorded experiments</summary>

<img src="docs/media/03-knowledge-graph.png" alt="brAIn Knowledge Graph showing five of seven concepts unlocked after a recorded comparison of guardian presets." width="1280">

Five of seven concepts are unlocked after recording and comparing the Balanced and Overprotective presets. Progress comes from the recorded investigation.

</details>

Captured from the implemented G006 source state on 22 October 2026 using Godot 4.6.3 stable in Compatibility mode. The core runs offline; the visible hosted-provider indicator remains unavailable. The preset comparison changes several policy parameters. These images demonstrate implemented features, not validated learning outcomes.

## Judge quick start

The fastest path is the packaged Windows x86-64 build. Extract
`brAIn-windows-x64.zip`, run `brAIn.exe`, and follow
`JUDGE_TESTING.md` from the extracted folder. It needs no installer, API key, account, sample
download, network connection, or paid service. Source-project setup remains
documented below.

brAIn addresses one educational problem: fluent AI behavior can look magical
when learners cannot inspect what caused it. The Door Keeper makes one bounded
agent testable. Learners edit its policy, predict behavior, challenge it in a
room, inspect structured observations and scores, then replay the same evidence
under a changed configuration.

The canonical investigation asks whether Overprotective will warn earlier than
Balanced. Players choose or write a hypothesis before simulation. At the same
route, Balanced warns around 300 px and Overprotective around 420 px because its
warning range is larger. The result is classified from evidence—even an
incorrect hypothesis becomes a useful notebook discovery. Generated wording
does not decide any outcome.

## Codex and GPT-5.6 contribution

Codex was used throughout planning, architecture, implementation, deterministic
tests, rendered interaction driving, defect diagnosis, documentation, and
release validation. It accelerated short feedback loops while the human made
the defining product decisions: one Door Keeper slice, deterministic truth,
evidence before interpretation, offline operation, and Windows Compatibility.

GPT-5.6 is represented by a replaceable optional explanation-provider contract,
bounded schema, validation, and mocks. It is disabled and has no production
network transport in this build. The complete experience uses local templates,
and optional model output cannot alter simulation state. No live GPT-5.6 call
is claimed. See `docs/AI_USAGE_DISCLOSURE.md` for the dated record.

## Requirements and launch

- Godot **4.6.3 stable**, the pinned and validated development version.
- PowerShell 5.1+ (`powershell`) or PowerShell 7+ (`pwsh`) for validation.
- No API key, paid service, downloaded asset, or network connection.

Use only the pinned console executable. It can launch the normal editor when
`--headless` is omitted. Open `project.godot` and press **F6/F5**, or run:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --path . --editor
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --path .
```

The exact graphical editor command manually verified on the Windows hackathon
development machine is:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --editor --path 'C:\Users\User\Documents\brAIn'
```

On Windows, Compatibility is the required development renderer for the
hackathon prototype. Always include `--rendering-method gl_compatibility` when
opening the editor from the command line; the startup flag selects the renderer
before project settings are loaded. The project also pins Compatibility with
the native Windows `opengl3` driver as a conservative fallback.

**Compatibility mode is normal development mode on this machine.** It supports
project execution and the normal editor workflow. Godot Recovery Mode is a
troubleshooting tool that disables project execution and other development
features. Recovery Mode was tested successfully, but it is not a project
requirement, must not be used for routine development or acceptance testing,
and must not be configured as the default. The default/standard renderer crash
on this machine is an environmental limitation; it is not attributed to brAIn
application code and does not block development through Compatibility mode.

For a non-visual smoke check:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --editor --path 'C:\Users\User\Documents\brAIn' --quit
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --path 'C:\Users\User\Documents\brAIn' --quit-after 2
```

The first command validates editor initialization/import; the second launches
the configured main scene for two frames.

The launch should show a branded top-down room with a cyan player, amber
guardian, protected red doorway, and five workflow modes. It prints
`brAIn G-006 Scientist's Journey launched`. The headless check verifies startup but
not movement or visual readability.

### Controls and scenario

- **Move:** `WASD` or arrow keys.
- **Reset:** `R` restores player position, guardian position/state, fixed tick,
  decision sequence, evidence log, memory, and counters while preserving the
  applied guardian brain.
- **Modes:** `1` Build, `2` Simulate, `3` Experience, `4` Inspect, `5` Improve.
- **Build:** arrows select/adjust, `P` cycles presets, `Enter` applies, and
  `Backspace` restores and applies defaults.
- **Inspector:** `Q` cycles Student, Teacher, and Professional explanations
  without conflicting with WASD movement.
- **Improve:** `E` saves a run, `B` pins the latest baseline, and `C` compares.
- **Help:** `H` reopens the four-step first-use guide; `Esc` skips it.
- **Research question:** `Y` cycles hypotheses, `T` writes a custom prediction,
  and `Enter` locks it before evidence collection.
- **Investigation:** `G` starts the Balanced-to-Overprotective route or opens
  the next question after a recorded investigation; `Esc` dismisses guidance.
- **Research Lab:** in Improve, `I` shows the current investigation, `N` opens
  the persistent Research Notebook, and `K` opens the Knowledge Graph. In the
  notebook, `,` and `.` browse history; in the graph, Up/Down selects concepts.
  `F` opens The Scientist's Journey after three investigations. Left/Right moves
  between Profile, Timeline, and Final Reflection; `X` exports the local report.

### Canonical demo route

After onboarding, choose or write a hypothesis and press `Enter`, then start the
investigation with `G`. Test Balanced until it warns, inspect the evidence,
record with `E`, pin with `B`, apply Overprotective, replay, then record and
compare with `C`. Improve shows measured evidence before the outcome label and
conclusion. `N` confirms the persistent notebook entry; `K` shows the unlocked
concepts. The result always recommends one controlled next experiment. After
three investigations, `F` opens the journey and `X` exports the self-contained
`user://brAIn-research-report.html` with profile, level, timeline, graph
progress, discoveries, remaining concepts, recommendations, and reflection.

### Local and optional guide modes

The visible provider is **LOCAL • OFFLINE**. It supports every audience and the
complete learning loop with no key, account, service, telemetry, or network.
No evidence leaves the machine.

G-002 also contains a replaceable GPT-5.6 provider contract, minimal structured
request schema, output validation, timeout/output bounds, and mock tests. It is
disabled by default and deliberately has no production HTTPS transport, so it
cannot currently be activated by setting a key. `OPENAI_API_KEY` is only the
documented future environment-variable name; never place a key in this
repository. The exact reviewed integration steps are in `game/adapters/README.md`.
Any future request would incur user-controlled API cost, require one explicit
action, show that displayed structured evidence will be sent, and fall back to
the local provider on missing credentials, timeout, error, or invalid output.

Approach the protected doorway on the right. The guardian deterministically
progresses through **idle → observe → warn → block** as distance thresholds are
crossed. Move away to observe **return**, then idle at its post. The doorway
intentionally remains closed. G-002 configures only the bounded guardian policy;
dialogue, keys, trust, deception, and broader scenarios remain later work.

### Godot version policy

Use Godot 4.6.3 stable for routine development and release validation. Do not
adopt a newer Godot version merely because it opens the project. Before changing
the pin, verify the exact engine version, run the headless editor/import check,
run the configured main scene, run repository validation, inspect warnings and
rendered output using Compatibility, and record the result in the dependency
register and active goal evidence. Keep the version or renderer pin unchanged
if any result is unexplained.

## Validation

From the repository root:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g001_tests.gd
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g002_tests.gd
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g003a_tests.gd
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --rendering-method gl_compatibility --path . --script res://tests/run_g004_tests.gd
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G005
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G005Demo
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G006
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G006Journey
pwsh -NoProfile -File tools/validate.ps1
# Windows PowerShell alternative:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate.ps1
```

The Godot commands exercise G-001 regressions plus configuration validation,
configured replay, evidence, explanations, concepts, provider fallback, and
experiment comparisons. G-004 additionally verifies hypothesis classifications,
non-punitive XP, idempotency, persistence, concept unlocks, and next experiments.
The repository command checks required structure,
domain/presentation boundaries, documentation
invariants, registers, forbidden secret files, network code, and undeclared
media. No API key or network connection is used.

## Build the Windows judge package

After installing the matching official Godot 4.6.3 export templates:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-windows-release.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-windows-release.ps1
```

The first command creates the ignored `builds/brAIn-windows/` directory and
`builds/brAIn-windows-x64.zip`, including judge instructions, licences, notices,
and SHA-256 hashes. The second starts the packaged executable headlessly for two
frames with Compatibility and rejects launch markers, warnings, or errors that
do not match the validated project.

## Repository map

- `game/learning/` — deterministic concepts, explanations, provider contract,
  and bounded experiment comparison.
- `content/` — project-owned scenario, preset, explanation, and comparison samples.

- `game/presentation/` — Godot input, drawing, and evidence presentation.
- `game/simulation/` — deterministic state, guardian policy, and evidence.
- `game/adapters/` — future optional external-model integrations.
- `content/` — future project-owned scenario and learning content.
- `tests/` — automated behavioural tests.
- `tools/` — repository and development utilities.
- `docs/` — product, safety, architecture, hackathon, and goal records.

See `docs/HACKATHON_STRATEGY.md` for the submission approach and
`docs/AI_USAGE_DISCLOSURE.md` for honest AI-use recording. Submission-ready
English copy is in `docs/DEVPOST_SUBMISSION.md`, the narrated route is in
`docs/VIDEO_SCRIPT.md`, and external-account actions are isolated in
`docs/SUBMISSION_HANDOFF.md`. No Codex Session ID, live GPT-5.6 call, external
URL, or submission identifier is fabricated.

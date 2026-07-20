# Judge testing guide

## Fastest path: Windows build

1. Extract `brAIn-windows-x64.zip` on a Windows x86-64 computer.
2. Run `brAIn.exe`. No account, API key, network, installer, or sample download
   is required.
3. If the local graphics environment needs an explicit renderer, launch:

```powershell
.\brAIn.exe --rendering-method gl_compatibility
```

The expected first screen is a four-card onboarding overlay. `Esc` skips it and
`H` reopens it.

## Two-minute research investigation

1. Press `Esc`. Read the research question, press `Y` twice to choose the
   deliberately incorrect “Balanced will warn earlier” hypothesis, then press
   `Enter` to lock it before any evidence is shown.
2. Press `G` to start the investigation. Balanced is already applied. Press `2`, move toward the protected door with
   `WASD` or arrows until the guardian warns, then press `4` to inspect evidence.
3. Press `5`, then `E` to record and `B` to pin the Balanced baseline.
4. Press `1`, press `P` once to load Overprotective, then `Enter` to apply/reset.
5. Press `2`, repeat the same approach, then press `5`, `E`, and `C`.
6. Confirm Improve shows the two trigger distances before `Contradicted by
   Evidence`, explains that contradiction is useful rather than failure, awards
   Research XP for investigation/comparison/concepts, and recommends one next
   experiment.
7. Press `N` to inspect the persistent Research Notebook, then `K` to inspect
   the 5/7 connected Knowledge Graph. Up/Down selects a concept; comma/period
   browse notebook history.

Each completed comparison briefly publishes its evidenced discovery. After
three investigations, press `F` to revisit the deterministic Research
Reflection, which summarizes actual supported, partial, and contradicted
history. This is evidence-derived local copy, not model output.

The ending has three pages. Left/Right moves through Scientist Profile,
Research Timeline, and Final Reflection. Press `X` to export the self-contained
local HTML Research Report. No browser, account, or network service is invoked.

At the same approximately 350 px observation point, Balanced observes while
Overprotective warns. This is deterministic policy behavior, not generated text.

## What to inspect

- Build distinguishes the draft from the applied configuration.
- Simulate shows the protected door, player, guardian, thresholds, selected
  action, reason, candidates, and observed values.
- Inspect separates raw evidence and computed scores from the bordered local
  educational explanation.
- Improve records, pins, and compares bounded runs.
- Every recordable investigation starts with a locked choose-or-write hypothesis.
- Incorrect hypotheses receive explanation and the same investigation XP as
  supported hypotheses; repeated comparison clicks award nothing.
- The local notebook survives a fresh application launch at
  `user://research_notebook.json`.
- `Q` cycles Student, Teacher, and Professional explanations.
- The provider line states local offline is active and GPT-5.6 is unavailable.

## Source-project fallback

Use Godot 4.6.3 stable. On Windows, launch the project with Compatibility:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --path .
```

The project includes deterministic G-001/G-002 suites, a focused G-003A suite,
a two-pass 48-assertion public-input demo driver, a 64-assertion Curiosity
Engine suite, G-005 deterministic and three-flow drivers, and bounded 30-check
legacy plus 20-check G-004, 9-check G-005, and 12-check G-006
Compatibility-rendered interaction audits.

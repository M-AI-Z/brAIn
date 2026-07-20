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

## Ninety-second canonical test

1. Press `Esc`, then `G` to start the guided experiment.
2. Balanced is already applied. Press `2`, move toward the protected door with
   `WASD` or arrows until the guardian warns, then press `4` to inspect evidence.
3. Press `5`, then `E` to record and `B` to pin the Balanced baseline.
4. Press `1`, press `P` once to load Overprotective, then `Enter` to apply/reset.
5. Press `2`, repeat the same approach, then press `5`, `E`, and `C`.
6. Confirm the guide shows `7/7 COMPLETE` and Compare explains that the larger
   warning range allowed earlier intervention.

At the same approximately 350 px observation point, Balanced observes while
Overprotective warns. This is deterministic policy behavior, not generated text.

## What to inspect

- Build distinguishes the draft from the applied configuration.
- Simulate shows the protected door, player, guardian, thresholds, selected
  action, reason, candidates, and observed values.
- Inspect separates raw evidence and computed scores from the bordered local
  educational explanation.
- Improve records, pins, and compares bounded runs.
- `Q` cycles Student, Teacher, and Professional explanations.
- The provider line states local offline is active and GPT-5.6 is unavailable.

## Source-project fallback

Use Godot 4.6.3 stable. On Windows, launch the project with Compatibility:

```powershell
& 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --path .
```

The project includes deterministic G-001/G-002 suites, a focused G-003A suite,
a two-pass G-003B public-input demo driver, and a bounded 30-check
Compatibility-rendered interaction audit.

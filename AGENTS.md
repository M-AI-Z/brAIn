# AGENTS.md

These rules apply to the entire brAIn repository.

## Product boundary

- Preserve the loop: **Build → Simulate → Experience → Inspect → Improve**.
- The only initial vertical slice is **The Door Keeper**.
- G-003A, G-003B, G-004, and G-005 are complete. Do not start another goal or add
  multiplayer, accounts, online services, currencies, inventory, broader
  sandbox/scenario architecture, or post-hackathon features without explicit
  later authorisation.
- Prefer the smallest design needed by the current and next milestone.

## Engineering

- Keep deterministic simulation state and evidence independent from Godot UI,
  animation, and optional model integrations.
- Given the same version, initial state, configuration, and ordered inputs, a
  simulation must produce the same state transitions and evidence.
- Explanations consume structured evidence; they never determine simulation
  truth. Do not describe model output as private chain-of-thought,
  consciousness, feelings, or hidden mental state.
- The core experience must launch and remain educational without an API key.
  External models are optional, replaceable adapters with deterministic local
  fallback behaviour.
- Use Godot 4.6.3 stable as the development baseline. Validate editor import,
  main-scene launch, repository checks, warnings, and rendered output before
  adopting any newer engine version; then update the pin and evidence together.
- On Windows, launch Godot with `--rendering-method gl_compatibility`. Preserve
  Compatibility plus the native `opengl3` Windows driver in `project.godot`
  unless a separately evidenced renderer decision supersedes it.
- Treat Compatibility as normal Windows development mode. Recovery Mode is for
  troubleshooting only: it disables project execution and development features,
  is not acceptable launch evidence, and must not become a project requirement.
  Do not change application code to compensate for the machine-specific
  default-renderer failure.
- Automated checks must invoke only `Godot_v4.6.3-stable_win64_console.exe`.
  Editor/import uses `--headless --editor --path <repo> --quit`; bounded scene
  launch uses `--headless --path <repo> --quit-after 2`. Never automate the
  interactive editor or invoke `Godot_v4.6.3-stable_win64.exe`.
- Keep user agents bounded, resettable, and unable to perform arbitrary host or
  network actions.
- Never commit secrets. Use synthetic fixtures and documented environment
  variable names only.

## Licensing

- Prefer original code/assets, then MIT, Apache-2.0, BSD, ISC, or CC0 sources.
- Before adding any external asset, font, sound, library, plugin, model, or
  dataset, record every field required by `docs/ASSET_REGISTER.md` or
  `docs/DEPENDENCY_REGISTER.md` and update `THIRD_PARTY_NOTICES.md`.
- Reject “free”, personal-use, non-commercial, ripped, or attribution-unknown
  material. Uncertain candidates stay out pending human licence review.
- Document cost and rationale before adding a paid dependency. Keep third-party
  components replaceable.

## Validation

- After meaningful changes run `pwsh -NoProfile -File tools/validate.ps1` (or
  the documented Windows PowerShell alternative).
- When Godot is available, run the documented Compatibility-renderer headless
  launch check. Do not claim visual or manual checks that were not performed.
- Validation is autonomous by default. Do not wait for a human to fill a
  checklist, launch the application, approve routine reversible decisions, or
  report observations. Convert reasonably automatable checks into deterministic
  assertions, scene-level integration, bounded scripted input, Compatibility-
  rendered capture, or exported-build validation as the active goal permits.
- Use only the pinned Godot console executable. Nonvisual automation stays
  headless; every process capable of opening a window must explicitly use
  `--rendering-method gl_compatibility`, terminate predictably, and avoid
  repeated unsupported graphical launches.
- Prefer public application actions and observable state transitions. Any
  test-only driver must remain separate from production behavior, absent from
  the user experience, dependency-free, documented, and removable.
- Classify acceptance evidence as `AUTOMATED`, `HEADLESS`, `RENDERED`,
  `EXPORTED BUILD`, `DOCUMENT REVIEW`, or `UNVERIFIED`. Never label evidence
  human-verified unless a human actually performed and reported it. Captured
  frames can prove visible state, layout, text, clipping, hierarchy, and scene
  changes, but are not human judgment.
- Stop for human input only when credentials/publication, irreversible action,
  material legal uncertainty, an unsafe external installation, or a genuinely
  submission-critical environment limitation cannot be handled defensibly.
  Complete all unaffected work before reporting such a blocker.
- Update the active goal evidence and registers with architectural, content, or
  dependency changes. Correct failures before progressing.

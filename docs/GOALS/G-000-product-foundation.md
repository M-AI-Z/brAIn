# G-000 — Product Foundation

**Status: complete (2026-07-18).** Stop before G-001 gameplay.

## Outcome

A launchable Godot 4 project with a branded placeholder, coherent product and
hackathon documentation, durable engineering/licensing rules, complete
registers, and automated repository validation.

## Acceptance-criterion audit

| # | Criterion | Status | Concrete evidence |
|---|---|---|---|
| 1 | Godot 4 project opens and launches successfully | Verified | Godot 4.6.3 Compatibility editor opened normally; headless editor/import and main-scene checks exited 0. |
| 2 | Placeholder visibly identifies brAIn | Manually verified | `main.tscn` loaded and rendered correctly; the interactive screen visibly displayed the brAIn foundation placeholder. |
| 3 | Repository structure is understandable | Verified | `README.md` repository map plus presentation, simulation, adapters, content, tests, tools, docs, decisions, and goals folders. |
| 4 | Product, learning, safety, architecture, and hackathon documents agree | Verified | Audit found one shared loop, evidence boundary, bounded-agent model, offline fallback, and Door Keeper scope. Validator enforces key invariants. |
| 5 | The Door Keeper is the only initial vertical slice | Verified | Stated in `AGENTS.md`, product vision, design principles, learning framework, architecture, roadmap, and hackathon strategy. |
| 6 | Deterministic simulation evidence is separate from GPT-5.6 explanation | Verified | `docs/ARCHITECTURE.md` assigns truth to the presentation-independent deterministic core; explanations consume immutable structured evidence through local or optional GPT-5.6 adapters. |
| 7 | Offline/no-API fallback is documented | Verified | Local deterministic explanation templates are the default; README requires no API key or network. |
| 8 | Licensing registers/notices exist with usable schemas | Verified | `THIRD_PARTY_NOTICES.md`, `docs/ASSET_REGISTER.md`, and `docs/DEPENDENCY_REGISTER.md` include current inventories and required provenance/licence fields. |
| 9 | No unverifiable third-party asset is included | Verified | Asset/media audit found none; placeholder uses original project files, Godot controls, colours, and built-in font. |
| 10 | No API key or paid service is required | Verified | Dependency and secret audits found no integration, key, credential, paid service, or network launch requirement. |
| 11 | Automated validation detects missing required files and malformed structure | Verified | `tools/validate.ps1` checks required files/directories, Godot entry point and renderer pins, documentation invariants, registers, G-001 boundary, secret-like files/assignments, and undeclared media. |
| 12 | All available automated validation passes | Verified | Repository validator passes 65 checks; `git diff --check` passes. |
| 13 | Unavailable Godot/manual checks are identified | Verified | No required launch or visual check remains unavailable. The default/standard renderer is a documented machine limitation; normal Compatibility validation passed. |
| 14 | G-001 is fully defined but not implemented | Verified | `docs/GOALS/G-001-walking-simulation.md` defines outcome, scope, acceptance criteria, and non-goals; simulation folder contains no `.gd` or `.cs` implementation. |

## Engine and interactive evidence

- Version command exited 0 and reported
  `4.6.3.stable.official.7d41c59c4`.
- Required graphical editor command:

  ```powershell
  & 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --rendering-method gl_compatibility --editor --path 'C:\Users\User\Documents\brAIn'
  ```

- Manual interactive validation: the normal graphical editor opened,
  `main.tscn` loaded and rendered correctly, and the brAIn foundation placeholder
  was visibly displayed.
- Recovery Mode was tested successfully but is not normal development or
  acceptance evidence. It disables project execution and other development
  features and is not configured as a project requirement.
- The default/standard-renderer crash is environmental, not caused by brAIn
  application code. Compatibility is the required Windows development renderer
  and removes that limitation as a project blocker.

## Automated evidence

- Headless editor/import with Godot 4.6.3,
  `--rendering-method gl_compatibility`, and `--quit`: exit 0; project
  initialization and editor layout completed.
- Headless main scene with Godot 4.6.3,
  `--rendering-method gl_compatibility`, and `--quit-after 2`: exit 0; printed
  `brAIn G-000 foundation launched`.
- Restricted-environment certificate/AppData editor-settings warnings did not
  report project parse, import, or launch failure.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate.ps1`:
  passed all 65 checks.
- `git diff --check`: passed.

## Completion conclusion

All G-000 acceptance criteria have concrete evidence. No required manual check
is outstanding, no external asset or secret is present, and no application-code
workaround was introduced for the environmental renderer issue. G-001 is ready
for an explicit future goal transition but has not been implemented.

# Architecture Decision Records

Create `NNNN-short-title.md` for decisions that constrain later work. Include:
status, date, context, decision, alternatives, consequences, validation, and any
licensing or safety impact.

G-000 baseline decisions are currently small and reversible:

- Godot-native controls/default font avoid external asset dependencies.
- The core will be deterministic and presentation-independent.
- Explanations consume structured evidence through an interface; local templates
  are the default and GPT-5.6 is an optional future adapter.
- PowerShell provides the initial dependency-free repository validator.
- Godot 4.6.3 Compatibility with native Windows OpenGL 3 is the current Windows
  development baseline. Recovery Mode remains troubleshooting-only and is not
  configured because it disables project execution and development features.

Promote a baseline decision to its own record when it changes or gains a costly
trade-off.

- `0001-g001-deterministic-guardian-boundary.md`
- `0002-g002-evidence-first-learning-boundary.md`
- `0003-g002-bounded-experiment-records.md`
- `0004-g003a-state-observed-guide.md`
- `0005-g004-evidence-earned-progression.md`
- `0006-g005-evidence-bound-wonder.md`
- `0007-g006-local-scientist-report.md`

# Tools

Run `pwsh -NoProfile -File tools/validate.ps1` from the repository root to
validate the repository structure and key project invariants. With Windows
PowerShell, use `powershell -NoProfile -ExecutionPolicy Bypass -File
tools/validate.ps1`.

The validator enforces the deterministic domain/learning boundaries, required
evidence fields, guardian states, G-001/G-002 coverage markers, controls,
renderer pin, secrets policy, no-network rule, and zero external media.

`run-godot-checks.ps1` guards the pinned Windows automation path. It refuses any
executable whose name does not end in `_console.exe` and provides `Version`,
`G001`, `G002`, `G003A`, `G003BDemo`, `G004`, `G005`, `G005Demo`, `G006`,
`G006Journey`, the four bounded interaction audits, `EditorImport`, and
`MainLaunch` checks. Interaction
checks are the only non-headless options: all force Compatibility, capture
bounded evidence, and terminate themselves.

The G-002 check remains headless and also forces `gl_compatibility` because its
structural integration test instantiates presentation resources. Any future
windowed check must be bounded and include the same renderer flag.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check EditorImport
```

Create and validate the Windows judge package after the matching official 4.6.3
export templates are installed:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-windows-release.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-windows-release.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate-submission.ps1
```

The build script refuses a non-console Godot executable, exports headlessly with
Compatibility, packages judge instructions and notices, and records SHA-256
hashes. The test script launches only the generated executable, headlessly and
for two frames, then scans its log for the expected marker and zero warnings.
The submission validator reruns repository policy checks, verifies release-file
and ZIP contents against the SHA-256 manifest, rejects unresolved TODO/TBD text,
and confirms that only the five external-account placeholders remain.

# G-003B — Submission readiness

Status: complete (2026-07-20)

## Outcome

A reproducible Windows x86-64 test build and every local OpenAI Build Week
submission artifact that does not require an external account are complete.
The Door Keeper remains the only product slice; G-003C, publication, and
post-hackathon features were not started.

## Acceptance criteria

Each criterion has exactly one evidence classification. No result is described
as human-verified.

| # | Criterion | Class | Result | Evidence |
|---|---|---|---|---|
| 1 | Windows x86-64 release export is reproducible | `EXPORTED BUILD` | PASS | `tools/build-windows-release.ps1`; 104,615,752-byte executable and 36,134,546-byte ZIP |
| 2 | Exported executable launches the main scene cleanly | `EXPORTED BUILD` | PASS | Headless and rendered Compatibility launches both exited 0 and printed `brAIn G-003A demo UX launched` |
| 3 | ZIP includes instructions, licence, notices, and hashes | `DOCUMENT REVIEW` | PASS | Five expected ZIP entries; every payload hash verified against `SHA256SUMS.txt` |
| 4 | Judges need no account, key, network, or rebuild | `DOCUMENT REVIEW` | PASS | `docs/JUDGE_TESTING.md` and packaged build |
| 5 | README is judge-focused and states the truthful Codex/GPT-5.6 boundary | `DOCUMENT REVIEW` | PASS | `README.md` |
| 6 | Devpost-ready English project copy covers features and functionality | `DOCUMENT REVIEW` | PASS | `docs/DEVPOST_SUBMISSION.md`; only five explicitly external placeholders remain |
| 7 | Demo script is under three minutes, narrated, and covers product, Codex, and GPT-5.6 | `DOCUMENT REVIEW` | PASS | `docs/VIDEO_SCRIPT.md`; scripted maximum 2:55 |
| 8 | No unlicensed media, dependency, secret, or application network transport was added | `AUTOMATED` | PASS | 343-check validator; secret and GDScript-network scans both returned zero hits; registers/notices reviewed |
| 9 | Deterministic, headless, rendered, and repository regressions pass | `AUTOMATED` | PASS | 256 assertions across G-001/G-002/G-003A/G-003B, 30/30 rendered checks, import/launch, and zero warning/error log hits |
| 10 | External-account actions are isolated in one short handoff | `DOCUMENT REVIEW` | PASS | `docs/SUBMISSION_HANDOFF.md` |

## Export provenance and artifacts

The official Godot 4.6.3 export-template archive was downloaded from the Godot
GitHub release, then verified before three entries were installed into the
versioned user template directory:

- archive size: `1,255,918,323` bytes;
- archive SHA-256: `3fbe2c0e2dec9d537ab9ec97bcf8da91dcf23357fc51f67092dd068d839290a8`;
- installed entries: `version.txt`, `windows_debug_x86_64.exe`, and
  `windows_release_x86_64.exe` under `4.6.3.stable`.

Final local release:

- `builds/brAIn-windows/brAIn.exe` — `104,615,752` bytes;
- `builds/brAIn-windows-x64.zip` — `36,134,546` bytes;
- ZIP SHA-256:
  `1f1f09572a04f43c106a21615b7311f9f7cc792289b2ee86ab1dda8d90ff0729`.

The export log stored only product content and the original registered icon;
`tests`, `tools`, and `docs` are excluded from the embedded project. Judge
instructions, licence, notices, and their manifest are copied beside the
executable after export.

## Final command evidence

All Godot commands resolved to
`C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe`
or to the packaged executable where explicitly stated.

| Command | Exit | Exact result |
|---|---:|---|
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-windows-release.ps1` | 0 | Clean release export; ZIP hash above |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-windows-release.ps1` | 0 | `EXPORTED_BUILD_LAUNCH=PASS` |
| `brAIn.exe --rendering-method gl_compatibility --quit-after 2 --log-file .godot/automation-exported-rendered.log` | 0 | OpenGL 3.3 Compatibility on NVIDIA T550; launch marker present |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check G001` | 0 | 41 assertions |
| same helper with `-Check G002` | 0 | 107 assertions |
| same helper with `-Check G003A` | 0 | 74 assertions |
| same helper with `-Check G003BDemo` | 0 | 34 assertions; two complete fresh-state public-input flows |
| same helper with `-Check G003AInteraction` | 0 | 30/30 Compatibility-rendered checks; five 1280x720 captures |
| same helper with `-Check EditorImport` | 0 | Headless editor/import completed |
| same helper with `-Check MainLaunch` | 0 | Bounded headless main-scene launch marker present |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate-submission.ps1` | 0 | 343 repository checks; ZIP/manifests valid; five external placeholders |
| automation-log scan for `SCRIPT ERROR\|WARNING:\|ERROR:` | 0 | 11 logs scanned; zero hits |
| repository secret and GDScript-network scan | 0 | zero secret hits; zero network-transport hits |
| `git diff --check` | 0 | no reported whitespace errors |
| repository-wide trailing-whitespace scan | 0 | 69 text files scanned; zero hits |

PowerShell 7's `pwsh` command is not installed on this Windows machine, so the
documented Windows PowerShell alternative was used. Two sandbox-restricted
runs emitted certificate-store/profile access errors and were discarded; the
identical commands were rerun with normal user-profile access and only the clean
exit-0 logs above count as evidence.

The repository initially had no tracked baseline, so a 69-file text scan was
also run and found zero trailing-whitespace hits after three historical
Markdown hard breaks were normalized. The validated tree was then recorded as
the initial local commit; the post-commit working tree and `git diff --check`
are clean.

## External-only actions

The remaining account, identity, consent, voiceover/publication, and submission
actions are listed only in `docs/SUBMISSION_HANDOFF.md`. They remain unclaimed.

# G-004 — The Curiosity Engine

Status: complete (2026-07-20)

## Mission result

The Door Keeper now treats learning as progression. A fresh player must commit
to a chosen or written hypothesis before simulation evidence appears, completes
a controlled Balanced-to-Overprotective investigation, sees evidence before
classification, records the discovery in a persistent Research Notebook,
unlocks an expandable AI-concept graph, earns only learning-derived Research
XP, and receives one controlled next experiment.

**brAIn doesn't reward being right. It rewards learning why.** The final
rendered route deliberately chooses an incorrect hypothesis and demonstrates
that contradiction is useful evidence rather than failure.

## Acceptance audit

Each criterion has exactly one evidence classification. No result is described
as human-verified.

| # | Criterion | Class | Result | Authoritative evidence |
|---|---|---|---|---|
| 1 | A research question and choose-or-write hypothesis gate precede every recordable investigation | `RENDERED` | PASS | R01–R04: question at tick 0; public `T` text entry; chosen opposite prediction; Enter lock before simulation |
| 2 | Evidence appears before classification and educational explanation | `RENDERED` | PASS | R06/R11 and `03-evidence-first.png`/`04-investigation-result.png`; source-order assertion |
| 3 | Outcomes are Supported, Partially Supported, or Contradicted by Evidence and explain why | `AUTOMATED` | PASS | G-004 domain suite exercises all three exact values against real simulation records |
| 4 | Incorrect hypotheses are never punished | `AUTOMATED` | PASS | Supported and contradicted fresh investigations receive identical XP; R10 renders “useful discovery, not a failure” |
| 5 | Persistent notebook records question, hypothesis, evidence, conclusion, concepts, XP, and next experiment | `RENDERED` | PASS | R14/R17/R18; fresh presentation instance restores one complete entry and 55 XP from local JSON |
| 6 | Knowledge Graph expands only through evidenced concepts | `RENDERED` | PASS | R15 and `06-knowledge-graph.png`; five of seven nodes unlocked, two unrelated nodes visibly locked |
| 7 | XP comes only from new investigation, comparison, and first unlocks | `AUTOMATED` | PASS | 20 + 10 + 5×5 = 55; duplicate comparison awards zero; two runs total 85 because concepts unlock once; clicks/time have no award path |
| 8 | Every investigation recommends exactly one meaningful next experiment | `AUTOMATED` | PASS | Each completed result has one non-empty single recommendation tied to overprotection evidence |
| 9 | Generic success language is replaced by researcher language | `DOCUMENT REVIEW` | PASS | Visible copy uses question, prediction, evidence logged, investigation recorded, discovery, revision, notebook, and next experiment |
| 10 | Determinism, replay, inspection, offline operation, legacy behavior, Compatibility rendering, and export remain clean | `AUTOMATED` | PASS | 286 deterministic assertions, 48 two-pass public-input assertions, 50 rendered checks, import/launch, release export, packaged launches, and zero warning/error log hits |

No acceptance criterion is unverified.

## Implemented boundary

- `research_engine.gd` owns the bounded question, selected/custom hypothesis,
  evidence assessment, exact outcome language, and next experiment.
- `research_notebook.gd` persists at most 50 completed investigations to
  `user://research_notebook.json`; duplicate IDs cannot award XP.
- `knowledge_graph.gd` defines seven Door Keeper concept nodes with visible
  prerequisites and unlock state.
- `door_keeper_simulation.gd` now preserves first-warning and first-block
  evidence so a later BLOCK cannot be mislabeled as the warning trigger.
- Presentation shows Investigation, Notebook, and Knowledge views under Improve;
  `I`, `N`, and `K` navigate them.
- Test drivers use isolated temporary notebook paths, remove their fixtures,
  remain outside production behavior, and are excluded from export.

No multiplayer, account, online service, telemetry, spendable currency, loot,
inventory, time-play reward, new scenario, or broader sandbox architecture was
added. Simulation truth and optional-model boundaries are unchanged.

## Exact final commands and results

All Godot helper commands resolved to the pinned
`C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe`.

| Command | Exit | Result |
|---|---:|---|
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1 -Check Version` | 0 | `4.6.3.stable.official.7d41c59c4` |
| same helper with `-Check G001` | 0 | 41 assertions |
| same helper with `-Check G002` | 0 | 107 assertions |
| same helper with `-Check G003A` | 0 | 74 assertions |
| same helper with `-Check G004` | 0 | 64 assertions |
| same helper with `-Check G003BDemo` | 0 | 48 assertions; two complete public-input investigations; no state leakage |
| same helper with `-Check G003AInteraction` | 0 | 30/30 legacy rendered checks |
| same helper with `-Check G004Interaction` | 0 | 20/20 G-004 rendered checks; seven captures; fresh-instance persistence |
| same helper with `-Check EditorImport` | 0 | headless editor/import completed |
| same helper with `-Check MainLaunch` | 0 | bounded launch printed `brAIn G-004 Curiosity Engine launched` |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-windows-release.ps1` | 0 | Windows x86-64 export and ZIP created |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-windows-release.ps1` | 0 | `EXPORTED_BUILD_LAUNCH=PASS` |
| `brAIn.exe --rendering-method gl_compatibility --quit-after 2 --log-file .godot/automation-exported-rendered.log` | 0 | OpenGL 3.3 Compatibility, NVIDIA T550, G-004 marker |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate.ps1` | 0 | 423 repository checks |
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/validate-submission.ps1` | 0 | archive/manifest valid; five external placeholders; 283 narration words |
| secret and GDScript-network `rg` scans | 0 | zero secret hits; zero application network-transport hits |
| repository-wide trailing-whitespace scan | 0 | 76 text files; zero hits |
| `git diff --check` | 0 | no whitespace errors |

Final automation-log scan: 13 logs, zero `SCRIPT ERROR`, `WARNING:`, or
`ERROR:` hits.

## Rendered evidence

The bounded Windows Compatibility run captured seven distinct 1280×720 PNGs in
`.godot/g004-interaction`: question, contradicted hypothesis, evidence-first
Inspector, investigation result, Notebook, Knowledge Graph, and restored
Notebook. SHA-256 values in that order:

1. `2b2ee01972a0442d24ff52a388fd8143f680639503f1c79803497bc16dee77f6`
2. `794d67065bf53648f39587d5837142c3b32a71aa5c6c49effa527988becac62a`
3. `8c2fc28a03afc99c3a0bf5483b064dd93f2ef4f9c78ae4308d74829b7f4ee92c`
4. `161ebbaefff90c5a54161a0b8ca4b2653c903adfe82c9f5c2a4157c7ec5e770f`
5. `e3878d92b5dbea4d9418a6758875a4778c7d76288df808f448590645f3cbd459`
6. `29b01cf3e6232e9f83eb76d8b5ef5fbbbf91f525279c42d87c7dc64b29e992da`
7. `86bb3f045fae141c39d18c0d448071b8c80d27754cb144f672211d57c0965114`

The recorded public route measured first warning at 299.0 px for Balanced and
419.0 px for Overprotective. The intentionally opposite hypothesis was
classified `Contradicted by Evidence`, recorded 55 XP, unlocked five concepts,
recommended lowering only the warning range by 50 px, and survived a fresh
application instance.

## Release artifact

- executable: `builds/brAIn-windows/brAIn.exe`, `104,635,752` bytes, SHA-256
  `eb79cb9b41a6e4a5816adc49932fd191c288f5db9164edd2e5f22f41e12a8ec2`;
- archive: `builds/brAIn-windows-x64.zip`, `36,154,230` bytes, SHA-256
  `739ea8f2e0d5b48ee3af00881514b91e588ae8943952f9b2a0669ef7235b6891`.

The export log contains the three G-004 learning scripts and no test driver,
tool, or internal documentation. The application remains fully offline and
uses the required Windows Compatibility renderer.

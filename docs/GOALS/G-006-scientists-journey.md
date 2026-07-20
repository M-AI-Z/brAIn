# G-006: The Scientist's Journey — completion record

Completed 2026-07-20. No later goal or post-hackathon feature was started.

## Implemented outcome

- A deterministic Scientist's Journey derived only from the Research Notebook.
- Exact counts for investigations, hypotheses, all three outcomes, concepts,
  Research XP, and paired evidence records.
- A chronological Question → Hypothesis → Evidence → Conclusion → Concept
  Unlock timeline for every stored investigation.
- A descriptive evidence-earned Research Level and intellectual-growth summary.
- Key discoveries, remaining catalog concepts, and future notebook recommendations.
- A three-page ending: Scientist Profile, Research Timeline, Final Reflection.
- Explicit `X` export to a self-contained, escaped, local HTML Research Report.
- A calm final message centered on curiosity, revision, and improved reasoning.

## Acceptance audit

| Requirement | Classification | Evidence | Result |
|---|---|---|---|
| Every player receives a Journey without fabrication | AUTOMATED | Zero-entry report contains zero investigations and an invitation to begin; mixed-history counts and timeline values match source fixtures exactly | PASS |
| All requested statistics are summarized | RENDERED | `01-scientist-profile.png`; 3 investigations, 3 hypotheses, 1/1/1 outcomes, 5 concepts, 115 exact XP, 6 evidence records | PASS |
| Understanding evolution is personalized | AUTOMATED / RENDERED | Mixed confirmed/qualified/challenged history produces the visible evidence-specific evolution paragraph | PASS |
| Timeline is chronological and complete | RENDERED | `02-research-timeline.png`; three numbered rows and five required stages | PASS |
| Timeline comes from each investigation | AUTOMATED | All three milestones assert both exact trigger distances; fields map directly from entry dictionaries | PASS |
| Polished local Research Report exports | HEADLESS | Public `X` action exports HTML; report contains profile, level, journey, timeline, graph progress, discoveries, remaining concepts, recommendations, reflection | PASS |
| Export is safe, local, and deterministic | AUTOMATED | Empty history exports honestly; notebook HTML escaped; repeated export SHA-256 identical; no network code | PASS |
| Final Reflection celebrates scientific growth | RENDERED | `03-final-reflection.png`; calm closing values revision and continually improved understanding | PASS |
| Journey restores accurately | RENDERED | `04-journey-restored.png` SHA-256 exactly equals initial profile capture | PASS |
| Determinism, replay, inspection, offline behavior remain intact | HEADLESS / EXPORTED BUILD | 356 focused assertions, 101 public-input assertions, clean import/main launch, Windows export and packaged launch | PASS |

## Generated example

For a notebook with one Supported, one Partially Supported, and one
Contradicted investigation, five concepts, six paired evidence records, and 115
XP, the derived ending says:

> Your evidence did not always agree with your predictions—and you kept
> investigating. You learned that revision is progress, not defeat. Great
> researchers are not defined by always being right. They are defined by
> continually improving their understanding. That is how AI research progresses.

The report example used for validation is generated only under `.godot` and is
not shipped as a fabricated player achievement.

## Final validation

All Godot checks used the pinned console executable through
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-godot-checks.ps1
-Check <name>`.

| Command/check | Exit | Result |
|---|---:|---|
| `-Check Version` | 0 | `4.6.3.stable.official.7d41c59c4` |
| `-Check G001` | 0 | 41 assertions |
| `-Check G002` | 0 | 107 assertions |
| `-Check G003A` | 0 | 74 assertions |
| `-Check G003BDemo` | 0 | 48 public-input assertions; two complete flows |
| `-Check G004` | 0 | 64 assertions |
| `-Check G005` | 0 | 33 assertions |
| `-Check G005Demo` | 0 | 32 public-input assertions; three complete flows |
| `-Check G006` | 0 | 37 journey/report assertions |
| `-Check G006Journey` | 0 | 21 public-input journey/export assertions |
| `-Check G006Interaction` | 0 | OpenGL 3.3 Compatibility; 12/12 rendered checks |
| `-Check MainLaunch` | 0 | bounded launch; G-006 marker; clean log |
| `-Check EditorImport` | 0 | all scripts/scenes imported; clean output |
| `tools/validate.ps1` | 0 | 511 repository checks |
| `tools/build-windows-release.ps1` | 0 | Windows x64 executable and ZIP |
| `tools/test-windows-release.ps1` | 0 | packaged build bounded launch and clean G-006 log |
| `tools/validate-submission.ps1` | 0 | final submission audit |
| `git diff --check` | 0 | no whitespace errors |

Focused deterministic suites total 356 assertions; public-input drivers total
101. Rendered G-006 evidence hashes:

| Artifact | SHA-256 |
|---|---|
| `01-scientist-profile.png` | `cf0612f55c59674c05da5b76b41b7681d7d33fa2b43fcbbaf243de81c72b4ddc` |
| `02-research-timeline.png` | `32ed02183715e2a6c8a4471d879998f247db19e05d8f9fe3503a762c654ede53` |
| `03-final-reflection.png` | `627418734d9a904029412ce9ad4f97704b7497556042cf3c2cd8959a0c4efff5` |
| `04-journey-restored.png` | `cf0612f55c59674c05da5b76b41b7681d7d33fa2b43fcbbaf243de81c72b4ddc` |
| Generated `g006-rendered-report.html` | `83e6d644d5fee43e520e8796de0976d4f42d3d20cd629b8f3255fc8474d93e41` |
| Headless-browser report rendering | `382e70a8d065a2b86c80a0de9aa3cd45315dde03862c6eaa3b1c114659f7b406` |

The current `builds/brAIn-windows-x64.zip` SHA-256 is
`08480e3d93df0a2ad804e6d1082c69119392f5b797952f62c87fd4658efbe8f5`.

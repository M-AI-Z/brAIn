# Asset Register

Every image, font, sound, animation, 3D model, texture, icon, and other media
must be registered **before** addition. “Free” is not a licence.

## Required schema

| ID | Name/version | Type | Creator | Source URL | Exact licence | Licence URL/text | Retrieved (YYYY-MM-DD) | Local path/use | Modified? | Attribution/redistribution requirements | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|

## Current entries

| ID | Name/version | Type | Creator | Source URL | Exact licence | Licence URL/text | Retrieved (YYYY-MM-DD) | Local path/use | Modified? | Attribution/redistribution requirements | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|
| AST-001 | brAIn geometric icon v1 | SVG application icon | brAIn project, created with Codex under entrant direction | Original in repository; no external source | Project MIT licence | `LICENSE` | 2026-07-20 | `game/assets/brain-icon.svg`; project and Windows executable icon | Original, not modified from third-party work | None beyond project licence | Approved original asset |
| AST-002 | Laboratory ambience and discovery cue v1 | Procedurally generated audio | brAIn project, created with Codex under entrant direction | Original algorithm in repository; no external source or sample | Project MIT licence | `LICENSE` | 2026-07-20 | `game/presentation/laboratory_audio.gd`; runtime-generated WAV streams | Original synthesis code; no third-party work | None beyond project licence | Approved original asset |
| AST-003 | brAIn G006: Playable environment (2026-10-22) | Original runtime screenshot, PNG 1280x720 | brAIn project; automated capture under Maaz Murtaza's direction | Local capture of existing project commit `29aff98b1662`; no external artwork | Existing project MIT licence; no licence change | `LICENSE`; `THIRD_PARTY_NOTICES.md`; capture review notes | 2026-10-22 | `docs/media/01-playable-environment.png`; README demonstration | Unmodified viewport pixels; no crop or retouch | Preserve existing project and engine notices; no third-party media or font files added | Approved original capture; publication authorised 2026-10-22 |
| AST-004 | brAIn G006: Inspecting a decision (2026-10-22) | Original runtime screenshot, PNG 1280x720 | brAIn project; automated capture under Maaz Murtaza's direction | Local capture of existing project commit `29aff98b1662`; no external artwork | Existing project MIT licence; no licence change | `LICENSE`; `THIRD_PARTY_NOTICES.md`; capture review notes | 2026-10-22 | `docs/media/02-decision-inspector.png`; README demonstration | Unmodified viewport pixels; no crop or retouch | Preserve existing project and engine notices; no third-party media or font files added | Approved original capture; publication authorised 2026-10-22 |
| AST-005 | brAIn G006: Learning from experiments (2026-10-22) | Original runtime screenshot, PNG 1280x720 | brAIn project; automated capture under Maaz Murtaza's direction | Local capture of existing project commit `29aff98b1662`; no external artwork | Existing project MIT licence; no licence change | `LICENSE`; `THIRD_PARTY_NOTICES.md`; capture review notes | 2026-10-22 | `docs/media/03-knowledge-graph.png`; README demonstration | Unmodified viewport pixels; no crop or retouch | Preserve existing project and engine notices; no third-party media or font files added | Approved original capture; publication authorised 2026-10-22 |

No external assets are present. Audio samples are synthesized deterministically
at runtime and are not stored or downloaded. The interface otherwise uses
original scene/scripts, rectangles, circles, lines, polygons, solid colours,
and Godot's built-in fallback font. These code-drawn primitives introduce no
separately distributed media asset.

The Brain Builder, inspector, comparison view, provider status, workflow tabs,
and registered original icon add no downloaded media.

Candidates with uncertain commercial or redistribution rights must be listed in
planning notes as **human review required** and must not enter the repository.

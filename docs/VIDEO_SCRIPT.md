# Public demo video script — maximum 2:55

This script satisfies the official requirement for a public YouTube video under
three minutes with audio covering the working project, Codex, and GPT-5.6. Use
voiceover only; add no music, third-party footage, logos, fonts, or other media.
Capture the verified Windows build in Compatibility mode at 1280x720.

## Recording route

Before recording, start a fresh build and keep the mouse pointer outside the
game. Use the exact actions below. If a live route fails, stop and record again;
do not edit around an unexplained state.

| Time | Screen/action | Voiceover |
|---|---|---|
| 0:00–0:18 | Onboarding card 1, then advance to loop card | "AI often looks magical because we see an answer but not the rules and evidence behind it. brAIn is an inspectable AI creation sandbox. This first scenario, The Door Keeper, teaches learners to build, challenge, inspect, and improve one bounded agent." |
| 0:18–0:34 | Complete onboarding; show room and five tabs | "The loop is Build, Simulate, Experience, Inspect, Improve. The room, protected doorway, player, guardian, and observation, warning, and blocking thresholds are all visible. Every decision is deterministic and resettable." |
| 0:34–0:55 | Press G; show Balanced in Build, then Simulate | "I will run a controlled experiment. Balanced Guardian is applied first. Configuration is explicit, and draft edits are visibly separate from the applied policy. The guide advances from application state, not from clicking Next." |
| 0:55–1:15 | Approach until warning; open Inspect | "At 250 pixels the policy issues a warning. Inspect shows the recorded position, thresholds, candidate actions, scores, selected action, and reason code. The bordered educational explanation consumes this evidence; it never controls the decision." |
| 1:15–1:30 | Improve: E then B | "I record this run and pin it as the Balanced baseline. The baseline and comparison states are textual, so they are not communicated by color alone." |
| 1:30–1:50 | Build: P once, Enter; show Overprotective applied/reset | "Now I load Overprotective Guardian and apply it. Applying resets the run but preserves the new policy. Its warning range is larger, so our prediction is an earlier intervention." |
| 1:50–2:12 | Replay toward door; Improve: E then C | "On the same approach, Overprotective warns at roughly 350 pixels, where Balanced only observes. I record the replay and compare it with the pinned baseline. The conclusion points to changed thresholds and recorded transitions rather than inventing intent." |
| 2:12–2:32 | Hold completed comparison and provider line | "The complete experience runs offline with deterministic local explanations for Student, Teacher, and Professional audiences. GPT-5.6 is an optional, disabled explanation-provider contract with schema validation and mocks. It cannot alter simulation state, and this build makes no live model call." |
| 2:32–2:52 | Briefly show tests/evidence document or return to game | "Codex helped plan the milestones, implement the simulation and interface, build deterministic and rendered interaction tests, diagnose defects, and prepare the release. Human decisions kept one narrow scenario, separated evidence from interpretation, and required a no-key fallback." |
| 2:52–2:55 | brAIn title/room | "brAIn makes agent behavior something learners can test, explain, and improve." |

## Fallback route

If keyboard movement timing is inconsistent while recording, use the verified
rendered captures in `.godot/g003a-interaction` as brief still inserts while
keeping the voiceover unchanged. Do not imply those frames are a separate live
run. The preferred route remains one continuous exported-build capture.

## Pre-upload checks

- Final duration is 2:55 or less.
- English voiceover is audible throughout and matches the actual build.
- The project, Codex workflow, and exact GPT-5.6 boundary are all covered.
- No copyrighted music, third-party trademark, notification, credential,
  personal data, local username/path, or unrelated window is visible.
- Upload to YouTube as **public**, then verify playback while signed out.

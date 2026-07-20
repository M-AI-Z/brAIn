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
| 0:00–0:17 | Onboarding research card | "AI behavior can look magical when learners see an answer without the evidence behind it. brAIn turns one bounded agent into a research lab. It does not reward being right. It rewards learning why." |
| 0:17–0:37 | Dismiss onboarding; hypothesis prompt; press Y twice | "Every investigation starts with a question and a prediction before evidence appears. I will deliberately predict that Balanced warns earlier than Overprotective. Incorrect hypotheses are useful here; there is no correctness penalty." |
| 0:37–0:55 | Lock with Enter; press G; show room and tabs | "The hypothesis is locked before the first simulation tick. The loop is Build, Simulate, Experience, Inspect, Improve. The room, doorway, guardian, player, and policy thresholds are visible, deterministic, and resettable." |
| 0:55–1:15 | Run Balanced to warning; open Inspect | "Balanced warns at about 300 pixels. Inspect shows the raw position, thresholds, candidate actions, scores, selected action, and reason code before the bordered educational explanation. Explanations consume evidence; they never decide behavior." |
| 1:15–1:30 | Improve: E then B | "I record this evidence and pin it as the Balanced baseline. Nothing is awarded yet because an investigation requires comparable evidence." |
| 1:30–1:48 | Build: P once, Enter; replay | "Now I apply Overprotective and replay the same approach. Applying resets simulation state while preserving the new policy. Its larger warning range triggers sooner." |
| 1:48–2:08 | Reach warning; Improve: E then C | "Overprotective warns at about 420 pixels. I record and compare. The panel shows both measured distances first, then classifies my prediction as Contradicted by Evidence." |
| 2:08–2:28 | Hold outcome, XP, and next experiment | "Contradiction is described as a useful discovery, not failure. Research XP comes only from the investigation, comparison, and first concept unlocks. Repeated clicks earn nothing. One controlled next experiment is recommended immediately." |
| 2:28–2:43 | Publication card, then press N and K | "The discovery is published from measured evidence, stored in a browsable notebook, and connected to five earned AI concepts. Nothing unlocks from clicks or elapsed time." |
| 2:43–2:55 | Show Scientist Profile, Timeline, then Final Reflection | "My Scientist's Journey shows exactly how evidence changed my predictions and exports a local report. Codex helped validate it; GPT-5.6 stays optional, disabled, and unable to alter truth." |

## Fallback route

If keyboard movement timing is inconsistent while recording, use the verified
rendered captures in `.godot/g006-interaction` as brief still inserts while
keeping the voiceover unchanged. Do not imply those frames are a separate live
run. The preferred route remains one continuous exported-build capture.

## Pre-upload checks

- Final duration is 2:55 or less.
- English voiceover is audible throughout and matches the actual build.
- The project, Codex workflow, and exact GPT-5.6 boundary are all covered.
- No copyrighted music, third-party trademark, notification, credential,
  personal data, local username/path, or unrelated window is visible.
- Upload to YouTube as **public**, then verify playback while signed out.

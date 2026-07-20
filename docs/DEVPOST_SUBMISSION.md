# Devpost submission package

Verified against the official OpenAI Build Week rules and FAQ on 2026-07-20.
The submission deadline is 2026-07-21 at 5:00 PM Pacific Time. This document is
English, ready to paste, and contains placeholders only for external URLs and
identity/account fields that cannot be created locally.

## Project name

brAIn

## Tagline

Build an AI guardian, challenge it, inspect every decision, and improve it.

## Track

Education

## Short description

brAIn is an inspectable AI creation sandbox that teaches causal understanding
of agent behavior. In The Door Keeper, learners configure a bounded guardian,
enter its room, cross visible policy thresholds, inspect structured evidence,
and compare controlled experiments. The same evidence always produces the same
decision, while educational explanations remain separate and work offline.

## Inspiration

Learners often meet AI through fluent outputs whose causes are hard to inspect.
That can encourage magical or anthropomorphic explanations. brAIn turns one
small agent into a testable system: predict what a policy will do, challenge it,
inspect observable factors and scores, change one setting, and replay the same
case. The goal is not to make a smarter guard; it is to make agent behavior
understandable enough to question and improve.

## What it does

The hackathon vertical slice is The Door Keeper. A first-use guide introduces
the Build -> Simulate -> Experience -> Inspect -> Improve loop. Learners can:

- edit observation, warning, blocking, priority, confidence, and memory settings;
- choose or write a hypothesis before an investigation reveals evidence;
- apply one of three bounded policy profiles;
- move a player through a readable room toward a protected doorway;
- see deterministic guardian transitions and structured decision evidence;
- inspect raw observations, thresholds, candidate actions, scores, selected
  action, reason code, and a separate audience-specific explanation;
- record a Balanced run, pin it as baseline, apply Overprotective, replay the
  same evidence point, and compare outcomes;
- learn why a larger warning range can produce earlier interventions and false
  positives;
- classify the hypothesis as Supported, Partially Supported, or Contradicted by
  Evidence without punishing an incorrect prediction;
- persist questions, hypotheses, evidence, conclusions, concepts, and
  learning-only Research XP in a local notebook;
- expand a seven-node Knowledge Graph and receive one controlled next experiment.
- browse earlier notebook discoveries and inspect explicit concept connections;
- see an evidence-specific publication moment, then receive a deterministic
  Research Reflection after three investigations.
- review a Scientist's Journey with exact notebook metrics, a chronological
  Question-to-Concept timeline, and a calm evidence-derived final reflection;
- export a self-contained local HTML Research Report without an account,
  browser integration, or network service.

The complete path runs locally with no API key, account, network, telemetry, or
paid service.

## How it was built

Godot 4.6.3 provides the Windows presentation. Deterministic GDScript simulation
and structured evidence are independent from drawing and explanations. Policy
decisions are fixed-step, bounded, resettable, and reproducible. A local
template provider turns recorded evidence into Student, Teacher, or Professional
language without changing simulation state.

The Curiosity Engine consumes immutable experiment records after simulation. It
shows measured trigger evidence before classification or explanation, awards an
idempotent non-spendable XP ledger only for investigation/comparison/first
concept unlocks, and saves a bounded offline notebook under Godot's local user
storage. Correctness, clicks, and time do not affect progression.

Wonder & Reflection stays downstream of that ledger: a short publication card,
subtle original procedural audio, browsable entries, connected graph, and a
three-investigation reflection add meaning without changing simulation truth or
creating a grind loop.

The Scientist's Journey derives a researcher profile, descriptive Research
Level, complete investigation timeline, discoveries, remaining concepts, and
future experiments from that same notebook. Its local HTML export escapes
notebook text and cannot alter or fabricate the ledger it summarizes.

GPT-5.6 is represented by a replaceable, disabled explanation-provider contract,
bounded request schema, output validation, mock success/failure tests, and local
fallback. It is not a live runtime dependency in this build and cannot determine
guardian actions. No hosted model call is claimed.

Codex was used throughout milestone planning, repository architecture,
implementation, test design, rendered interaction driving, defect diagnosis,
documentation, and release validation. It accelerated short build-test-inspect
loops, including finding a shadowed GDScript name, renderer-command mistakes,
an overflowing feedback toast, and guide feedback that hid action confirmation.
The human set the product boundary, selected The Door Keeper, required offline
operation and Compatibility rendering, and preserved the evidence/explanation
separation.

## Challenges

- Keeping explanations useful without letting generated language become
  simulation truth.
- Making policy differences visible and educational in one small room.
- Preserving deterministic replay while offering editable behavior.
- Working around a machine-specific default-renderer crash without modifying
  application logic; all Windows development and release validation uses Godot
  Compatibility rendering.
- Replacing subjective checklists with bounded scripted input, state assertions,
  Compatibility-rendered captures, and exported-build evidence.

## Accomplishments

- A complete Build -> Simulate -> Experience -> Inspect -> Improve learning loop.
- A question -> hypothesis -> evidence -> conclusion -> next-experiment research loop.
- A deterministic Balanced-to-Overprotective experiment with recorded evidence.
- Offline explanations for three audiences and an optional-model safety boundary.
- Compatibility-rendered evidence through G-005, deterministic regression
  suites, and a public-input driver that completes three investigations and
  restores their reflection in a fresh application state.
- A reproducible Windows x86-64 release with judge instructions and SHA-256
  manifests.
- No downloaded media, external library, secret, account, or network dependency.

## What was learned

Explainability is strongest when the explanation is downstream of evidence,
not a substitute for it. Small threshold changes can produce behavior that looks
like a change in intent even when only a numeric rule changed. Controlled replay
makes that distinction teachable. The project also reinforced that reliable
demo engineering—fixed versions, bounded launch commands, automated UI paths,
and honest limitation records—is part of the educational experience.

## What's next

After the hackathon, possible work includes a reviewed live GPT-5.6 explanation
adapter, mouse-accessible native controls, more learner studies, and additional
bounded scenarios. None of those speculative features are implemented or
required for this submission.

## Built with

Godot 4.6.3, GDScript, PowerShell, Codex, and a schema/mock boundary for optional
GPT-5.6 explanations.

## Testing instructions

Use the packaged Windows x86-64 build and `docs/JUDGE_TESTING.md`. No rebuild,
key, login, or internet connection is needed. Source validation commands are in
the README.

## External fields to complete

- Public YouTube URL: `[HUMAN REQUIRED]`
- Repository URL: `[HUMAN REQUIRED]`
- Windows test-build URL or repository release URL: `[HUMAN REQUIRED]`
- Primary `/feedback` Codex Session ID: `[HUMAN REQUIRED]`
- Entrant/team identity and eligibility fields: `[HUMAN REQUIRED]`

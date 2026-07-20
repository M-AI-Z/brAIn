# Learning Framework

## Educational problem

AI behaviour can feel magical when learners see only inputs and polished prose.
brAIn replaces that gap with a testable causal model: configure a bounded
agent, predict its response, observe a run, inspect recorded factors, and revise.

## Learning cycle and evidence

| Phase | Learner action | Product evidence |
|---|---|---|
| Build | choose explicit rules/parameters | saved configuration |
| Simulate | state a prediction and run | seed, version, ordered inputs |
| Experience | challenge the agent in-world | event and state timeline |
| Inspect | compare prediction with decision | factors, scores, action, alternatives |
| Improve | change one variable and rerun | before/after comparison |

The Door Keeper is the only initial lesson context. Desired outcomes are that a
learner can identify relevant factors, predict a decision, distinguish evidence
from generated explanation, and justify a revision. Product evaluation will use
completed investigations, evidence-grounded learner explanations, purposeful
hypothesis revision, and successful controlled comparisons—not correctness,
engagement time, or repetitive activity alone.

The deterministic local explanation template remains available offline.
Optional GPT-5.6 wording must cite the same structured evidence and be labelled
as generated interpretation.

## G-002 playable learning slice

The Door Keeper now implements all five phases through numbered keyboard modes.
The learner edits one bounded variable, applies and resets, replays a route,
inspects raw observations separately from computed scores and selected outcome,
then saves and compares experiments. Local explanations are evidence-derived
and deterministic for Student, Teacher, and Professional audiences.

Concept detection uses explicit conditions and describes these as simplified,
playable analogies—not trained machine-learning models:

| Concept | Evidence condition | Learner experiment |
|---|---|---|
| Threshold sensitivity | every configuration has ordered observe/warn/block boundaries | change only warning range and replay |
| Overprotective behavior / false-positive analogy | early ranges, low confidence, or memory | reduce one range or raise confidence |
| Under-protective behavior / false-negative analogy | late ranges, high confidence, weak priorities, or protected-area reach | increase one range or lower confidence |
| Conflicting priorities | warning score exceeds blocking score where both apply | swap the priorities |
| Memory effect | per-run intrusion memory enabled | enter, retreat, then replay without memory |

Audience wording changes instructional depth, never simulation state. Student
mode uses simple language and one experiment; Teacher mode supplies an objective,
misconception, and discussion question; Professional mode names mechanics,
failure mode, and replay-based robustness evaluation.

## G-004 curiosity progression

The player now enters every recordable investigation through a visible research
question and locks a chosen or custom hypothesis before the simulation advances.
After comparison, the UI presents measured evidence first, then one of three
classifications: Supported, Partially Supported, or Contradicted by Evidence.
Contradiction is explicitly framed as a useful discovery and never reduces XP.

The persistent Research Notebook records question, hypothesis, evidence,
classification, conclusion, concepts, Research XP, and one next experiment.
Research XP is a non-spendable learning ledger: 20 for a new investigation, 10
for comparing evidence, and 5 per first concept unlock. Duplicate completion,
clicks, and elapsed time award zero. The Knowledge Graph makes those evidenced
concept relationships visible without introducing artificial progression.

# Architecture

## Intended boundaries

```text
Player/UI input -> presentation -> simulation commands
                                      |
                                      v
                         deterministic simulation core
                                      |
                         state + structured evidence
                           /                      \
              presentation/replay        explanation interface
                                           /              \
                           local templates          optional GPT-5.6 adapter
```

The simulation core owns truth: validated state, rules, ordered input events,
seed/version metadata, selected actions, and structured decision evidence. It
must not depend on Godot nodes, rendering, network calls, or generated prose.
Presentation displays state and collects commands without changing outcomes.
This boundary is designed for The Door Keeper, the only initial vertical slice.

An explanation interface consumes immutable structured evidence. A deterministic
local template is the default and no-API fallback. A future optional GPT-5.6
adapter may rephrase cited evidence, suggest bounded experiments, and translate
user intent into reviewable configuration. It cannot create authoritative facts,
choose simulation outcomes, or replace the simulation engine.

## Reproducibility contract

The same simulation version, configuration, initial state/seed, and ordered
commands must produce the same state transitions and evidence. Evidence records
at least run/step identifiers, observations used, applicable rules or scores,
selected action, rejected alternatives, and resulting state delta. Replays and
tests compare structured data, not generated wording.

## G-002 implemented boundaries

```text
main.gd (keyboard + drawing)
        |
        v
door_keeper_simulation.gd (fixed tick, positions, collision clamp, reset)
        |
        +--> guardian_policy.gd (pure perceptions -> state/action/reason)
        |
        +--> decision_record.gd (serializable structured evidence)
                    |
                    +--> learning/ (concepts, explanations, experiments)
```

- `game/simulation/door_keeper_simulation.gd` owns authoritative player and
  guardian positions, fixed-step movement, room bounds, ticks, sequence,
  bounded evidence history, and complete reset.
- `game/simulation/guardian_policy.gd` maps explicit distance perceptions and
  guardian-at-post state to idle, observe, warn, block, or return. It uses no
  randomness, timing animation, scene node, network, or generated text.
- `game/simulation/decision_record.gd` produces plain dictionaries/arrays with
  observable factors, candidates, selection, reason code, thresholds, and the
  explicit no-randomness marker.
- `game/presentation/main.gd` alone reads keys and draws Godot primitives. It
  consumes state/evidence but does not decide guardian outcomes.

`brain_configuration.gd` owns bounded parameter schemas, relational safety,
defaults, and three presets. Applied configuration is simulation state and is
snapshotted into each decision. The `game/learning/` layer consumes those plain
records to detect concepts, produce Student/Teacher/Professional local template
explanations, and save immutable comparable experiments.

The optional GPT-5.6 provider is disabled by default and deliberately has no
production transport in G-002. It documents the `gpt-5.6` model alias,
`OPENAI_API_KEY` environment contract, and bounded request schema; a mock tests
provider success/failure. The explanation service always falls back to local
templates. This layer cannot mutate configuration or simulation outcomes.

## G-003A presentation guidance

`game/presentation/demo_ux_state.gd` is session-local presentation state. It
owns four static onboarding cards and seven canonical guide gates. The controller
supplies a minimal read-only context from applied configuration, structured
decision evidence, current mode, pinned experiment, and comparison result. The
guide observes those facts but cannot mutate simulation or provider state.

This keeps first-use/demo guidance outside the deterministic core and avoids a
general tutorial framework, persistence backend, network dependency, or hidden
rule changes. Structural tests run it without attaching a presentation node to
the scene tree; bounded Compatibility-rendered frame capture validates layout.

## G-004 Curiosity Engine boundary

`research_engine.gd` consumes two immutable experiment records plus their
deterministic comparison. It owns the active question, player-authored or
selected hypothesis, exact outcome vocabulary, evidence-derived conclusion,
and one next-experiment recommendation. It cannot step or configure the
simulation.

`research_notebook.gd` is a bounded local ledger. It persists at most 50
completed investigations to `user://research_notebook.json`, awards idempotent
learning-only XP, and records unlocked concept IDs. `knowledge_graph.gd` is a
seven-node Door Keeper catalog whose unlock candidates come only from recorded
concept evidence and controlled comparison—not presentation clicks or model
text. The presentation may render and navigate these records, but simulation
truth remains upstream and unchanged.

## G-005 presentation and reflection boundary

`research_reflection.gd` derives a bounded reflection only from three or more
completed notebook entries and unlocked concept IDs. It counts supported,
partial, and contradicted outcomes and never reads scene state, time, network,
or generated prose. Identical history produces identical reflection copy.

`wonder_state.gd` owns presentation-only publication timers, notebook paging,
graph selection, and restrained node/entry pulses. `laboratory_audio.gd`
synthesizes an original local ambience loop and one non-looping discovery cue.
Neither can mutate simulation, research classification, XP, or persistence.

## G-006 Scientist's Journey and report boundary

`scientist_journey.gd` consumes the bounded notebook ledger and fixed Knowledge
Graph catalog. It deterministically derives profile metrics, a chronological
five-stage timeline, level descriptor, discoveries, remaining concepts,
recommendations, growth summary, and final reflection. It does not read
presentation, simulation, time, randomness, model, or network state.

`research_report.gd` only serializes that derived dictionary into escaped,
self-contained HTML. The presentation owns the explicit `X` export action and
default `user://brAIn-research-report.html` path. Export cannot award XP,
unlock concepts, alter history, launch a browser, or send data.

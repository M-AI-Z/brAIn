# Safety Model

## Boundary

User-created agents operate only inside a bounded, resettable simulation. They
receive allow-listed simulation observations and emit allow-listed simulation
actions. They receive no arbitrary filesystem, process, credential, network,
purchase, or messaging capability.

## Controls

- Validate configuration against explicit schemas and limits.
- Use deterministic seeds/ordered events and preserve an evidence log.
- Permit pause, reset, and replay; keep known-good sample content.
- Treat imported text and optional model output as untrusted data.
- Keep secrets out of repository, logs, prompts, fixtures, and exports.
- Make external adapters opt-in, timeout-bounded, replaceable, and unnecessary
  for core use.
- Explain observable factors and rules. Never claim private chain-of-thought,
  feelings, intent beyond encoded goals, or machine consciousness.

The Door Keeper should avoid identity-based protected attributes. Scenario
decisions should teach explicit, contestable policy factors rather than
profiling. G-001 uses only player position and explicit distance thresholds;
it contains no personal attributes, user data collection, arbitrary actions,
network access, or external transmission. Invalid numeric state is restored to
the documented safe initial state with an inspectable reason code.

## G-002 controls

Brain parameters are allow-listed, numerically bounded, and relationally
corrected so blocking ≤ warning ≤ observation with a safety margin. Draft edits
do not partially mutate a run: Apply resets into one validated configuration;
ordinary Reset preserves it while clearing run memory and evidence.

The default explanation path is local-only. There is no telemetry, account,
background request, startup request, screenshot/file-path transmission, or
production API transport. The optional GPT-5.6 class is disabled by default,
reads only the `OPENAI_API_KEY` environment-variable presence, never logs its
value, exposes a minimal structured schema, and reports disabled, missing-key,
or transport-not-configured states before deterministic local fallback. Any
future transport must require one explicit user action, send only the displayed
structured record/concepts/comparison, enforce the 15-second timeout and 2,000
character output bound, validate output, and preserve local fallback.

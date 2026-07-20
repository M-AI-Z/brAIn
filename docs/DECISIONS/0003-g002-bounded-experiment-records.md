# ADR 0003: Bounded immutable experiment records

Status: accepted
Date: 2026-07-18

## Context

Learners need to compare policy edits without a backend, account, analytics
service, wall-clock dependency, or generated narrative becoming evidence.

## Decision

An experiment is a deep-copied local dictionary identified by a deterministic
monotonic sequence. It records configuration, initial state, state transitions,
final state, warning/block counts, protected-area outcome, detected concepts,
provider identity, latest evidence, and the explicit no-randomness declaration.
History is bounded to 20 records. One retained record may be pinned as baseline.

Comparison calculates configuration changes, complete before/after transition
lists, count deltas, outcome change, and a deterministic educational conclusion
from those recorded fields. It never compares generated prose.

## Alternatives

- Wall-clock timestamps were unnecessary and would weaken deterministic output.
- A database/backend was rejected as disproportionate and privacy-expanding.
- Unbounded history was rejected because the prototype needs predictable local
  memory use.

## Consequences and validation

Records are replay-friendly, serializable, local, and bounded. When retention
evicts the pinned baseline, the pin is cleared. Automated tests cover record
completeness, immutable snapshots, retention, baseline pinning, transition and
outcome comparison, and evidence-derived conclusions. No dependency or asset is
introduced.

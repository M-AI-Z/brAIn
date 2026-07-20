# ADR 0004: Session-local, state-observed demo guidance

Status: accepted
Date: 2026-07-20

## Context

G-003A needs first-use guidance and a reliable canonical demo without changing
simulation rules, faking progress from button presses, creating a general
tutorial platform, or adding persistence/backend dependencies.

## Decision

Use one presentation-only `RefCounted` state model with four static onboarding
cards and seven canonical guide gates. The controller supplies a minimal context
derived from authoritative current state: profile, meaningful decision, mode,
tick, baseline profile, and comparison profile/result. The guide observes but
cannot mutate those values. Progress is session-local, skippable, restartable,
and fully offline.

## Alternatives

- Advancing on button presses was rejected because it could claim progress when
  required evidence did not exist.
- A generalized tutorial graph or persistent account state was rejected as
  unnecessary post-hackathon platform architecture.
- Generated guide instructions were rejected because deterministic local copy
  is sufficient and more reliable for the demo.

## Consequences and validation

The canonical route is small, deterministic, and testable without rendering.
Changing the simulation does not become a guide responsibility. Focused tests
cover onboarding, skip/reopen, every real-state gate, canonical replay,
feedback/availability, offline fallback, provider immutability, and escape paths.
No dependency, network path, media asset, personal data, or licence obligation
is introduced.

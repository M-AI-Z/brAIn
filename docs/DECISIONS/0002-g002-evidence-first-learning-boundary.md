# ADR 0002: Evidence-first learning and optional model boundary

Status: accepted
Date: 2026-07-18

## Context

G-002 needs useful explanations and experiments without making generated text
authoritative, requiring an API key, or risking network work inside simulation.

## Decision

Validated plain dictionaries configure the deterministic guardian. Immutable
decision and experiment snapshots feed deterministic local templates and
concept detection. An explanation-provider interface isolates optional model
use. The GPT-5.6 implementation currently exposes only a disabled request
schema and environment-variable contract; a mock exercises success/failure and
fallback behavior. No production transport is adopted in G-002.

## Alternatives

- Generated prose inside policy evaluation was rejected because it would mix
  presentation with simulation truth and weaken replay guarantees.
- Mandatory hosted explanations were rejected because the core must work
  offline and without credentials.
- Adding a production API call without a reviewed transport and operational
  evidence was deferred in favor of the permitted interface/schema/mock path.

## Consequences

The whole learning flow works offline and is deterministic. Future hosted
integration must remain opt-in, use environment credentials, consume only
bounded evidence, fail closed to local templates, and receive separate security,
privacy, dependency, and network validation.

## Validation and safety/licensing

G-001/G-002 replay tests cover policy, snapshots, audiences, mock provider
success/failure, and local fallback. No dependency, media asset, paid service,
credential, or model call was added.

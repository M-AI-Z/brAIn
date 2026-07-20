# ADR 0005: Evidence-earned research progression

Status: accepted
Date: 2026-07-20

## Context

The Door Keeper already produced deterministic decisions and comparisons, but
recording a run did not yet feel like scientific discovery. G-004 needs a
progression system that values curiosity without adding currency, loot,
repetitive tasks, or correctness-based punishment.

## Decision

Every recordable investigation begins with a visible research question and a
locked player hypothesis. A deterministic evaluator consumes two immutable
experiment records and their comparison, exposes the measured evidence before
any interpretation, and classifies the hypothesis as `Supported`, `Partially
Supported`, or `Contradicted by Evidence`.

A bounded Research Notebook persists completed investigations to `user://`.
Research XP is an audit ledger, not spendable currency: a new investigation
earns 20 XP, comparing evidence earns 10 XP, and each first concept unlock earns
5 XP. Repeating an already completed comparison earns nothing. Classification
does not affect the award.

The Knowledge Graph has seven bounded Door Keeper concepts. Recorded evidence
unlocks nodes; it does not unlock from clicks, elapsed time, or a model response.
Every notebook entry stores exactly one deterministic next-experiment
recommendation.

## Consequences

- Incorrect predictions remain educational and receive the same investigation
  and comparison XP as supported predictions.
- Notebook persistence is local, offline, bounded to 50 entries, and contains
  no account, telemetry, network, secret, or arbitrary host action.
- Simulation truth remains independent of presentation, persistence, XP, and
  explanations.
- The test-only interaction drivers use separate temporary notebook paths and
  are excluded from export.

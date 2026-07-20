# 0001 — G-001 Deterministic Guardian Boundary

- **Status:** accepted for G-001
- **Date:** 2026-07-18

## Context

G-001 must prove that a player can interact with an inspectable guardian without
building the later Brain Builder or model-powered learning guide.

## Decision

Use three small `RefCounted` domain scripts: simulation state, guardian policy,
and decision-record construction. The presentation is one `Node2D` controller
that converts keyboard state to a fixed-step direction and draws primitives from
domain state. Room collision is an authoritative center-position clamp aligned
with visibly solid walls. The policy uses fixed distance thresholds and no
randomness. Every fixed tick emits bounded, serializable evidence.

## Alternatives considered

- Scene-node guardian logic was rejected because it couples decisions to
  animation/presentation and weakens replay tests.
- A generic behaviour-tree/agent framework was rejected as unnecessary.
- External assets, plugins, physics packages, APIs, and model calls were
  unnecessary and therefore excluded.

## Consequences and validation

The same ordered inputs produce identical positions and decision records. The
simple clamp is sufficient for one rectangular room but is not a general
collision engine. Automated tests cover replay, thresholds, return, evidence,
reset, bounds, and invalid state. Licensing impact is none: all code is original
and visuals use Godot built-ins.

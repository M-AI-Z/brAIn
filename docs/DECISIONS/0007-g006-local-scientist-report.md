# ADR 0007: Notebook-derived journey and local report

- Status: Accepted
- Date: 2026-07-20

## Context

G-006 requires a memorable ending and portable scientific summary without
inventing achievements, introducing an online service, or turning Research XP
into a competitive score.

## Decision

`scientist_journey.gd` is the sole derivation boundary. It consumes only bounded
Research Notebook entries, unlocked concept IDs, the exact XP ledger total, and
the fixed Door Keeper concept catalog. It produces profile metrics, a
chronological five-stage timeline, discoveries, remaining concepts, notebook
recommendations, intellectual-growth wording, and final reflection.

`research_report.gd` serializes that already-derived dictionary as self-
contained local HTML. It performs no simulation, unlock, model, network,
browser, or host action. Notebook text is HTML-escaped. Export is explicit with
`X` and writes under Godot's local user data by default. Every notebook state
receives an honest journey: zero progress renders zero metrics and an invitation
to begin; the culminating reflection is marked ready after three investigations.

## Consequences

- Missing history cannot become an achievement; empty history stays visibly empty.
- Counts and chronology remain reproducible and auditable against the notebook.
- Research Level is a descriptive summary of evidenced practice, not currency,
  ranking, spendable value, or reward loop.
- The report works offline and can be opened later with any local browser.
- The implementation stays within The Door Keeper and adds no online or
  post-hackathon system.

## Validation

Focused tests assert exact counts, timeline values, empty-state honesty,
escaping, and deterministic HTML hashes. Public-input tests open all three
pages and export with `X`. Compatibility captures verify profile, timeline,
reflection, and exact fresh-state restoration.

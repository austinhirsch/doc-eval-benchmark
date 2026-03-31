# Improvement Hypotheses

This directory tracks the self-improvement loop for the doc-standards-kit framework. Each file is a hypothesis: a specific change to the framework, the evidence that motivated it, and the measured result.

## How It Works

The improvement loop runs as Loop 1 from `NORTH_STAR.md`:

```
Identify lowest-scoring metric
  → Hypothesize: which template, layer, or skill is responsible?
  → Apply targeted change
  → Re-run benchmark
  → If metric improves: keep, record delta, commit
  → If metric does not improve: revert, record null result
  → Repeat
```

Each hypothesis gets a file: `IMP-NNN_short-title.md`. Hypotheses that produce confirmed improvements are marked `✅ CONFIRMED`. Hypotheses that produce no improvement are marked `❌ REJECTED`. Hypotheses that have been applied but not yet re-tested are marked `🔄 IN PROGRESS`.

## Index

| ID | Hypothesis | Status | Metric | Delta |
|----|-----------|--------|--------|-------|
| [IMP-001](IMP-001_implementation-patterns.md) | Add implementation pattern section to business rules | 🔄 In Progress | M1 (Mattermost) | TBD |

## What a Confirmed Improvement Looks Like

An improvement is confirmed when:
1. The re-run produces a measurable positive delta on the target metric
2. The delta is not explained by random variation (need ≥2 issues showing same pattern)
3. No regression on other metrics

A rubric score increase alone is not a confirmed improvement. The delta must be in M1–M15.

## Connection to Product Strategy

Confirmed improvements become evidence for the Validated Claims Registry in `NORTH_STAR.md`. When enough improvements accumulate with enough measured effect, the corresponding GTM claim advances from 🔴 Unproven to 🟡 Promising to 🟢 Validated.

The claims don't move until the evidence moves.

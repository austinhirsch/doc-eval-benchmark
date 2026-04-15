# LLM Scorer Variance Study

**Date:** 2026-04-15
**Model:** Claude Sonnet (via subagent)
**Runs:** 5 independent scoring runs against the same baseline docs (v1/runs/baseline/)
**Rubric:** v1/rubric.md (8 dimensions, weighted total)

## Results

| Dimension | Weight | Run 1 | Run 2 | Run 3 | Run 4 | Run 5 | Mean | SD |
|-----------|--------|-------|-------|-------|-------|-------|------|-----|
| D1 Persona Specificity | 20% | 100 | 100 | 100 | 100 | 100 | 100.0 | 0.0 |
| D2 Business Rule Grounding | 15% | 100 | 100 | 100 | 100 | 100 | 100.0 | 0.0 |
| D3 User Story Quality | 20% | 100 | 90 | 100 | 100 | 100 | 98.0 | 4.5 |
| D4 Cross-Layer Consistency | 15% | 75 | 75 | 75 | 75 | 75 | 75.0 | 0.0 |
| D5 Quantification Rate | 10% | 100 | 100 | 100 | 100 | 100 | 100.0 | 0.0 |
| D6 Workflow Completeness | 10% | 100 | 100 | 100 | 100 | 100 | 100.0 | 0.0 |
| D7 PV Test Coverage | 5% | 75 | 75 | 75 | 75 | 90 | 78.0 | 6.7 |
| D8 Buildability | 5% | 100 | 100 | 100 | 100 | 100 | 100.0 | 0.0 |
| **Weighted Total** | **100%** | **95.0** | **93.0** | **95.0** | **95.0** | **95.75** | **94.75** | **1.03** |

## Analysis

### Overall variance: SD = ±1.03 points

The rubric produces highly consistent scores across independent runs. A 5-run study with SD ~1.0 means:
- **Deltas > 3 points are real signal** (3× SD, 99.7% confidence)
- **Deltas of 2-3 points are likely signal** (2× SD, 95% confidence)
- **Deltas < 2 points may be noise**

### Per-dimension variance

6 of 8 dimensions had **zero variance** — every scorer agreed on the exact same tier:
- D1, D2, D5, D6, D8: all scored 100 across all 5 runs
- D4: all scored 75 across all 5 runs (Priya orphan cap is unambiguous)

2 dimensions showed variance:
- **D3 (SD 4.5):** One scorer placed US-007 at the 90 tier, citing it as "partially feature-framed" rather than decision-framed. The other 4 scored 100. The rubric criterion is borderline for this specific story.
- **D7 (SD 6.7):** One scorer placed D7 at 90, arguing the PV walkthroughs cover 4+ archetypes per persona when cross-referencing carefully. The other 4 scored 75. D7's archetype counting is the most subjective dimension in the rubric.

### Minimum detectable improvement

| Improvement | Expected delta | Detectable? |
|-------------|---------------|-------------|
| IMP-T001: Add Priya user story (D4: 75→90) | +2.25 weighted | **Yes** — above 2× SD |
| IMP-T002: Add PV archetype coverage (D7: 75→90) | +0.75 weighted | **Marginal** — below 1× SD, and D7 itself has SD 6.7 |
| Both improvements combined | +3.00 weighted | **Yes** — above 3× SD |

### Implications for the eval loop

1. The rubric is well-calibrated for most dimensions — binary/countable criteria produce zero variance.
2. D3 and D7 have subjective elements that introduce scorer disagreement. Consider tightening the rubric criteria for these dimensions.
3. Single-point improvements (like IMP-T002 alone) are within the noise floor. Bundle improvements and measure the combined delta.
4. The baseline score is stable at 94.75 ± 1.03 (not the originally reported 95.0 — the original was a single run that happened to hit the mode).

## Recommendation

Use 95.0 as the baseline (the modal score, matching 3 of 5 runs). Report future scores as: "Score ± variance (N runs)". Require at least 3 runs per eval to establish the score, and report the mean.

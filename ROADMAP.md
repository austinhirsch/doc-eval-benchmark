# Zero to a Thousand: Building a Real Documentation Standard

---

## The core problem

Every improvement we've made might be meaningless. We raised the completeness threshold to 99. We added 6 persona sections. We rewrote PV tests. But we have no proof any of it produces a better application. We've been measuring inputs and calling them outputs. A score going from 60 to 70 only matters if a 70 actually builds better than a 60.

Everything below is structured around that single requirement: **the score must predict real application quality.**

---

## Step 1: Define what "better application" means before touching documentation

You can't work backwards from a score to an outcome if you haven't defined the outcome first. This step happens before building any rubric.

Concrete, measurable application quality metrics:
- **Build fidelity**: given only the docs, what percentage of features does a developer build correctly on the first attempt without asking clarifying questions?
- **Edge case coverage**: what percentage of edge cases identified in the docs are correctly handled in the built application?
- **Rework rate**: what percentage of features required rework because the spec was wrong, missing, or ambiguous?
- **User task success**: when a real user attempts the workflows described in the docs, what percentage complete successfully without error?
- **Time to orient**: how long does it take a new developer to understand what to build from the docs alone?

These five are your ground truth. Everything else calibrates against them.

---

## Step 2: Calibration study — prove the rubric predicts outcomes

Before publishing anything as a standard, you must prove your rubric actually correlates with application quality. Without this, it's astrology.

How:
1. Find 3–5 real documentation sets at genuinely different quality levels. Not toy examples — real project docs from real teams. One terrible, one mediocre, one good.
2. Have developers build from each set in isolation. No access to the original brief, no access to the team that wrote the docs.
3. Measure each build against the five outcome metrics above.
4. Score each doc set against the rubric independently.
5. Check correlation: do higher rubric scores produce better outcome metrics?

If correlation is strong, the rubric is a valid proxy for application quality. If correlation is weak, the rubric is measuring the wrong things and must be fixed before calling it a standard.

This step is what distinguishes a standard from a checklist.

---

## Step 3: Fix the rubric until it predicts outcomes

The calibration study will reveal which rubric dimensions actually predict application quality and which are noise.

Likely findings:
- Cross-layer consistency probably predicts rework rate strongly
- Quantification rate probably predicts edge case coverage
- Some dimensions that feel important probably predict nothing
- Some outcomes nobody tracked yet (developer time-to-orient) will turn out to matter more than expected

Revise the rubric weights based on predictive power, not intuition. A dimension that doesn't correlate with any outcome metric should be weighted near zero or removed. A dimension that strongly predicts rework should be weighted heavily.

Repeat calibration until rubric score has meaningful correlation with application quality metrics.

---

## Step 4: Validate the exemplar against the calibrated rubric

The exemplar defines 100%. But 100% must be empirically validated, not assumed.

Build from the exemplar. Measure outcomes against the five metrics. If the exemplar produces near-perfect scores on all five application quality metrics, 100% is calibrated correctly. If it doesn't, the exemplar is wrong and must be revised.

This is the only way to know that 100% actually means 100%.

---

## Step 5: Build the brief set

Now you have a validated rubric and a validated exemplar for one brief. Scale to a standard set.

Five briefs minimum, covering distinct product archetypes:
1. **Multi-persona approval workflow** (expense reimbursement — the one we have)
2. **Real-time coordination with mobile/offline** (field service dispatch)
3. **Regulated data with compliance constraints** (healthcare scheduling)
4. **Multi-sided marketplace with conflicting persona interests** (contractor bidding platform)
5. **Adversarial brief** — deliberately vague ("build a platform for teams") — framework must force clarification or produce demonstrably hollow docs

Each brief needs its own exemplar. Each exemplar must be validated by building from it and measuring outcomes. This is the brief set — fixed, versioned, owned by no one framework.

---

## Step 6: Establish the improvement metric

Now you have something real.

Run any documentation set through the rubric on all five briefs. Get a composite score. That score predicts, based on calibrated correlation, how well a developer can build from those docs.

The improvement metric is:
- Current composite score
- Delta per dimension (which dimensions are lowest — those are the highest-leverage improvements)
- Predicted outcome improvement per dimension delta (calibration data tells you this)

A team can now say: "We're at 61. Dimension 2 (business rule grounding) is our lowest score at 38. Based on calibration data, improving Dimension 2 by 20 points predicts a 12% reduction in rework rate. Here is specifically what is missing from our business rules."

That is an improvement metric with teeth. Not "we made the rubric stricter."

---

## Step 7: Comparative benchmarking

Two documentation frameworks can now run against the same five briefs. Same rubric. Scores are comparable.

Framework A scores 74. Framework B scores 61. This means Framework A's output is likely to produce better applications based on the calibrated correlation. Teams can choose between frameworks based on evidence.

This is what makes it a standard rather than an opinion.

---

## Step 8: The iteration loop

Two distinct loops operate in parallel. See `eval/NORTH_STAR.md` for full definitions.

**Loop 1: Improving the standards framework**
Every framework improvement must be validated against the benchmark, not just claimed.

Protocol:
1. Identify lowest-scoring metric (M1–M15) in current runs
2. Hypothesize: which template, layer, or skill is responsible?
3. Make the targeted change to doc-standards-kit
4. Re-run the benchmark. Metric delta must be positive
5. Re-run calibration study (smaller sample) to confirm the delta translates to improved application quality
6. Only then record it as a confirmed improvement

Without step 5, you are still just claiming improvement.

**Loop 2: Improving the app using the docs**
Separate from framework improvement. Captures whether the current documentation enables the next feature to build correctly.

Protocol:
1. Product decision captured in doc-standards-kit structure
2. Agent opens cold session, builds the feature
3. PV tests run — PASS or FAIL
4. If FAIL: identify which doc layer failed to prevent the error
5. Update that layer, rebuild, record which layer caught/missed
6. Accumulates real build data → informs Loop 1 (which templates fail at build time)

These loops feed each other: Loop 2 generates real build failure data, Loop 1 uses that data to improve the framework.

---

## Step 9: Publish independently

The standard lives in its own repo. No doc-standards-kit branding. Framework-agnostic language. The rubric doesn't reference layer numbers or SKILL.md. It describes documentation properties, not how any specific framework achieves them.

Governed by: the calibration data, not the preferences of whoever maintains any particular framework.

---

## Current state

Between Step 1 and Step 2. North star defined. Primary metrics (M1–M15) defined. Two iteration types documented. Rubric and exemplar built. Mattermost benchmark infrastructure ready. Calibration study not yet run.

**What we have:**
- `eval/NORTH_STAR.md` — north star statement, M1–M15 primary metrics, two iteration types, validated claims registry
- `eval/v1/brief.md` — fixed input brief (expense reimbursement tool)
- `eval/v1/rubric.md` — 8-dimension scoring rubric (proxy instrument, uncalibrated)
- `eval/v1/exemplar/` — 100% reference answer for all 8 dimensions (validated, ~100 score)
- `eval/v1/results/baseline_score.md` — doc-standards-kit v3.4.5: **95.0** (Excellent)
- `eval/harness/` — Mattermost mechanical benchmark, 7 pre-fix commits resolved, `go test` verified working
- `eval/projects/mattermost-docs/` — Mattermost documentation for with-docs eval condition
- `Documentation/09_Product_Strategy/` — PS-001 through PS-007, GTM claims registry synced to NORTH_STAR.md

**What we do not have:**
- Proof the rubric correlates with real application quality (calibration study)
- M1–M15 measurements (rubric score only; no build outcomes measured yet)
- Full Mattermost benchmark suite run (with vs. without docs, all 7 issues)
- Four remaining briefs (Steps 5–6)
- Second scored run after a confirmed improvement (needed to demonstrate positive delta)
- Independent publication

**Immediate next steps:**
1. Run the full Mattermost harness (`eval/harness/run-suite.sh`) — first mechanical measurement, establishes M1 baseline for the Mattermost condition.
2. Run calibration study: score one real doc-standards-kit project's documentation on the v1 rubric, then measure actual build quality of the application it produced. Check correlation.

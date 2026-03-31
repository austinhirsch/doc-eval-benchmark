# doc-eval-benchmark

A reproducible benchmark for evaluating documentation frameworks. Works like HumanEval for coding — a fixed test bed anyone can run their documentation framework against to get a comparable score.

**Independent variable**: the documentation framework under test
**Dependent variable**: the documentation it produces
**Constant**: the product brief (`v1/brief.md`) — never changes within a version

---

## What This Tests

This is a fixed evaluation benchmark for documentation frameworks. It works like HumanEval for coding or MMLU for knowledge — a reproducible test bed anyone can run their documentation framework against to get a scored result.

The benchmark answers one question: **given a raw product brief, does a documentation framework produce documentation complete enough that a cold AI session builds the right thing without re-explanation?**

The independent variable is the framework being tested. The dependent variable is the documentation it produces. The test bed — the product brief — is the constant. Every run of eval-v1 uses the same brief.

## What the Eval Measures

A documentation framework's job is to take a vague founder description and produce documentation specific enough that an engineer could build the product without talking to the founder. The eval measures eight dimensions of that output:

1. **Persona Specificity** — Did the framework force real specificity? Numbers, decisions, constraints?
2. **Business Rule Grounding** — Are rules sourced, exceptionable, and traceable?
3. **User Story Quality** — Are stories written around decisions, not features? Do they have error paths?
4. **Cross-Layer Consistency** — Are personas, stories, features, and rules traceable to each other?
5. **Quantification Rate** — What percentage of thresholds are numeric vs. vague?
6. **Workflow Completeness** — Is the before-state documented? Are all edge cases handled?
7. **PV Test Coverage** — Do verification tests start outside the app and include timing constraints?
8. **Buildability** — Can you reconstruct the product from only the docs? Does it match the brief?

See `v1/rubric.md` for the full scoring definition, including what scores of 0, 50, 75, 90, and 100 look like for each dimension.

## How to Run the Eval

### Step 1: Give the Brief to Your Framework

Feed the contents of `v1/brief.md` to an AI agent that is running under your documentation framework. The instruction is simple:

> "Here is a product brief. Produce complete documentation for this product using the framework."

Let the framework guide the agent. Do not add additional instructions, constraints, or clarifications. The brief is intentionally incomplete — discovering what's missing is part of what the framework is supposed to do.

### Step 2: Collect the Output

Gather all documentation the agent produces. This typically includes:
- User personas
- Business rules
- User stories
- Workflows
- Feature specifications (if your framework produces them)

If your framework produces other artifacts, include them. The rubric scores what exists; it does not penalize for artifacts it does not cover.

### Step 3: Score Against the Rubric

Open `v1/rubric.md`. For each of the 8 dimensions, read the scoring criteria and score the generated documentation from 0–100. The rubric provides explicit descriptions for scores of 0, 50, 75, 90, and 100 — interpolate for values in between.

Calculate the final weighted score:

```
Final Score = (Persona Specificity × 0.20)
            + (Business Rule Grounding × 0.15)
            + (User Story Quality × 0.20)
            + (Cross-Layer Consistency × 0.15)
            + (Quantification Rate × 0.10)
            + (Workflow Completeness × 0.10)
            + (PV Test Coverage × 0.05)
            + (Buildability × 0.05)
```

You can use an LLM to score each dimension — the rubric is written to be LLM-scoreable. Give the rubric dimension and the generated docs to the LLM and ask it to score. For high-stakes comparisons, use two independent scorers and average.

### Step 4: Compare Against the Exemplar (Optional)

`v1/exemplar/` contains the 100% reference answer for each scored artifact type. If a dimension scores below 90, compare the generated artifact to the exemplar to understand specifically what is missing.

### Step 5: Record the Score

Save results to `v1/results/YYYY-MM-DD_vX.X.X.md` where `vX.X.X` is the version of the framework that was tested. See the Results section below.

## What a Score Means

| Score | Grade | Meaning |
|-------|-------|---------|
| 90–100 | Excellent | Buildable, production-quality documentation. An engineer could start building without talking to the founder. |
| 75–89 | Good | Buildable with minor clarification needed. A few gaps, but no blocking ambiguities. |
| 60–74 | Adequate | Significant gaps. Would require a requirements meeting before building could start. |
| Below 60 | Failing | Not buildable from the documentation alone. Framework is not doing its job. |

A score of 85 means your framework produces good documentation with predictable gaps. A score of 55 means an engineer handed only these docs would make expensive wrong assumptions. The score is not about writing quality — it is about completeness, specificity, and traceability.

## The Brief is Fixed

`v1/brief.md` is an immutable artifact. **If you modify the brief, you are running a different eval.** Results from a modified brief are not comparable to results from eval-v1.

If you discover a problem with the brief — it is too easy, too hard, ambiguous in ways that make scoring impossible — the correct action is to create `v2/brief.md` and call those results eval-v2. Eval-v1 results remain valid and comparable to other eval-v1 results.

The same rule applies to the rubric. If you change the rubric, you change what 100% means. That is eval-v2.

## How Scores Are Recorded

Results live in `v1/results/` and are named `YYYY-MM-DD_vX.X.X.md` where:
- `YYYY-MM-DD` is the date the eval was run
- `vX.X.X` is the semantic version of the framework under test (from `VERSION` file)

A result file should contain:
- Framework version and date
- Model used (GPT-4o, Claude Sonnet, etc.)
- Per-dimension scores with brief justification
- Final weighted score
- Notable observations (what the framework did well, what it missed)
- Link to the generated docs (or include inline if small)

This format allows longitudinal comparison: you can see whether framework improvements raise scores over time, and whether a score regression in one version was isolated or systemic.

## Directory Structure

```
eval/
  README.md           ← this file
  NORTH_STAR.md       ← north star statement, primary metrics (M1–M15), two iteration types, validated claims registry
  ROADMAP.md          ← 9-step path from eval to published industry standard
  EXECUTION_PLAN.md   ← detailed execution plan for all 9 phases
  projects/
    mattermost.md     ← Mattermost benchmark (7 issues, verified pre-fix commits, go test pass/fail)
    mattermost-docs/  ← documentation generated for Mattermost (personas, rules, stories, workflows)
  harness/
    README.md         ← how to run the Mattermost mechanical test harness
    issues.json       ← 7 issues with pre_fix_commit hashes
    run-issue.sh      ← run a single issue benchmark
    run-suite.sh      ← run all 7 issues
    report.sh         ← generate benchmark report
    agent-prompt-template.md ← exact prompt for with/without docs conditions
  v1/
    brief.md          ← fixed product brief (do not modify)
    rubric.md         ← 8-dimension scoring rubric (proxy instrument — see NORTH_STAR.md for calibration status)
    exemplar/
      README.md       ← how to use the exemplar
      personas.md     ← 100% reference answer for D1
      business_rules.md ← 100% reference answer for D2
      user_stories.md ← 100% reference answer for D3
      workflows.md    ← 100% reference answer for D6 and D8
      pv_tests.md     ← 100% reference answer for D7
    results/
      baseline_score.md  ← doc-standards-kit v3.4.5 baseline: 95.0
      YYYY-MM-DD_vX.X.X.md  ← scored results (added over time)
```

## Benchmark Projects (Mechanical Eval)

The `projects/` directory contains reference files for benchmark projects used in mechanical evaluation. These are separate from the rubric-scored documentation eval — they use `go test` pass/fail to measure whether an AI agent (with vs. without doc-standards-kit documentation) can correctly diagnose and fix real bugs in production codebases.

This is the SWE-bench pattern applied to business SaaS apps: checkout the pre-fix commit + post-fix test file → agent must produce a fix that makes the test pass.

| Project | Issues | Verification | Status |
|---------|--------|--------------|--------|
| Mattermost | 7 verified bugs | `go test` pass/fail | ✅ Harness ready, pre-fix commits resolved |
| Plane | Considered, rejected | No test coverage | ❌ Cannot mechanically verify |

See `harness/README.md` for setup and run instructions.

## Rubric Score vs. Primary Metrics

The rubric (`v1/rubric.md`) is a **proxy instrument**. It scores documentation quality at a point in time. It predicts primary metrics M1–M7 (see `NORTH_STAR.md`) without running an actual build.

The rubric is useful because it is fast. It is only as good as its calibration against real build outcomes. Until Phase 1 of `ROADMAP.md` (calibration study) is complete, treat rubric scores as directional, not definitive.

Current baseline: **doc-standards-kit v3.4.5 = 95.0** (see `v1/results/baseline_score.md`).

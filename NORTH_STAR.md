# North Star

> **An AI that knows the product as well as the founder.**

Cold session. No re-explanation. Builds the right thing the first time.

Every product decision from conversations gets captured, structured, frontmatted, and made permanently accessible. When a new agent session opens against a doc-standards-kit project, it does not need to be told what the product does, what the rules are, who the users are, or what has already been built. It reads the docs and it knows.

---

## What "The Right Thing" Means

The right thing is not "compiles and ships." The right thing is:

1. Matches the founder's intent — not a plausible interpretation of an incomplete prompt
2. Follows the product's established patterns — no convention violations, no utility duplication
3. Satisfies the specific user's need — correct persona, correct permissions, correct edge cases
4. Survives handoffs — another agent or engineer can pick it up without asking questions

A framework that produces "good enough" docs fails this standard. Good enough docs require meetings, corrections, and rework. The north star requires zero rework.

---

## Primary Metrics

These are the metrics that prove the north star is being approached. They are not rubric scores. They are outcomes.

| # | Metric | What It Measures | Target |
|---|--------|-----------------|--------|
| M1 | **One-shot build rate** | % of features that build correctly without rework on the first attempt | 99% confidence |
| M2 | **Reproducibility** | Given same docs + same brief, different agents produce equivalent implementations | 99% confidence |
| M3 | **Token efficiency** | Total tokens consumed per feature built (including all correction cycles) | Monotonically decreasing |
| M4 | **Build accuracy** | Feature behavior matches spec without clarification requests | Measured per story |
| M5 | **Build velocity** | Wall-clock time from doc-complete to working feature | Monotonically decreasing |
| M6 | **Structural quality** | No convention violations, no utility duplication, follows established patterns | Zero violations |
| M7 | **Test coverage** | PV tests pass after initial build without modification | % first-pass PV pass |

### Secondary Metrics (Catch What Primary Metrics Miss)

| # | Metric | What It Catches |
|---|--------|----------------|
| M8 | **Hallucination rate** | Agent invents behavior not documented — often safe but sometimes breaks intent |
| M9 | **Rework rate** | How many PRs touch the same feature more than once within a sprint |
| M10 | **Decision consistency** | Given the same architectural decision, do different agent sessions reach the same conclusion? |
| M11 | **Spec-to-code drift** | Does code written 3 months after spec still match the spec? |
| M12 | **Multi-agent conflict rate** | When two agents work in parallel, how often do their outputs conflict? |
| M13 | **PR merge rate** | % of AI-generated PRs that merge without human rework |
| M14 | **Human review time** | Minutes spent per PR by a human reviewer |
| M15 | **Bug escape rate** | Bugs found in production vs. bugs caught at build time |

---

## Two Iteration Types

The eval supports two distinct improvement loops. They are not the same loop. Do not conflate them.

### Iteration Type 1: Improving the Standards Framework

**Question:** Does changing a template, prompt, or skill produce better documentation?

**Loop:**
```
Run eval against fixed brief
  → Identify lowest-scoring metric
  → Hypothesize: which template, layer, or skill is responsible?
  → Apply targeted change to doc-standards-kit
  → Re-run eval
  → If metric improves: keep change, record delta, commit
  → If metric does not improve: revert, record null result, try next hypothesis
  → Repeat
```

**What this protects against:**
- Circular evaluation (changing what you measure to improve the score)
- Regression (a change that fixes M3 breaks M1)
- Benchmark contamination (the test brief must not be modified to match the framework)

**Fixed inputs:** The brief (`v1/brief.md`), the rubric (`v1/rubric.md`), and the Mattermost harness (`projects/mattermost/`). These do not change within a version.

### Iteration Type 2: Improving the App Using the Docs

**Question:** Does the current documentation enable an agent to correctly implement the next feature?

**Loop:**
```
Product decision made (session, conversation, founder input)
  → Captured in doc-standards-kit structure
  → Agent opens cold session against updated docs
  → Builds feature
  → PV tests run
  → If PV pass: done — M1 increment, M7 increment
  → If PV fail: identify which doc layer failed to prevent the error
  → Update that layer
  → Rebuild
  → Record which layer caught/missed the issue
```

**What this produces:**
- Real build data against real product decisions
- Per-layer failure tracking (which templates fail most often at build time)
- Improving docs over time so the product moves in the right direction

**The docs become the product's immune system.** A decision gets made once, lives in the docs, and every future agent session is protected from making the wrong call because the docs say what the right call is.

---

## Why This Is Different From a Rubric Score

A rubric score measures document quality at a point in time. The north star metrics measure whether the documentation works at build time.

You can have a 95-point rubric score and still have an agent that builds the wrong thing — if the rubric is calibrated to the wrong dimensions. The primary metrics cannot be gamed this way: M1 (one-shot build rate) is either a pass or a fail at runtime.

The rubric (`v1/rubric.md`) is a **proxy instrument** — it predicts M1 through M7 without running an actual build. It is useful because it is fast and reproducible. It is only as good as its calibration. The calibration study (Phase 1 of `ROADMAP.md`) validates that rubric score predicts real build outcomes.

Until calibration is done, treat rubric scores as directional, not definitive.

---

## How the Harness Personas Inform (But Do Not Define) This Work

The three Harness user personas (PER-001 Scaling Builder, PER-002 Idea Person, PER-003 Large Codebase Owner) describe the people doc-standards-kit is designed to serve. They define the *why* of the metrics:

- **PER-001** is why M6 (structural quality, no convention violations) matters — context drift between projects is the exact failure mode
- **PER-002** is why M1 and M2 (one-shot build, reproducibility) matter — restart cycles are the failure mode
- **PER-003** is why M10 and M12 (decision consistency, multi-agent conflict) matter — large codebase means multiple agents working simultaneously

The personas are not test inputs. They are the product's reason for existing. They clarify the blast radius of a failing metric.

---

## What 100% Looks Like

The framework has reached 100% when:

1. A cold agent session against any doc-standards-kit project produces a feature implementation that passes PV tests on the first attempt, every time
2. Two independent agents given the same docs and the same feature request produce implementations that are equivalent (same behavior, no conflicts)
3. Token consumption per feature is lower than it was in the previous version
4. A human reviewer can hand a doc-standards-kit project to another developer with no explanation and that developer can start building within 30 minutes

No rubric score constitutes 100%. Only demonstrated build outcomes do.

---

## Validated Claims Registry

GTM claims advance through three states:

| State | Meaning |
|-------|---------|
| 🔴 Unproven | Claim exists, no eval evidence |
| 🟡 Promising | Directional eval evidence, needs calibration |
| 🟢 Validated | Calibrated eval evidence, reproducible, publishable |

| Claim | State | Evidence Required |
|-------|-------|------------------|
| "99% confidence of one-shot builds with complete docs" | 🔴 Unproven | M1 > 99% across ≥3 independent projects |
| "Documentation reduces agent rework by 60–80%" | 🔴 Unproven | M9 comparison: with docs vs. without docs, ≥10 features |
| "Token efficiency improves 40%+ with structured docs" | 🔴 Unproven | M3 comparison: with docs vs. without docs, ≥10 features |
| "Cold agent session produces correct implementation" | 🔴 Unproven | M1 + M2 validated on Mattermost harness |
| "Never duplicates existing utilities or violates conventions" | 🔴 Unproven | M6 = zero violations across ≥5 features |

Claims move from 🔴 to 🟡 when a single eval run supports them.
Claims move from 🟡 to 🟢 when the Phase 1 calibration study confirms them.
Only 🟢 claims appear in external communication.

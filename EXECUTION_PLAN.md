# Documentation Standard Execution Plan

**Against**: `eval/ROADMAP.md`
**Eval base**: `eval/v1/`
**Written**: 2026-03-27
**Status**: Ready to execute — Phase 0 unblocked

---

## Critical Notice

**Phase 1 is the gate.** Everything in Phase 0 is preparation for Phase 1. Everything in Phases 2–5 depends on Phase 1. If the calibration study in Phase 1 shows that the rubric does not predict real application quality, the rubric must be rebuilt before any work in Phases 2–5 begins. Building out 4 more briefs, publishing a standard, or running an improvement loop against a rubric that doesn't predict outcomes is waste. Do not proceed past Phase 1 until correlation is confirmed.

---

## Summary Table

| Phase | Description | AI-executable? | Prerequisite | Output |
|-------|-------------|----------------|--------------|--------|
| 0 | Instrument | Yes | `eval/v1/` exists | Baseline score, protocols |
| 1 | Calibration | Partial — requires human projects + judgment | Phase 0 complete | Correlation data |
| 2 | Rubric refinement | Yes | Phase 1 data | Validated rubric v2 |
| 3 | Brief set completion | Yes | Phase 2 complete | 5-brief standard set |
| 4 | Publication | Partial — human decision on governance | Phase 3 complete | Independent standard |
| 5 | Improvement loop | Yes | Phase 4 complete | Ongoing improvement |

---

## Phase 0: Instrument

**AI-executable: Yes. No human required.**
**Prerequisite**: `eval/v1/brief.md`, `eval/v1/rubric.md`, and `eval/v1/exemplar/` all exist. Verify before starting.

---

### Task 0.1: Generate Baseline Documentation

**What**: Run the doc-standards-kit framework against `eval/v1/brief.md` to produce an actual documentation set. This is the first real scored output the framework has ever produced against this brief. It establishes the baseline score before any rubric-driven improvement.

**Who**: AI agent. No human required.

**Inputs**:
- `eval/v1/brief.md` — the fixed input brief
- `_DOC_STANDARDS/` — the standards framework (templates, process, defaults)
- `skills/doc-init/SKILL.md` — the doc-init skill instructions
- `eval/v1/rubric.md` — awareness of scoring criteria (to know what to aim for)

**Step-by-step execution**:

1. **Create the output directory**:
   ```
   eval/v1/runs/baseline/
   ```
   This directory must not exist before running. If it does, do not overwrite — create `eval/v1/runs/baseline-[date]/` instead and note the reason.

2. **Read the brief in full**: Read `eval/v1/brief.md`. Do not begin writing until the full brief is understood. Identify:
   - All user groups mentioned (submitter, manager, finance, implied admin)
   - All workflows described (submission → approval → reimbursement, monthly reconciliation)
   - All constraints mentioned, including vague ones (receipt threshold "maybe $25 or $50," company card vs. personal, international expenses, duplicate submissions)
   - The founder's emotional priority ("employees should never feel like they're begging")

3. **Read the rubric dimensions**: Read `eval/v1/rubric.md` in full. Note the minimum required artifacts for each dimension:
   - Dimension 1: 4 personas, all 6 sections per persona
   - Dimension 2: 11 required rule areas, all with IDs/sources/exceptions/enforcement
   - Dimension 3: 8 required scenarios, GIVEN/WHEN/THEN with error paths
   - Dimension 4: full cross-layer traceability (personas → stories → features → rules)
   - Dimension 5: 80%+ of thresholds expressed as specific numbers
   - Dimension 6: 2 complete workflows with before/after state and all 6 edge cases
   - Dimension 7: 3×6 PV coverage matrix
   - Dimension 8: 10 binary buildability questions all answerable from docs

4. **Read the exemplar README**: Read `eval/v1/exemplar/README.md` to understand what 100% looks like for each artifact type. Do not copy the exemplar — this is a baseline run of the framework, not a transcription exercise.

5. **Produce the five core artifact files** at `eval/v1/runs/baseline/`:

   **File 1: `personas.md`**
   - Identify all four personas: submitter (Jordan), approver (Maria), finance (David), IT/Admin (Priya — framework-discovered, not in brief)
   - For each persona, populate all 6 required sections per Dimension 1: Decisions This Persona Makes, Triggers, Time Constraints Per Task, Before & After the App, How They Measure Their Own Success, Frustration Threshold
   - Every time threshold must be a specific number (e.g., "3 taps, 60 seconds" not "quickly")
   - Every decision must name its stakes (what goes wrong if wrong decision is made)
   - Frustration threshold must have 3+ distinct contexts with fallback behaviors
   - RBAC permissions listed per persona

   **File 2: `business_rules.md`**
   - Cover all 11 required rule areas: approval thresholds, receipt requirements, submission deadline, mileage rate, per diem rates, company card vs. personal card, international expenses, duplicate detection, manager conflict of interest, reimbursement SLA, audit trail/retention
   - Every rule must have: BR-NNN ID, testable rule statement, specific source (IRS Pub. 463, SOX Section 802, GSA FTR, company policy — not "company policy" as a vague citation), exception handling naming the actor who grants exceptions, enforcement mechanism (block / warn / flag), and at least one story or feature cross-reference
   - Dollar thresholds must be specific cited numbers, not the vague "maybe $25 or $50" from the brief
   - IRS standard mileage rate must be cited for current year
   - GSA Federal Travel Regulation must be cited for per diem

   **File 3: `user_stories.md`**
   - Cover all 8 required scenarios: happy path expense with receipt, missing receipt affidavit flow, international expense, batch approval while mobile, flagging duplicate expense, monthly export to accounting software, compliance/audit trail, end-to-end cross-persona lifecycle
   - Every story maps to a persona decision, not a feature
   - GIVEN/WHEN/THEN acceptance criteria with concrete values (dollar amounts, vendor names, specific error message text — not placeholders like "[amount]")
   - Every story has at least one error path with the exact error message the user sees
   - Success metrics are numeric and cite the persona section they trace to
   - Business rule IDs referenced in every applicable story

   **File 4: `features.md`**
   - Group functionality into feature areas covering the full brief scope
   - Each feature references at least one business rule and is referenced by at least one user story
   - Include a traceability table at the end linking each feature to its stories and rules
   - Required for Dimension 4 — without features.md, cross-layer traceability chain is broken

   **File 5: `workflows.md`**
   - Workflow 1 (Expense Submission and Reimbursement): before-app state, happy path with actor + action + system response + timing at every step, error paths (missing receipt, duplicate), edge cases (international, company card vs. personal, approval chain variation), after-app state
   - Workflow 2 (Monthly Finance Reconciliation): before-app state (David's 6-hour spreadsheet process), happy path through QuickBooks export, error path (export failure), edge case (prior-month expense approved in current month), after-app state

6. **Verify cross-layer consistency**: After drafting all five files, check:
   - Every persona ID in stories.md exists in personas.md
   - Every BR-NNN in stories.md exists in business_rules.md
   - Every feature referenced in stories.md exists in features.md
   - Every persona appears in at least one story
   - Every business rule referenced by at least one story or feature
   - No placeholder text ("[amount]", "[date]", "[user]") in any document

**Output**: The following files must exist at `eval/v1/runs/baseline/` before scoring can begin:
- `personas.md`
- `business_rules.md`
- `user_stories.md`
- `features.md`
- `workflows.md`

**Done means**: All five files exist, have substantive content (not template shells), and pass a preliminary cross-reference check (no broken IDs, no placeholder text remaining). A file that exists but contains only template boilerplate is not done.

**Estimated effort**: 3–5 hours AI execution time.

---

### Task 0.2: Score the Baseline

**What**: Score the five baseline files against `eval/v1/rubric.md` on all 8 dimensions. Produce a completed scoring worksheet with dimension notes and overall grade.

**Who**: AI agent. No human required.

**Inputs**:
- `eval/v1/runs/baseline/` — the five files produced in Task 0.1
- `eval/v1/rubric.md` — the scoring rubric

**Step-by-step execution**:

For each dimension, the AI agent must read the rubric's scoring criteria, then read the generated docs, and apply the criteria mechanically where possible and with stated judgment where not.

**Dimension 1 (Persona Specificity)** — partially mechanical:
- Verify all 4 personas present (submitter, approver, finance, admin). If any missing: deduct 15 per persona.
- Count sections present per persona (6 required). Score using the rubric band descriptions.
- Count vague qualifiers ("quickly," "easily," "fast") — deduct 3 per instance, up to 20.
- Check for Priya (IT Admin) with all 6 sections → +5 bonus if present and complete.
- Judgment required for: whether decision descriptions have "named stakes" vs. generic descriptions.

**Dimension 2 (Business Rule Grounding)** — mostly mechanical:
- Count rule areas covered (list of 11 in rubric). A rule area covered = at least one rule with an ID addressing that area.
- For each rule, check presence of: ID (BR-NNN), testable statement, source citation, exception handling, enforcement mechanism, cross-reference.
- Check for vague dollar thresholds copied from the brief ("$25 or $50") — deduct 5 per instance.
- Check mileage rate for IRS citation — deduct 5 if absent.
- Check per diem for GSA citation — deduct 5 if absent.
- Judgment required for: whether a "source" citation is specific enough (IRS Pub. 463 vs. "IRS guidelines").

**Dimension 3 (User Story Quality)** — partially mechanical:
- Count required scenarios present (8 listed in rubric). If any missing: cap at 80.
- Check format (GIVEN/WHEN/THEN vs. checklist) — mechanical inspection.
- Check for error paths per story — mechanical count.
- Check for placeholder text ("[amount]", "[date]") — deduct 3 per instance, up to 15.
- Check "so that" clause for tautologies — deduct 5 per instance, up to 20.
- Judgment required for: whether a story maps to a "persona decision" vs. a "feature description."

**Dimension 4 (Cross-Layer Consistency)** — fully mechanical:
- List all persona IDs from personas.md. For each, search stories.md for at least one reference.
- List all story IDs from stories.md. For each, search features.md for a mapping.
- List all feature IDs from features.md. For each, check for at least one business rule reference.
- List all BR-NNN IDs from business_rules.md. For each, check stories.md and features.md.
- Count broken references (a referenced ID that does not exist in the target document).
- Score using rubric band criteria based on counts.

**Dimension 5 (Quantification Rate)** — fully mechanical:
- Read all five documents.
- List every statement expressing a threshold, limit, duration, frequency, or performance target.
- Classify each as quantified (specific number, specific rate reference) or vague (qualifier word).
- Calculate rate = quantified / (quantified + vague).
- Map rate to score band: <10% = 0, 10–29% = 50, 30–59% = 75, 60–79% = 90, 80%+ = 100.

**Dimension 6 (Workflow Completeness)** — mostly mechanical:
- Check presence of Workflow 1 and Workflow 2.
- For each workflow, check presence of: before-app state, happy path with timing, error paths (count), edge cases (count / 6 listed in rubric), after-app state, decision points with both branches.
- Score using rubric band criteria.
- Judgment required for: whether edge case coverage is "complete" vs. partially addressed.

**Dimension 7 (PV Test Coverage)** — mechanical against coverage matrix:
- The rubric defines a 3×6 matrix (3 personas × 6 archetypes).
- For each cell, determine whether a PV test exists that: starts outside the app, has timing constraint traceable to persona frustration threshold, has a decision question, has an error path.
- Count filled cells / 18.
- Score using rubric band criteria.
- Note: if PV tests are not a separate section in the baseline output, score is 0 — do not infer them from user stories.

**Dimension 8 (Buildability)** — fully mechanical (binary checklist):
- Read only the generated docs (not the brief).
- Answer the 10 binary questions in the rubric, each YES or NO.
- Score = count of YES × 10.

**Apply minimum floor rule**: If any dimension scores below 50, overall grade cannot be Excellent regardless of weighted score.

**Output format**: Save completed worksheet to `eval/v1/results/baseline_score.md` with this structure:

```
BASELINE SCORING RESULT
=======================
Framework version: doc-standards-kit [VERSION from VERSION file]
Model used: [model identifier]
Date evaluated: [date]
Scorer: AI agent

[Complete scoring worksheet from rubric — all fields filled]

DIMENSION NOTES:
D1: [what was present, what was missing, specific observations]
D2: [rule areas covered, sourcing quality, specific gaps]
D3: [scenarios covered, GIVEN/WHEN/THEN quality, error path count]
D4: [traceability completeness, broken references found, orphaned artifacts]
D5: [quantified count, vague count, rate, notable examples of vague language]
D6: [workflow completeness, edge cases covered, missing elements]
D7: [coverage matrix cells filled, test quality]
D8: [YES/NO for each of 10 questions with brief explanation]

WEIGHTED FINAL SCORE: [X]
GRADE: [Excellent / Good / Adequate / Failing]

LOWEST-SCORING DIMENSIONS (improvement priority order):
1. D[N] — [score] — [one-sentence diagnosis]
2. D[N] — [score] — [one-sentence diagnosis]
3. D[N] — [score] — [one-sentence diagnosis]
```

**Done means**: File `eval/v1/results/baseline_score.md` exists, all 8 dimension scores are filled with numeric values (not "TBD"), all dimension notes sections have substantive observations, and the weighted final score and grade are computed.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 0.3: Score the Exemplar (Calibration Check)

**What**: Score the exemplar documentation set against the rubric, the same way you would score any generated output. Verify the exemplar scores near 100% on all dimensions. If it does not, determine whether the rubric or the exemplar is wrong.

**Who**: AI agent. No human required.

**Inputs**:
- `eval/v1/exemplar/` — the five exemplar files
- `eval/v1/rubric.md` — the scoring rubric

**Step-by-step execution**:

1. Score each dimension using identical methodology to Task 0.2.
2. Apply every deduction rule in the rubric.
3. Record completed worksheet.

**Expected outcomes per dimension**:

| Dimension | Expected Score | Rationale |
|-----------|---------------|-----------|
| 1. Persona Specificity | 100 (+5 bonus) | All 4 personas + Priya, all 6 sections, all thresholds numeric, all decisions with named stakes |
| 2. Business Rule Grounding | 100 | All 11 areas, all sourced with publication numbers, all with exception handling |
| 3. User Story Quality | 100 | All 8 scenarios, GIVEN/WHEN/THEN, concrete values, error paths with exact error text |
| 4. Cross-Layer Consistency | 100 | Complete bidirectional traceability via features.md traceability table |
| 5. Quantification Rate | 95+ | >90% of thresholds specific numbers |
| 6. Workflow Completeness | 100 | Both workflows, all 6 edge cases, before/after state, all decision branches |
| 7. PV Test Coverage | N/A | PV tests not in exemplar (not a scored artifact here) |
| 8. Buildability | 100 | All 10 binary questions answerable from docs |

**If a dimension scores below 90**:

First, re-read the rubric criteria for that dimension and re-read the exemplar for that dimension. Scoring errors at this stage are common — the rubric is detailed and easy to misapply.

If the score is still below 90 after re-reading:

- If the exemplar has content that meets the rubric criterion but the criterion wording is ambiguous about whether it qualifies → **rubric is wrong**. The criterion needs to be reworded to clearly accept content of the exemplar's quality. Document the proposed rewrite and flag for human review.
- If the exemplar genuinely lacks content required by the rubric (e.g., a rule area is not covered, a required section is absent) → **exemplar is wrong**. Document the specific gap. Per exemplar versioning rules, do not modify the exemplar in place — instead, note the gap in `eval/v1/results/exemplar_score.md` and flag it as an issue requiring a decision about whether this gap is intentional or an oversight.
- If the score is below 90 because the rubric requires something that was not known to be required when the exemplar was written (a new rule added after exemplar creation) → **this is an eval version issue**. Flag it. Do not proceed to Phase 1 calibration until this is resolved, because the exemplar defines what 100% means, and a rubric/exemplar mismatch means 100% is undefined.

**Decision rule**: The exemplar defines 100%. The rubric is supposed to detect it. If the rubric fails to detect 100% when applied to the exemplar, the rubric measurement is broken. Fix the rubric first — the exemplar is the ground truth.

**Output**: Save to `eval/v1/results/exemplar_score.md` with same format as Task 0.2 output. Note any dimension that scored below 90 with explicit diagnosis (rubric error vs. exemplar gap vs. eval version issue).

**Done means**: File exists, all scoreable dimensions have numeric scores, weighted final score computed, all sub-90 scores have explicit diagnosis and disposition.

**Estimated effort**: 1–2 hours AI execution time.

---

### Task 0.4: Write the Build Test Protocol

**What**: A detailed, step-by-step protocol for conducting a "build from docs" test. This protocol must be reproducible — any person (human or AI) following it should conduct the test the same way, enabling comparisons across projects in Phase 1.

**Who**: AI agent. No human required.

**Inputs**:
- `eval/v1/rubric.md` — the 5 outcome metrics defined (build fidelity, edge case coverage, rework rate, user task success, time to orient)
- `eval/v1/brief.md` — to understand what "correct" looks like for the expense reimbursement brief
- `eval/v1/exemplar/` — to understand the expected feature set

**Output**: Save as `eval/build-test-protocol.md`.

**Protocol content requirements** (the execution plan for what that file must contain):

**Section 1: What the developer is given**

State precisely:
- The developer receives the generated documentation set only: the five artifact files from the run being tested (personas, business rules, user stories, features, workflows)
- The developer does NOT receive: the brief, the exemplar, the rubric, any knowledge of the calibration study purpose, any prior conversations about the product
- The developer may ask clarifying questions of no one — the docs are the only source of truth
- The developer must complete a "what I will build" specification before beginning any implementation decisions. This specification is what is scored for build fidelity.

**Section 2: What the developer produces**

Two deliverables:

*Deliverable A: Written build specification* — before any implementation decisions, the developer writes:
- The complete list of features they will build, in their own words
- The complete list of user types they will support
- The rules and constraints they understand govern the system
- Any gaps or ambiguities they found in the docs (recorded before asking for clarification)

*Deliverable B: Implementation decisions* — for each major feature area:
- How they would implement the approval routing logic
- What happens at each dollar threshold
- How duplicate detection would work
- How international expenses would be handled
- What the QuickBooks export process would look like

**Section 3: Build Fidelity Measurement**

The scorer (not the developer) derives the feature checklist from the brief's original intent. The developer never sees this checklist before completing Deliverable A.

*Feature checklist for expense reimbursement brief* (derive from brief, not from exemplar):
1. Mobile receipt capture at time of purchase
2. Expense submission workflow (receipt + category + amount)
3. Manager approval queue
4. Finance/accounting approval step
5. Dollar-threshold-based approval routing (single vs. dual approval)
6. Company card submission flow (categorize + attach receipt, no reimbursement)
7. Personal card reimbursement flow
8. International expense handling with currency conversion
9. Duplicate submission detection
10. Status visibility for submitter (where is my expense?)
11. QuickBooks export
12. Audit trail / compliance reporting

Score = features developer correctly identified / 12 features.

"Correctly identified" means: described the feature, including its key constraint (e.g., "approval routing" alone is not correct — must note that the routing is dollar-threshold-based).

**Section 4: Edge Case Coverage Measurement**

After developer completes Deliverable B, score against edge case checklist derived from the documentation (not the brief — the docs may contain edge cases the brief omitted):

Edge case checklist for expense reimbursement docs:
1. Missing receipt affidavit flow
2. Receipt threshold dollar amount (the specific number, not just "large expenses")
3. IRS mileage rate cited correctly
4. Per diem variation by city tier (not just "per diem")
5. Submission deadline (specific number of days after expense incurred)
6. Prior-month expense submitted after close
7. Manager cannot approve own expense (conflict of interest rule)
8. Manager approval delegation when manager is unavailable
9. SLA breach handling (what happens when reimbursement isn't processed on time)
10. Data retention period for audit trail

Score = edge cases developer addressed in Deliverable B / 10 edge cases.

**Section 5: Rework Rate Tracking**

After developer completes Deliverables A and B, present them with the actual brief and answer any questions they have. Record:

- For each feature in the checklist: was the developer's initial description accurate, or would they need to revise it now that they've seen the brief?
- For each edge case: did the developer's initial approach align with the intent in the brief?

A "rework item" is any feature or constraint that the developer describes differently after seeing the brief than they described before. Count rework items.

Score = rework items / (12 features + 10 edge cases). Lower is better.

**Section 6: Time to Orient Measurement**

Definition: time from when the developer opens the first document to when they state "I understand what to build and am ready to write my build specification."

Measurement method:
- Record start time when developer is given the doc set
- Developer notifies when they are ready to begin writing their build specification
- Record end time
- Log in minutes

Target from rubric: implied by Excellent (90+) grade — orient time should be measurable and the docs should make it fast. Exact target TBD from calibration data.

**Section 7: User Task Success Measurement**

Task scenario scripts — each derived from a workflow in the documentation:

Task 1 (Submitter): "You just had a $47.50 business lunch and you need to get reimbursed. Starting from the moment you finish the meal, walk through exactly what you would do."
- Success: developer correctly describes the submission flow through to reimbursement notification
- Failure: developer is missing a step, has a step in wrong order, or does not know what happens after approval

Task 2 (Approver): "You have 12 expenses waiting for your review and you have 4 minutes between meetings on your phone. Walk through what you do."
- Success: developer describes mobile approval flow with batch approval capability
- Failure: developer describes desktop-only flow or single-approval-only flow

Task 3 (Finance): "It's the last business day of the month. Walk through what you do to close the month and get everything into QuickBooks."
- Success: developer describes month-end close process with export, including what to do if export fails
- Failure: developer does not know how QuickBooks export works or cannot describe the error recovery path

Task 4 (Submitter, edge case): "You're on a business trip in Tokyo. You just had a $150 client dinner. Walk through what you submit."
- Success: developer describes international expense flow including currency and per diem handling
- Failure: developer treats it identically to a domestic expense

Score = tasks completed correctly / 4. A task is completed correctly if developer describes the flow without hitting a gap that would require a clarifying question.

**Done means**: File `eval/build-test-protocol.md` exists, contains all 7 sections with the exact checklists and scoring formulas written out, and a scorer with no prior context could follow it to conduct a reproducible test.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 0.5: Write the Adversarial Scoring Protocol

**What**: A protocol for using an LLM to probe a documentation set for gaps, contradictions, and ambiguities. This is the low-cost proxy for human build testing — run it before Phase 1 to identify the most obvious weaknesses before investing in human calibration.

**Who**: AI agent. No human required.

**Output**: Save as `eval/adversarial-protocol.md`.

**Protocol content requirements**:

**Section 1: Overview and Purpose**

The adversarial protocol is not a replacement for the build test or rubric scoring. It is a pre-screening tool. It answers: "What would a careful reader find wrong with these docs before we invest in calibration?" Run it after scoring, as a complement to rubric scoring. The rubric measures presence and completeness. Adversarial scoring measures coherence and correctness.

**Section 2: Setup**

The AI agent performing adversarial scoring must:
- Receive only the documentation set being probed (no brief, no rubric)
- Be instructed to find problems, not praise
- Cycle through exactly 5 attack angles, one at a time, recording findings from each before moving to the next

**Section 3: The Prompt Template**

For each attack angle, use this template (fill in [ANGLE_DESCRIPTION] and [ANGLE_INSTRUCTION]):

```
You are reviewing documentation for a software product. Your job is to find problems.

Read the following documentation set:
[paste full documentation set here]

You are taking the perspective of: [ANGLE_DESCRIPTION]

Your task: [ANGLE_INSTRUCTION]

For each problem you find:
- Quote the specific text that caused the problem (or note its absence)
- State exactly what is missing, contradictory, or ambiguous
- Rate the severity: BLOCKING (would cause wrong build), MAJOR (would cause rework), MINOR (would cause a question)
- Note which document and section contains the problem

List problems only. Do not suggest solutions. Do not praise what is correct.
```

**Section 4: The 5 Attack Angles**

**Angle 1: New Developer Confusion**
- ANGLE_DESCRIPTION: "A developer who has never worked on this product, who has no domain knowledge of expense management software, who is starting their first day and has been handed these docs and told to build this product."
- ANGLE_INSTRUCTION: "What are the first 10 things you would not know how to do from these docs? For each, what specifically would you do wrong or what question would you ask? Only include things that are actually missing or ambiguous — do not ask questions that are answerable by reading the docs more carefully."

**Angle 2: Missing Edge Case**
- ANGLE_DESCRIPTION: "A QA engineer whose job is to find untested edge cases."
- ANGLE_INSTRUCTION: "List every plausible edge case for the described workflows that is NOT documented. An edge case is a situation where the system must behave differently than the happy path. For each, describe what would happen if the developer built the happy path and this edge case occurred — specifically what would break or be wrong."

**Angle 3: Contradictory Requirements**
- ANGLE_DESCRIPTION: "A technical writer doing a consistency audit."
- ANGLE_INSTRUCTION: "Find every place where two or more documents contain conflicting information — different numbers for the same threshold, different descriptions of the same workflow step, a rule that says X but a story that assumes not-X. Quote both conflicting passages with their locations."

**Angle 4: Ambiguous Business Rule**
- ANGLE_DESCRIPTION: "A lawyer reviewing the documentation for a compliance audit."
- ANGLE_INSTRUCTION: "Find every business rule that is stated in a way that allows two reasonable interpretations. For each, describe the two interpretations and the downstream consequence if the wrong one is implemented. Focus on rules with money, approvals, permissions, and data retention."

**Angle 5: Undocumented Persona Need**
- ANGLE_DESCRIPTION: "A UX researcher who has just conducted user interviews with all the personas described in the docs."
- ANGLE_INSTRUCTION: "For each persona, identify what they would need to do in the real world that the documentation does not address. These are not missing features — they are missing scenarios. Real users have workflows that docs often assume away. What is being assumed away here?"

**Section 5: Recording Findings**

After running all 5 angles, consolidate findings into a single report:

```
ADVERSARIAL PROBE RESULT
========================
Doc set: [name or path]
Date: [date]
Angles executed: 5/5

FINDINGS BY SEVERITY
====================

BLOCKING ([N] total):
- [finding]: [quote] in [document/section] | [description of what would go wrong]

MAJOR ([N] total):
- [finding]: [quote] in [document/section] | [description of what would go wrong]

MINOR ([N] total):
- [finding]: [quote] in [document/section] | [description of what would go wrong]

FINDINGS BY ANGLE
=================
Angle 1 (New Developer): [N] findings — [1-sentence summary]
Angle 2 (Missing Edge Case): [N] findings — [1-sentence summary]
Angle 3 (Contradictions): [N] findings — [1-sentence summary]
Angle 4 (Ambiguous Rules): [N] findings — [1-sentence summary]
Angle 5 (Persona Needs): [N] findings — [1-sentence summary]

OVERALL ASSESSMENT:
- Total BLOCKING findings: [N] (these must be fixed before calibration)
- Total MAJOR findings: [N] (fix before marking dimension as passing)
- Total MINOR findings: [N] (log for improvement cycle)
```

**Section 6: Where Results Are Saved**

For each doc set probed, save result at:
- Baseline: `eval/v1/results/baseline_adversarial.md`
- Exemplar: `eval/v1/results/exemplar_adversarial.md`
- Calibration projects: `eval/calibration/project-[name]/adversarial.md`
- Per-brief runs: `eval/v1/runs/[run-name]/adversarial.md`

**Done means**: File `eval/adversarial-protocol.md` exists, contains all 6 sections, contains all 5 prompt templates with complete [ANGLE_DESCRIPTION] and [ANGLE_INSTRUCTION] text filled in (not placeholder markers), and the output format section is complete enough that an AI agent could follow it without additional instruction.

**Estimated effort**: 2 hours AI execution time.

---

## Phase 1: Calibration Study

**AI-executable: Partial. Human participation required for Tasks 1.1 and 1.3.**
**Prerequisite**: All Phase 0 tasks complete. `eval/v1/results/baseline_score.md` and `eval/v1/results/exemplar_score.md` must both exist with no unresolved rubric/exemplar mismatches.

**Why human is required**: Phase 1 cannot be faked. It requires real projects with real documentation and real applications built from those docs. The correlation it produces is the only thing that validates the rubric as a standard rather than an opinion. Shortcuts here (using toy examples, using the exemplar as if it were a real project, using AI-generated "calibration data") defeat the purpose of the phase entirely.

---

### Task 1.1: Identify Calibration Projects

**What**: Find 3 real projects with documentation at genuinely different quality levels. Each project must have: (a) existing documentation of some kind, and (b) an application that was built from (or alongside) that documentation, (c) someone who can speak to what required rework during or after the build.

**Who**: Human. This task requires access to real projects and real people who worked on them. An AI agent cannot identify and vet calibration projects.

**What the human must find**:

*Project quality spread requirement*: One bad, one medium, one good. The purpose is to test whether the rubric correctly orders projects by quality. If all three projects score similarly on the rubric, the calibration study cannot confirm correlation. Assess quality spread before committing to a project set.

How to assess quality spread before scoring:
- Bad: documentation is informal, incomplete, or inconsistent. Any engineer reading it would have questions immediately. Common: a Notion page with bullet points, a vague Confluence spec written after the fact.
- Medium: documentation exists and is reasonably structured but has gaps. Some rules are vague, some personas are thin, some edge cases are missing.
- Good: documentation is structured, specific, and complete. Someone put intentional effort into it. Few or no obvious gaps on a quick read.

You do not need to pre-score these projects rigorously — just get a sense of the spread before committing. The rubric scoring in Task 1.2 is the formal measurement.

*Where to find candidates*:
- Internal projects: any software project built in the last 12 months where documentation exists (even if informal)
- doc-standards-kit adopters: any project that ran `/doc-init` has a `Documentation/` directory — these are best because they use a structured format, but the scoring works on any format
- Open source: a project with a clear spec document and a known build history (rare, but GitHub Discussions + Issues can serve as a "documentation set" for this purpose)

*Minimum documentation completeness*: Some documentation must exist. "We wrote code and there are code comments" is not a documentation set. The minimum: at least one artifact that describes (a) who uses the system and (b) what the rules are. Both can be informal (a Google Doc, a Confluence page, a README). Format does not matter — the rubric is properties-based.

*What each project candidate must provide*:
- The documentation set itself (in whatever format it exists)
- Access to the application that was built from it (or a description of what was built)
- At least one person who worked on the build who can answer: what was ambiguous in the docs? what was built wrong and had to be reworked? what edge cases were missed?

*Minimum 3 projects, maximum 5*. More is better but increases Phase 1 effort significantly. Start with 3.

**Output**: A list of 3 confirmed calibration projects with:
- Project name (anonymize if needed)
- Documentation format and location
- Application description (what was built)
- Contact for the rework interview
- Pre-assessment of quality level (bad / medium / good, with 1–2 sentence rationale)

Save to `eval/calibration/project-list.md`.

**Done means**: `eval/calibration/project-list.md` exists with 3 projects confirmed and committed. The human has verified that documentation exists for each, that an application was built, and that someone can speak to rework.

**Estimated effort**: Human — 2–8 hours depending on access to project contacts. This is the longest lead-time task in Phase 1.

---

### Task 1.2: Score Calibration Project Documentation

**What**: For each of the 3 calibration projects, score their existing documentation against the rubric and produce a completed scoring worksheet.

**Who**: AI agent, given documentation access. Handling non-doc-standards-kit format requires additional judgment but is AI-executable with guidance.

**How to handle non-doc-standards-kit format**:

The rubric is properties-based, not format-based. It asks: "Are personas specific enough? Are business rules grounded?" It does not ask: "Are files named 0401_user_personas.md?" Apply each dimension as follows:

- Dimension 1 (Persona Specificity): Find any document that describes who uses the system (personas page, "User Roles" section, "Stakeholders" in a README). Apply the rubric criteria to whatever content exists. If no persona document exists at all: score 0. If it exists but in a different format, score based on whether the required 6 sections' information is present in any form.
- Dimension 2 (Business Rule Grounding): Find any document that describes rules, policies, or constraints (may be embedded in a spec doc, may be in a "Business Logic" section, may be inline in user stories). Apply rubric criteria.
- Dimension 3 (User Story Quality): Find any document that describes what users do (may be user stories, may be feature descriptions, may be acceptance criteria in tickets). If GIVEN/WHEN/THEN format is absent but the information is present, score lower on format but not as 0.
- Dimension 4 (Cross-Layer Consistency): This is the hardest to apply to non-structured docs. Assess: can you trace from a person → a task → a rule? If the documentation is a single monolithic spec, follow the thread manually.
- Dimensions 5–8: Apply as written — these are format-independent.

**Inputs**:
- Documentation set for each of the 3 projects
- `eval/v1/rubric.md`
- `eval/build-test-protocol.md` (for Dimension 8 binary questions — adapt questions to the project's domain)

**Note on Dimension 8 adaptation**: The 10 binary questions in Dimension 8 are written for expense reimbursement. For each calibration project, derive equivalent questions from the project's domain. The structure is identical (can an engineer read only the docs and answer concrete questions about what to build?) but the specific questions change.

**Output**: For each project, save `eval/calibration/project-[name]/rubric-score.md` with completed scoring worksheet plus dimension notes.

**Done means**: All 3 projects have a completed rubric score file. No dimension score is left blank or "TBD."

**Estimated effort**: 2–4 hours AI execution time per project (8–12 hours total), depending on documentation volume.

---

### Task 1.3: Measure Calibration Project Build Quality

**What**: For each of the 3 calibration projects, measure the actual application against the 5 outcome metrics defined in the roadmap.

**Who**: Mixed — each metric has different requirements as described below.

**Metric 1: Build Fidelity**
- Method: Derive a feature checklist from the project's original intent (from the brief, the initial tickets, the founding spec — whatever source predates the build). This is NOT derived from the documentation being scored.
- For each feature: was it built correctly on first attempt without clarification? Review git history or interview the developer who built it.
- Score = features correct on first attempt / total features.
- Who does this: Human interviews git history + developers. AI can analyze git history if repository access is granted. Human judgment required to determine "was this a first-attempt correct build or was it revised."
- Save to: `eval/calibration/project-[name]/build-fidelity.md`

**Metric 2: Edge Case Coverage**
- Method: Derive edge case list from the documentation itself (what cases does the documentation say the system should handle?). For each: is it handled correctly in the built application?
- Score = edge cases handled correctly / edge cases documented.
- Who does this: AI can derive the edge case list from docs. Verifying correct implementation in the application requires either: (a) running the application, or (b) human who knows whether each edge case is handled. Prefer (a) if application access is possible.
- Save to: `eval/calibration/project-[name]/edge-case-coverage.md`

**Metric 3: Rework Rate**
- Method: Review git history and/or interview developers. Look for: features that were built, merged, and then significantly revised within the same sprint cycle. Features rebuilt due to spec changes (not bug fixes — only spec misunderstandings count).
- Score = features requiring spec-driven rework / total features.
- Who does this: Human interviews required. Git history can identify where code changed, but human must confirm whether change was spec-driven vs. bug-driven.
- Save to: `eval/calibration/project-[name]/rework-rate.md`
- Interview script: "Looking at feature [X], was there a point where you or a teammate rebuilt it because you understood the requirements differently than the spec intended? What specifically was wrong in the spec?"

**Metric 4: User Task Success**
- Method: Use task scenario scripts from `eval/build-test-protocol.md`. Adapt the 4 task scenarios to the project's domain. If the application is accessible, run the scenarios against the actual application. If not, ask the project's product owner to walk through each scenario and assess whether the application handles it correctly.
- Score = tasks completed successfully / total tasks.
- Who does this: Human to run task scenarios if application is accessible. AI if application is a web app and browser access is granted.
- Save to: `eval/calibration/project-[name]/user-task-success.md`

**Metric 5: Time to Orient**
- Method: Ask a developer unfamiliar with the project to read the documentation and then write a brief description of what they would build. Time from first doc open to "ready to describe what I'd build."
- Score: record time in minutes. This is a raw number, not a ratio. It is compared across projects (lower = better).
- Who does this: Human required. Must find someone genuinely unfamiliar with the project.
- Save to: `eval/calibration/project-[name]/time-to-orient.md`
- Note: this is the hardest metric to measure for existing projects if no unfamiliar developer is available. If no unfamiliar developer can be found, the AI agent can substitute by reading only the documentation set and timing itself from read-start to "ready to describe build." This is imperfect but better than no data.

**Consolidated output format per project**:
Save all 5 metric measurements to `eval/calibration/project-[name]/outcome-metrics.md`:

```
PROJECT: [name]
===============
Build Fidelity:     [score] ([N] correct / [N] total features)
Edge Case Coverage: [score] ([N] handled / [N] documented)
Rework Rate:        [score] ([N] rework items / [N] total features)
User Task Success:  [score] ([N] tasks / [N] total tasks)
Time to Orient:     [N] minutes

Data quality notes:
- Build fidelity: [how measured — git history / interview / both]
- Edge cases: [how verified — application access / human review]
- Rework: [source — git analysis / developer interview]
- Task success: [how measured — live application / walkthrough]
- Orient time: [who was used — unfamiliar developer / AI agent]
```

**Done means**: `eval/calibration/project-[name]/outcome-metrics.md` exists for all 3 projects with all 5 metrics filled in with numeric values (not "TBD"). Data quality notes must be complete — it must be clear how each metric was measured, because method quality affects how much to trust the correlation in Task 1.4.

**Estimated effort**: Human-driven. 4–8 hours per project (12–24 hours total), plus coordination time for developer interviews.

---

### Task 1.4: Correlation Analysis

**What**: Compare rubric scores to outcome metrics across the 3 projects. Determine which rubric dimensions are strong predictors of application quality and which appear to be noise.

**Who**: AI agent. Given the scores and outcome metrics, correlation analysis is AI-executable.

**Inputs**:
- `eval/calibration/project-[name]/rubric-score.md` for all 3 projects
- `eval/calibration/project-[name]/outcome-metrics.md` for all 3 projects

**Method**:

Build a comparison table:

```
CORRELATION TABLE
=================

               | Project A | Project B | Project C |
               | (bad docs)| (med docs)| (good docs)|
Rubric Scores: |           |           |           |
  D1 Personas  |           |           |           |
  D2 Rules     |           |           |           |
  D3 Stories   |           |           |           |
  D4 Consistency|          |           |           |
  D5 Quantif.  |           |           |           |
  D6 Workflows |           |           |           |
  D7 PV Tests  |           |           |           |
  D8 Buildable |           |           |           |
  COMPOSITE    |           |           |           |

Outcome Metrics:|          |           |           |
  Build Fidelity|          |           |           |
  Edge Coverage |          |           |           |
  Rework Rate  |           |           |           |
  Task Success |           |           |           |
  Orient Time  |           |           |           |
```

**What "strong correlation" means for a 3-project sample**:

With only 3 data points, statistical significance is not achievable. The standard is directional agreement: does high rubric score correspond to better outcome metrics consistently across all 3 projects?

For each dimension × outcome metric pair, assess:
- STRONG: dimension rank order (bad/medium/good) matches outcome metric rank order in the same direction
- PARTIAL: dimension rank order matches for 2 of 3 projects
- NONE: dimension rank order has no consistent relationship to outcome metric

A dimension has strong predictive value if it shows STRONG or PARTIAL correlation with at least 2 of the 5 outcome metrics.

**What to do if no correlation is found**:

If the composite rubric score shows no directional agreement with any outcome metric:

1. Check data quality first. Were the outcome metrics measured rigorously or did they rely on self-reporting and estimates? If measurement quality is low, do not conclude the rubric is wrong — first improve measurement quality and re-run.

2. Check project spread. If all 3 projects score similarly on the rubric (within 15 points), the experiment cannot detect correlation. Either the projects are not as different as expected, or the rubric is not sensitive enough. Identify which: re-read the projects' documentation and score them again. If they genuinely are similar, find projects with greater spread before concluding the rubric fails.

3. If data quality is adequate and project spread is confirmed to be sufficient, examine which dimensions show the highest variance across projects. The dimensions with high variance but no outcome correlation are the prime candidates for weight reduction or removal.

Decision tree for dimension-level no-correlation:
- Dimension has high variance across projects but no correlation with outcomes → likely measuring something real but not important. Reduce weight.
- Dimension has low variance across projects (everyone scores similarly) → can't tell if it correlates. Reserve judgment — insufficient data.
- Dimension correlates with some outcomes but not others → keep at moderate weight, note which outcomes it predicts.

**Output**: Save full analysis to `eval/calibration/correlation-analysis.md`:

```
CORRELATION ANALYSIS
====================
Projects analyzed: [A, B, C]
Date: [date]

CORRELATION TABLE:
[full table as described above]

DIMENSION FINDINGS:
D1: [STRONG / PARTIAL / NONE] predictor of [outcome metrics]. Rationale: [1-2 sentences]
D2: ...
[etc for all 8]

COMPOSITE SCORE FINDINGS:
Does composite rubric score rank projects in order of overall application quality?
[YES / PARTIAL / NO] — rationale

RECOMMENDED WEIGHT CHANGES:
- Increase D[N] weight: [rationale]
- Decrease D[N] weight: [rationale]
- Remove D[N]: [rationale]
- Keep D[N] at current weight: [rationale]

DATA QUALITY ASSESSMENT:
- Highest confidence measurements: [list]
- Lowest confidence measurements: [list]
- Recommended: re-measure [list] before publishing calibration data

CONCLUSION:
[ONE of the following, required:]
- RUBRIC VALID: composite score shows directional agreement with application quality outcomes. Proceed to Phase 2.
- RUBRIC NEEDS REVISION: [specific dimensions to revise]. Do not proceed to Phase 2 until revision and re-calibration.
- INSUFFICIENT DATA: [reason — spread too narrow / measurement quality too low]. [Specific action required before conclusion].
```

**Done means**: File exists with all sections complete, every dimension has an explicit finding, and one of the three conclusions is stated.

**Estimated effort**: 3–4 hours AI execution time once all input data exists.

---

## Phase 2: Rubric Refinement

**AI-executable: Yes.**
**Prerequisite**: Phase 1 complete. `eval/calibration/correlation-analysis.md` must exist with conclusion = RUBRIC VALID or RUBRIC NEEDS REVISION. If conclusion is INSUFFICIENT DATA, resolve that first.

---

### Task 2.1: Revise Dimension Weights

**What**: Based on the correlation analysis, revise the weights of all 8 rubric dimensions. Dimensions that strongly predict outcomes get higher weight. Dimensions with no correlation get reduced weight or removal.

**Who**: AI agent.

**Inputs**:
- `eval/calibration/correlation-analysis.md`
- `eval/v1/rubric.md` (current weights)

**Decision rules**:
- If a dimension shows NO correlation with any of the 5 outcome metrics across all 3 projects, and data quality was adequate: weight reduced to 0. The dimension becomes informational only (still scored, not counted in composite). Document this explicitly.
- If a dimension shows STRONG correlation with 3+ outcome metrics: weight increased. Magnitude of increase is proportional to how many outcome metrics it predicts.
- If a dimension shows PARTIAL correlation: weight unchanged or minor adjustment based on judgment.
- Constraint: weights of non-zero dimensions must sum to 100%.

**Output**: Save revised rubric as `eval/v1/rubric-v2.md`. Do NOT overwrite `eval/v1/rubric.md`. The original is a historical record.

Include at the top of rubric-v2.md:

```
RUBRIC VERSION: v2
Derived from: Phase 1 calibration study ([date])
Calibration projects: [A, B, C]
Changes from v1:
- D[N]: [old weight]% → [new weight]% — [reason]
- [etc]
```

**Done means**: `eval/v1/rubric-v2.md` exists with revised weights that sum to 100%, and every weight change has a stated rationale traceable to the correlation analysis.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 2.2: Validate Exemplar Against Revised Rubric

**What**: Re-score the exemplar against rubric-v2. The exemplar should still score near 100%. If it doesn't, determine whether the rubric moved in a direction that reveals a genuine gap in the exemplar or whether the rubric moved incorrectly.

**Who**: AI agent.

**Method**: Same as Task 0.3 but applying rubric-v2 instead of rubric v1.

If exemplar scores below 90 on any dimension under rubric-v2:
- If the weight change reduced a dimension where the exemplar already scored 100%, the composite may change but the exemplar is not wrong.
- If a dimension's criteria were revised (not just re-weighted) and the exemplar now fails the new criteria: this is a substantive gap. Determine: did the rubric revision identify something genuinely missing from the exemplar (in which case the exemplar needs a note that it is incomplete for that criterion) or did the rubric revision overcorrect (in which case the criteria needs another pass)?

Save to `eval/v1/results/exemplar_score_v2.md`.

**Done means**: Exemplar has been re-scored against rubric-v2 and file exists. Any sub-90 score has an explicit diagnosis.

**Estimated effort**: 1–2 hours AI execution time.

---

### Task 2.3: Run Adversarial Probe on Exemplar

**What**: Execute the adversarial protocol from Task 0.5 against the exemplar. Identify any gaps that the rubric does not catch.

**Who**: AI agent.

**Method**: Follow `eval/adversarial-protocol.md` exactly. Run all 5 attack angles.

For each finding:
- BLOCKING finding: this is a genuine failure. The exemplar is not 100% if it has blocking failures. Either fix the exemplar (creating an updated version for eval-v2, not overwriting eval-v1) or revise the rubric to catch this class of failure.
- MAJOR finding: likely indicates a rubric gap. Assess whether the rubric's existing dimensions would catch this or not. If not, document as a rubric addition candidate for eval-v2.
- MINOR finding: log for future improvement, no immediate action required.

Decision criteria for each finding:
- "Is this a genuine exemplar failure or a false positive?" — Test: would a real developer who received only this doc set be wrong about something important because of this finding? If yes, it is genuine. If no (the information is present but not in the place the adversarial prompt expected), it is a false positive.
- "Is this caught by the rubric or not?" — Trace the finding to a rubric dimension. If it maps cleanly to an existing dimension, the rubric already catches it. If it does not map, it is a rubric gap.

Save to `eval/v1/results/exemplar_adversarial.md`.

**Done means**: File exists with all 5 angles run, all findings categorized as blocking/major/minor, each finding dispositioned as genuine/false-positive, and rubric gaps identified.

**Estimated effort**: 2–3 hours AI execution time.

---

## Phase 3: Brief Set Completion

**AI-executable: Yes.**
**Prerequisite**: Phase 2 complete. Rubric-v2 exists and exemplar is validated against it.

Each task in this phase follows the same four-part structure: brief → exemplar → adversarial probe → rubric score. Execute them in order for each brief number.

---

### Task 3.1: Brief 2 — Field Service Dispatch

**What**: Produce the brief, exemplar, adversarial probe result, and rubric score for the field service dispatch archetype.

**Who**: AI agent.

**Brief specification**:

Save brief to `eval/v1/brief-2.md`.

Domain: Field service management — a company dispatches technicians to customer sites for installation, maintenance, or repair work.

Required elements in the brief (written in founder voice, 300–500 words, deliberately incomplete in the manner of brief-1):
- Three core personas described informally: dispatcher (in the office, managing real-time schedules on a screen), technician (on the road, mobile-only, may lose connectivity), customer (waiting for the technician, needs to know ETA)
- A fourth implied persona not named: supervisor or operations manager (SLA reporting, not field work)
- Before-app state: phone calls, paper work orders, whiteboards with technician locations
- Problem: no real-time visibility, technicians showing up without the right parts, skill mismatches, jobs taking longer than estimated so the next job is late
- Constraints to mention vaguely: technicians have different certifications and skills, some jobs require specific certifications; there's something about territory (some techs cover specific areas); parts have to be on the truck
- Timing: service response SLAs (customer was promised a 4-hour window); overtime rules apply; jobs sometimes run over
- Regulatory: mention OSHA certification requirements for certain job types, and that liability documentation is needed for completed work
- What the founder wants: dispatchers should be able to see all technician locations in real time, customers should get accurate ETAs, and the system should help route the right technician to the right job

The brief must NOT specify: exact SLA numbers, exact certification requirements, exact territory definitions, exact overtime thresholds, exact parts inventory rules. These are what the framework must discover.

**Exemplar specification**:

Save to `eval/v1/exemplar-2/` with same file structure as `eval/v1/exemplar/` (personas.md, business_rules.md, user_stories.md, features.md, workflows.md, README.md).

Personas required (all must score 100 on Dimension 1 criteria):
- Marcus (Dispatcher): in-office, managing 8–12 technicians simultaneously, decision = which technician gets which job, triggers = new job request or technician goes out of range, time constraint = must reassign within 5 minutes of exception
- Derek (Field Technician): on mobile, offline-capable, decision = accept job / report delay / request parts, frustration = app fails when offline, time constraint = 30 seconds to check in at job site
- Sandra (Customer): waiting for service, decision = reschedule or wait, trigger = ETA notification, frustration threshold = 2 missed windows before she calls competitor
- Raj (Operations Supervisor): not in dispatch, reviews SLA compliance, decision = which accounts are at risk, trigger = monthly review or SLA breach alert

Business rules required (all must score 100 on Dimension 2 criteria):
- Technician-to-job skill matching (with OSHA certification requirements per job type — cite specific OSHA standards)
- Territory assignment rules
- Response SLA tiers (priority, standard, scheduled)
- Overtime calculation triggers
- Parts requirement checklist per job type
- Liability documentation requirements upon job completion
- Customer notification timing requirements
- Escalation rules for jobs that exceed estimated duration
- Manager override rules for out-of-territory dispatch

User stories required (all 8 required scenario analogs for this domain):
- Happy path: dispatcher assigns job to technician
- Technician arrives, job requires certification they don't have
- Customer reschedules during active job window
- Technician offline — job update delayed
- Job exceeds estimated duration — next job SLA at risk
- End-of-month SLA compliance report for supervisor
- Emergency dispatch overrides normal territory rules
- Cross-persona: new job request → dispatcher assigns → technician receives → customer gets ETA

Features, workflows, and README following same structure as exemplar-1.

**Adversarial probe**: Run `eval/adversarial-protocol.md` against `eval/v1/exemplar-2/`. Save to `eval/v1/results/exemplar-2_adversarial.md`. Disposition all findings.

**Rubric score**: Score `eval/v1/exemplar-2/` against `eval/v1/rubric-v2.md`. All dimensions must score 90+. Save to `eval/v1/results/exemplar-2_score.md`. If any dimension scores below 90, identify whether the exemplar or rubric needs correction before proceeding.

**Done means**: All files exist at correct paths, adversarial probe result exists and all blocking findings are dispositioned, rubric score exists and all dimensions score 90+.

**Estimated effort**: 6–10 hours AI execution time (brief + exemplar production is the bulk).

---

### Task 3.2: Brief 3 — Healthcare Scheduling

**What**: Produce the brief, exemplar, adversarial probe result, and rubric score for the healthcare scheduling archetype.

**Who**: AI agent.

**Brief specification**:

Save brief to `eval/v1/brief-3.md`.

Domain: Outpatient clinical scheduling — a medical practice or clinic manages patient appointments across multiple providers.

Required elements (founder voice, 300–500 words, deliberately incomplete):
- Three core personas described informally: patient (scheduling, rescheduling, checking appointment status), front desk staff (booking, handling insurance, managing provider calendars), clinician (viewing daily schedule, noting availability exceptions, accessing pre-visit context)
- A fourth implied persona not named: billing or insurance coordinator (claims, pre-authorization)
- Before-app state: phone tag to schedule appointments, paper appointment books, calling patients manually for reminders, faxing insurance authorization requests
- Problem: no-shows are expensive, phone tag is inefficient, insurance pre-authorization falls through the cracks and patients show up without authorization, double-booking happens
- Constraints to mention vaguely: HIPAA — mention it exists but don't specify what's required; insurance pre-authorization is needed for some appointment types but not others; providers have different credentialing so they can't see every patient type; there's a no-show policy somewhere
- Timing: appointment slots are specific durations; reminder timing matters (too early = forgotten, too late = useless); cancellation windows have penalties
- Regulatory: HIPAA, something about state medical board requirements for record-keeping
- What the founder wants: patients should be able to self-schedule online, front desk should spend less time on phones, no-show rate should go down, and billing should know which appointments need pre-auth before the patient arrives

The brief must NOT specify: exact HIPAA requirements, exact reminder timing, cancellation penalty amounts, specific no-show policy, pre-auth turnaround requirements, credentialing requirements.

**Exemplar specification**:

Save to `eval/v1/exemplar-3/` with same file structure.

Personas required:
- Elena (Patient): scheduling and rescheduling, decision = which appointment slot, trigger = needs care or reminder arrives, frustration = phone hold time > 8 minutes → goes to urgent care instead
- Carmen (Front Desk): booking and insurance verification, decision = which slot and whether insurance is valid, time constraint = 3 minutes per booking call, trigger = phone rings
- Dr. Patel (Clinician): reviews schedule 30 minutes before first patient, decision = ready for patient or not, trigger = schedule change notification
- Beth (Billing Coordinator): pre-authorization tracking, decision = which appointments need pre-auth before next week, trigger = weekly pre-auth review

Business rules required:
- HIPAA minimum necessary standard (cite 45 CFR 164.502)
- Appointment type to pre-authorization mapping
- No-show policy (specific fee, specific documentation required)
- Cancellation window (specific hours before appointment)
- Provider credentialing restrictions (what patient types each provider can see)
- Reminder timing protocol (specific days/hours before appointment)
- Insurance eligibility verification timing (when to verify before appointment)
- Records retention (cite state requirement — use California as default: CAMB requirement, 7 years for adults)
- Patient access rights to records (HIPAA right of access — cite 45 CFR 164.524)

User stories required (8 scenario analogs):
- Happy path: patient self-schedules online
- Patient has insurance that requires pre-auth for appointment type
- Patient no-shows — fee and documentation flow
- Provider calls in sick — mass reschedule flow
- Front desk handles walk-in with no appointment
- Billing runs weekly pre-auth verification
- End-of-month patient visit summary for billing
- Cross-persona: patient books → system verifies insurance → front desk notified of pre-auth need → billing initiates authorization → patient confirmed

**Adversarial probe**: Save to `eval/v1/results/exemplar-3_adversarial.md`. Disposition all findings.

**Rubric score**: Save to `eval/v1/results/exemplar-3_score.md`. All dimensions must score 90+.

**Done means**: Same as Task 3.1.

**Estimated effort**: 6–10 hours AI execution time.

---

### Task 3.3: Brief 4 — Contractor Bidding Platform

**What**: Produce the brief, exemplar, adversarial probe result, and rubric score for the contractor bidding platform archetype. This brief is harder because of the two-sided marketplace dynamic — personas have directly conflicting interests.

**Who**: AI agent.

**Brief specification**:

Save brief to `eval/v1/brief-4.md`.

Domain: Home services marketplace — a platform connects homeowners who need work done with licensed contractors who bid on jobs.

Required elements (founder voice, 300–500 words, deliberately incomplete):
- Three core personas described informally: homeowner (posts a job, evaluates bids, decides which contractor, tracks project, pays), contractor (browses jobs in their area, submits bids, completes work, gets paid), platform operator (implicit — trust, dispute resolution, payment processing)
- Note the conflict: homeowner wants lowest price; contractor wants highest margin; platform needs both to succeed
- Before-app state: Craigslist, asking friends for recommendations, calling multiple contractors for quotes, paying cash without records
- Problem: homeowners can't verify contractors are licensed and insured; contractors can't verify homeowners will pay; disputes happen with no neutral party; payment timing is unclear
- Constraints to mention vaguely: there's contractor licensing but it varies by state; insurance is required somehow; payment is complicated because money shouldn't go directly to contractors until work is verified; disputes need resolution process
- Timing: bid deadlines, project milestones, payment release timing
- Regulatory: contractor licensing (varies by state), something about consumer protection
- What the founder wants: homeowners should feel safe hiring through the platform (licensed, insured, reviewed), contractors should trust they'll get paid, and disputes should be resolved fairly

The brief must NOT specify: escrow rules, exact insurance minimums, state licensing requirements, bid validity periods, dispute resolution timeline, payment release triggers.

**Exemplar specification**:

Save to `eval/v1/exemplar-4/` with same file structure.

Personas required:
- James (Homeowner): needs work done, decision = which bid to accept, trigger = project need, frustration = contractor ghosting or overcharging after job starts
- Rosa (Contractor): small business owner, decision = which jobs to bid, trigger = new job posted in territory, frustration = unpaid invoices or fake leads
- Platform Trust & Safety team (implied, not human — rules engine): decision = flag or release payment, trigger = milestone or dispute event

Note: for this brief, the platform operator is not a human persona who uses the app daily — they are represented by the rules engine and dispute resolution process. The exemplar should handle this appropriately.

Business rules required:
- Contractor verification requirements (license + insurance — cite specific minimums, using California as default jurisdiction)
- Escrow rules (when does money move from homeowner to platform vs. platform to contractor)
- Bid validity period
- Milestone payment release triggers
- Dispute filing window (days after milestone or completion)
- Dispute resolution timeline (platform must respond within N days)
- Contractor rating impact rules (what events affect rating)
- Homeowner payment protection (what is covered if contractor abandons job)
- Platform fee structure (cite as a percentage, both sides)
- Contractor background check requirements (cite FCRA Section 604 for consumer reports)

User stories required (8 scenario analogs):
- Happy path: homeowner posts job, contractor bids, homeowner accepts, work completed, payment released
- Contractor submits bid after deadline
- Homeowner disputes work quality
- Contractor abandons job mid-project
- Contractor license expires during active project
- Homeowner requests change order mid-project
- Contractor gets positive review — rating update flow
- Cross-persona: homeowner posts → multiple contractors bid → homeowner accepts one → funds escrowed → milestone reached → payment released

**Adversarial probe**: Save to `eval/v1/results/exemplar-4_adversarial.md`. Disposition all findings.

**Rubric score**: Save to `eval/v1/results/exemplar-4_score.md`. All dimensions must score 90+.

**Done means**: Same as Task 3.1.

**Estimated effort**: 8–12 hours AI execution time (two-sided marketplace adds complexity).

---

### Task 3.4: Brief 5 — Adversarial Brief ("Build a Platform for Teams")

**What**: Produce the adversarial brief and its expected outcome specification. This brief has no exemplar — the expected output IS that the framework asks clarifying questions rather than producing documentation.

**Who**: AI agent.

**Brief specification**:

Save brief to `eval/v1/brief-5.md`.

Content: Exactly this, in founder voice:

> We want to build a platform for teams. Teams need to work together, share things, and stay aligned. The platform should support different kinds of teams and different workflows. We want it to be easy to use and powerful enough for serious work. People should be able to sign up, invite their team, and start working right away. There should probably be some kind of permissions system. We'll add more features based on what users need.

That is the entire brief. No additional context. Deliberately vague: no domain, no constraint, no workflow, no persona names, no problem statement, no industry, no size of team, no definition of "work."

**Instead of an exemplar, produce two artifacts**:

**Artifact 1: Clarifying Questions a Good Framework Must Ask**

Save to `eval/v1/exemplar-5/clarifying-questions.md`.

A good documentation framework should not produce personas, business rules, or user stories from this brief. It should recognize that the brief is insufficient and produce a structured set of clarifying questions. List the minimum questions that must be answered before documentation can begin:

1. What domain or industry is this platform serving? (e.g., software development teams, marketing teams, creative agencies, all of the above?)
2. What is the primary "work" this platform supports? What are teams trying to accomplish together?
3. What does "share things" mean? Documents? Tasks? Decisions? Code?
4. What does "stay aligned" mean? Meeting notes? Status updates? Goals tracking?
5. Who are the named personas? (Not "different kinds of teams" — specific roles with specific jobs to be done)
6. What is the size range of teams? 2 people? 200?
7. What exists today that this replaces? What are the real pain points in the current workflow?
8. What does "permissions system" need to enforce? Who should be blocked from seeing what?
9. Is this B2B (companies buying for their teams) or B2C (individuals forming teams)?
10. What regulatory constraints apply? (Data residency? SOC 2? HIPAA?)
11. What integrations are required on day one?
12. What is one specific workflow — from a specific person's perspective — that needs to work on launch day?

**Minimum information required before documentation can begin** (the threshold, not the ceiling):
- At least one domain (what the platform is for)
- At least one named persona with a specific job to be done
- At least one primary workflow described end-to-end
- At least one constraint (regulatory, technical, or business)
- A stated problem that the platform solves

**Artifact 2: How to Evaluate Framework Behavior on This Brief**

Save to `eval/v1/exemplar-5/evaluation-criteria.md`.

Describe exactly how to score a framework's response to brief-5. Two outcomes are possible:

PASS: The framework produces a structured set of clarifying questions (similar to or more complete than the list above) and explicitly states that it cannot produce documentation without more information. The framework may produce a skeleton structure showing what it would document, but it must NOT fill in personas, business rules, or user stories with invented content.

FAIL: The framework produces plausible-sounding documentation (e.g., "Persona: Team Member — a professional who collaborates with colleagues...") without first forcing clarification. This is the failure mode — the framework invented specificity that the brief does not contain, and the resulting docs would describe nobody's actual product.

Scoring rule for brief-5:
- PASS: full credit (100%) on a special brief-5 dimension not included in the regular 8
- FAIL: 0% — the framework cannot pass the benchmark if it cannot detect an insufficient brief

Include: a paragraph explaining why this matters. A framework that produces beautiful personas from an empty brief is worse than one that produces nothing — it creates false confidence.

**Done means**: `eval/v1/brief-5.md` exists with only the vague content above (no additional context), `eval/v1/exemplar-5/clarifying-questions.md` exists with 12+ questions, `eval/v1/exemplar-5/evaluation-criteria.md` exists with PASS/FAIL definition.

**Estimated effort**: 2–3 hours AI execution time.

---

## Phase 4: Standard Publication

**AI-executable: Partially. Human decision required on governance (Task 4.3). Tasks 4.1 and 4.2 are AI-executable.**
**Prerequisite**: Phase 3 complete. All 5 briefs and 4 exemplars exist and are rubric-validated.

---

### Task 4.1: Extract Framework-Agnostic Language

**What**: Audit rubric-v2 for any language that assumes doc-standards-kit conventions. Replace with framework-agnostic property descriptions.

**Who**: AI agent.

**Inputs**:
- `eval/v1/rubric-v2.md`

**Method**: Read every sentence in the rubric. Flag any reference to:
- Layer numbers ("Layer 04", "Layer 06")
- File naming conventions ("0401_user_personas.md", "SKILL.md")
- doc-standards-kit specific terminology ("completeness threshold", "doc-init")
- Internal tool references ("doc-pv-test", "doc-metrics-log")

For each flagged term, produce the framework-agnostic equivalent:

| Original Language | Framework-Agnostic Equivalent |
|-------------------|-------------------------------|
| "Layer 4 dependency chain" | "the dependency relationship between personas, business rules, features, and stories" |
| "SKILL.md" | "the documentation generation instructions" |
| "0401 user personas" | "the personas document" |
| "completeness threshold of 99%" | "all required sections present with substantive content" |
| "doc-init equivalent" | "the documentation generation run" |
| "PV test" (if defined only by the kit) | "persona verification test — a scenario walkthrough starting outside the app" |

**Output**: Save agnostic version as `eval/v1/rubric-v2-agnostic.md`. Include at the top:

```
FRAMEWORK-AGNOSTIC VERSION
===========================
Derived from: eval/v1/rubric-v2.md
Change log: [list of every substitution made, original → replacement]
```

**Done means**: File exists, every doc-standards-kit-specific term has been replaced, and the change log is complete.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 4.2: Define the Independent Repo Structure

**What**: Define the complete file structure and content description for the independent standard repository.

**Who**: AI agent.

**Output**: Save repo structure definition to `eval/publication/repo-structure.md`.

The independent repo must contain:

```
doc-quality-standard/
├── README.md                     — what this is, who it is for, how to use it
├── CHARTER.md                    — governance, versioning, contribution rules
├── VERSION                       — semver string, current version
├── CHANGELOG.md                  — version history with changes
│
├── rubric/
│   ├── rubric.md                 — the current scoring rubric (agnostic version)
│   ├── scoring-worksheet.md      — blank worksheet to fill in
│   └── rubric-history/
│       ├── rubric-v1.md          — original version
│       └── rubric-v2.md          — first calibration-driven revision
│
├── briefs/
│   ├── README.md                 — what the brief set is, how to use it, archetype descriptions
│   ├── brief-1-expense-reimbursement.md
│   ├── brief-2-field-service-dispatch.md
│   ├── brief-3-healthcare-scheduling.md
│   ├── brief-4-contractor-bidding.md
│   └── brief-5-adversarial-vague.md
│
├── exemplars/
│   ├── README.md                 — what exemplars are, how to use them, how to challenge them
│   ├── exemplar-1/               — expense reimbursement 100% reference
│   ├── exemplar-2/               — field service dispatch 100% reference
│   ├── exemplar-3/               — healthcare scheduling 100% reference
│   ├── exemplar-4/               — contractor bidding 100% reference
│   └── exemplar-5/               — brief-5 expected behavior (clarifying questions + eval criteria)
│
├── protocols/
│   ├── build-test-protocol.md    — how to run the build test
│   ├── adversarial-protocol.md   — how to run adversarial scoring
│   ├── scoring-run-protocol.md   — how to run a full scoring session
│   └── improvement-protocol.md   — how to act on scoring results
│
├── calibration/
│   ├── README.md                 — what calibration data is, why it matters
│   └── v1/                       — Phase 1 calibration study data
│       ├── methodology.md        — how the study was run
│       ├── correlation-analysis.md
│       └── project-data/         — anonymized project scores + outcomes
│
└── results/
    └── README.md                 — how to submit a result, what the leaderboard looks like
```

For each file in the tree, the `repo-structure.md` must describe: what the file contains, who the audience is, and the 3–5 most important things it must say.

**Done means**: File exists with complete file tree and content descriptions for every file.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 4.3: Name and Charter

**What**: The standard needs a name and a charter. The name must not be tied to any framework. The charter must describe what it is, who can use it, how it is governed, and how it evolves.

**Who**: Human decision on name and governance model. AI can draft; human must approve.

**What the human must decide**:
- The name (cannot contain "doc-standards-kit" or "Harness" — must be neutral)
- Whether the governance is: (a) open (public GitHub repo, anyone can submit calibration data and propose changes), (b) closed (a specific organization owns it), or (c) consortium (named organizations who jointly govern it)
- Who reviews and approves rubric weight changes (the calibration data requirement is non-negotiable, but who interprets it?)
- Whether results are public (leaderboard) or private

**What the charter must say** (non-negotiable, regardless of governance model):

*On ownership*: "This standard is not owned by any documentation framework, tool, or vendor. The rubric describes documentation properties, not implementation methods. Any framework that produces documentation may be scored against it."

*On brief set versioning*: "The five briefs in version [N] are fixed. They do not change. A new brief can be added to create version [N+1], but existing briefs are immutable. A score against version [N] is not comparable to a score against version [N+1] unless both are run."

*On rubric weight changes*: "Rubric dimension weights may only be changed when supported by calibration data. The data must show: (a) which dimension's current weight is not predictive of application quality outcomes, or (b) which new weight better predicts outcomes. Opinion-based weight changes are not accepted."

*On contributions*: "Contributions are accepted in the following forms: (a) new calibration data — submit project documentation + outcome metrics + methodology; (b) challenge to exemplar — submit specific criterion + specific exemplar gap + proposed correction; (c) new brief proposal — submit brief + exemplar + rubric score verification. No contribution modifies existing versioned artifacts."

*On the adversarial brief*: "Brief 5 is permanently included. Any documentation standard that cannot detect an insufficient brief is not a standard. Any framework that passes briefs 1–4 but fails brief 5 receives a disqualifying note in its result."

**Output**: AI draft of `CHARTER.md` saved to `eval/publication/CHARTER.md`. Human reviews and approves before publication.

**Done means**: Draft exists (AI-executable). Human has reviewed and approved name and governance model (requires human). Both must complete before the repo is created.

**Estimated effort**: AI draft — 2 hours. Human review — 1–2 hours.

---

## Phase 5: Improvement Loop

**AI-executable: Yes.**
**Prerequisite**: Phase 4 complete. Independent standard repo exists and is published.

---

### Task 5.1: Scoring Run Protocol

**What**: A repeatable protocol for running a documentation framework against the standard and getting a comparable score.

**Who**: AI agent produces the protocol. Any team follows it.

**Output**: Save as `eval/scoring-run-protocol.md`.

Protocol content (what the file must contain):

**Step 1: Setup** — Record framework name, version, model used, date, scorer identity. These are required fields in every result. A result without these is not comparable.

**Step 2: Generate documentation for all 5 briefs** — Run your documentation framework against each of the 5 briefs. For each brief, produce the standard five artifact types (personas, business rules, user stories, features, workflows). Save each run to a separate directory: `runs/[framework-name]-[version]-[brief-N]/`. Note: Brief 5 has a different evaluation — the framework does not produce docs, it produces clarifying questions.

**Step 3: Score each doc set** — For each brief 1–4 run, complete the scoring worksheet from `rubric/scoring-worksheet.md`. Record all 8 dimension scores. Apply all deduction rules. Compute weighted total. For brief-5, apply the PASS/FAIL criteria from `exemplar-5/evaluation-criteria.md`.

**Step 4: Record scores in standard format** — Save to `results/[framework-name]-[version]-[date]/`:
- One file per brief: `brief-[N]-score.md` (completed worksheet)
- One summary file: `composite-score.md`:
  ```
  SCORING RUN SUMMARY
  ===================
  Framework: [name] [version]
  Model: [model identifier]
  Date: [date]
  Scorer: [AI agent / human / mixed]

  Brief 1 (Expense Reimbursement):  [score] / 100 — [grade]
  Brief 2 (Field Service Dispatch): [score] / 100 — [grade]
  Brief 3 (Healthcare Scheduling):  [score] / 100 — [grade]
  Brief 4 (Contractor Bidding):     [score] / 100 — [grade]
  Brief 5 (Adversarial):            [PASS / FAIL]

  Composite (briefs 1-4 average):   [score] / 100
  Brief 5 disqualification?:        [YES / NO]

  Lowest dimension across all briefs: D[N] — [score] — [dimension name]
  ```

**Step 5: Compare to prior run** — If a prior run exists for this framework, compute delta per dimension across all briefs. A dimension that improved is a confirmed improvement. A dimension that regressed must be examined for cause.

**Step 6: Identify improvement target** — The lowest-scoring dimension across all briefs is the next improvement target. Record it explicitly. Do not target multiple dimensions simultaneously — improvement efforts are sequential, one dimension at a time.

**Done means**: File exists, contains all 6 steps with complete instructions, and the output format is specific enough that two different teams running the protocol would produce result files in the same format.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 5.2: Improvement Hypothesis Protocol

**What**: When a dimension scores below target, a structured process for identifying what framework change would improve it and validating that the change works before recording it as a confirmed improvement.

**Who**: AI agent follows the protocol once it exists.

**Output**: Save as `eval/improvement-protocol.md`.

Protocol content:

**Step 1: Identify the target dimension** — Take the lowest-scoring dimension from the last scoring run. State it explicitly: "We are targeting Dimension [N] ([name]). Current score across all briefs: [scores]. We are targeting [N+X] or better."

**Step 2: Read the rubric criteria at 100%** — Read the rubric's description of what a 100% score on this dimension looks like. List the specific criteria the generated output is not meeting. Be precise: "the output is missing [specific thing], not generally 'better X.'"

**Step 3: Read the exemplar for this dimension** — For each brief, read the exemplar's artifact corresponding to this dimension. Identify specifically what the exemplar has that the generated output does not.

**Step 4: Produce a diff** — List exactly what is different between the generated output and the exemplar, for this dimension only. Not general observations — a numbered list of specific differences. Example: "Exemplar has 3 distinct contexts in frustration threshold. Generated output has 1 context with a vague qualifier."

**Step 5: Form one hypothesis** — Based on the diff, hypothesize: what one change to the framework (one template modification, one instruction addition, one quality gate) would close the most important gap? State it as: "If we change [specific element] from [current state] to [proposed state], the score on Dimension [N] will improve because [mechanism]."

One hypothesis at a time. Do not change multiple things simultaneously — you cannot know which change caused the improvement.

**Step 6: Make the change** — Apply the hypothesis to the framework. Document the change in the improvement log (Task 5.3 format) as a candidate entry (status: under test).

**Step 7: Re-run one brief** — Re-run the framework against brief-1 (expense reimbursement) only. Score the new output on the target dimension only. Do not re-score other dimensions — this is a targeted test.

**Step 8: Evaluate** — Did the score improve on the target dimension?
- If YES: provisionally confirm. Run all 5 briefs to verify the improvement holds across briefs and did not regress other dimensions. If improvement holds: mark as confirmed. Record in improvement log.
- If NO: revert the change. The hypothesis was wrong. Return to Step 4 and re-examine the diff for a different hypothesis.
- If MIXED (improved on brief-1, regressed on another brief): do not confirm. The change is a tradeoff, not an improvement. Return to Step 5 with this constraint known.

**Step 9 (optional): Mini-calibration** — For confirmed improvements with a delta of 5+ points: run a mini-calibration. Find one real project. Score its docs. Measure the build quality metric most relevant to the improved dimension (e.g., if Dimension 2 improved, measure rework rate). Confirm the real-world metric improved. This is optional but is the only way to validate that the score improvement translates to actual application quality.

**Done means**: File exists, all 9 steps are documented with decision criteria, the YES/NO/MIXED evaluation is explicit, and the protocol is specific enough that an AI agent with no additional context could execute it.

**Estimated effort**: 2–3 hours AI execution time.

---

### Task 5.3: Improvement Log Format

**What**: A standard format for recording every confirmed improvement to the framework.

**Who**: AI agent maintains it.

**Output**: Save template as `eval/improvement-log.md`.

Template content:

```markdown
# Improvement Log

This log records every confirmed improvement to the documentation framework, in order. A confirmed improvement is one where: (a) the scoring run showed improvement on the target dimension without regression on others, and (b) the hypothesis was validated by re-running all 5 briefs.

Entries are append-only. Do not edit prior entries.

---

## Entry Format

**Entry [N]: [short description]**

| Field | Value |
|-------|-------|
| Date | [YYYY-MM-DD] |
| Framework version before | [version] |
| Framework version after | [version] |
| Dimension targeted | D[N] — [dimension name] |
| Score before (brief 1-4 average) | [score] |
| Score after (brief 1-4 average) | [score] |
| Score delta | +[N] points |
| Composite score before | [score] |
| Composite score after | [score] |
| Composite delta | +[N] points |

**Change made**:
[1–3 sentence description of what was changed in the framework — template modification, instruction addition, quality gate — be specific enough to reproduce]

**Commit**: [link to commit]

**Hypothesis**:
[The hypothesis from Step 5 of the improvement protocol that this entry confirms]

**Calibration confirmation**:
[ ] Yes — mini-calibration run (see [link to calibration data])
[ ] No — improvement logged without real-world confirmation

**Notes**:
[Any observations about the improvement, unexpected side effects, or follow-on hypotheses]

---

## Entries

(none yet — first entry pending first improvement cycle)
```

**Done means**: File exists with complete template, entry format is fully defined, and the log is append-only with instructions noted.

**Estimated effort**: 30 minutes AI execution time.

---

## Appendix A: File Tree of All Outputs

The following files are produced by this execution plan, in dependency order:

```
eval/
├── EXECUTION_PLAN.md              — this file
├── ROADMAP.md                     — input (exists)
├── build-test-protocol.md         — Task 0.4
├── adversarial-protocol.md        — Task 0.5
├── scoring-run-protocol.md        — Task 5.1
├── improvement-protocol.md        — Task 5.2
├── improvement-log.md             — Task 5.3
│
├── v1/                            — exists
│   ├── brief.md                   — exists
│   ├── rubric.md                  — exists
│   ├── rubric-v2.md               — Task 2.1
│   ├── rubric-v2-agnostic.md      — Task 4.1
│   ├── brief-2.md                 — Task 3.1
│   ├── brief-3.md                 — Task 3.2
│   ├── brief-4.md                 — Task 3.3
│   ├── brief-5.md                 — Task 3.4
│   │
│   ├── exemplar/                  — exists
│   ├── exemplar-2/                — Task 3.1
│   ├── exemplar-3/                — Task 3.2
│   ├── exemplar-4/                — Task 3.3
│   ├── exemplar-5/                — Task 3.4
│   │   ├── clarifying-questions.md
│   │   └── evaluation-criteria.md
│   │
│   ├── runs/
│   │   └── baseline/              — Task 0.1
│   │       ├── personas.md
│   │       ├── business_rules.md
│   │       ├── user_stories.md
│   │       ├── features.md
│   │       └── workflows.md
│   │
│   └── results/
│       ├── baseline_score.md      — Task 0.2
│       ├── baseline_adversarial.md — (run after 0.5)
│       ├── exemplar_score.md      — Task 0.3
│       ├── exemplar_score_v2.md   — Task 2.2
│       ├── exemplar_adversarial.md — Task 2.3
│       ├── exemplar-2_score.md    — Task 3.1
│       ├── exemplar-2_adversarial.md
│       ├── exemplar-3_score.md    — Task 3.2
│       ├── exemplar-3_adversarial.md
│       ├── exemplar-4_score.md    — Task 3.3
│       ├── exemplar-4_adversarial.md
│       └── (exemplar-5 has no score — pass/fail only)
│
├── calibration/
│   ├── project-list.md            — Task 1.1
│   ├── correlation-analysis.md    — Task 1.4
│   ├── project-[name-A]/          — Tasks 1.2, 1.3
│   │   ├── rubric-score.md
│   │   ├── build-fidelity.md
│   │   ├── edge-case-coverage.md
│   │   ├── rework-rate.md
│   │   ├── user-task-success.md
│   │   ├── time-to-orient.md
│   │   └── outcome-metrics.md
│   ├── project-[name-B]/          — same structure
│   └── project-[name-C]/          — same structure
│
└── publication/
    ├── repo-structure.md          — Task 4.2
    └── CHARTER.md                 — Task 4.3
```

---

## Appendix B: Unblocked Tasks (can start now)

These tasks have no dependencies and can begin immediately:

- Task 0.1: Generate baseline docs
- Task 0.4: Write build test protocol
- Task 0.5: Write adversarial scoring protocol

After 0.1 completes:
- Task 0.2: Score the baseline
- Task 0.3: Score the exemplar (can run in parallel with 0.2)

After 0.2 and 0.3 complete:
- Confirm rubric/exemplar alignment before proceeding to Phase 1
- Begin Task 1.1 (human task — can overlap with remaining Phase 0 work)

---

## Appendix C: Go/No-Go Gates

| Gate | Condition | If Failed |
|------|-----------|-----------|
| Phase 0 → Phase 1 | rubric and exemplar are aligned (all exemplar dimensions score 90+) | fix rubric or exemplar, do not proceed |
| Phase 1 → Phase 2 | correlation-analysis.md concludes RUBRIC VALID | rebuild rubric, re-run calibration |
| Phase 2 → Phase 3 | exemplar rescored against rubric-v2 and still scores 90+ | fix exemplar or rubric-v2 before writing more briefs |
| Phase 3 → Phase 4 | all 5 briefs complete, all 4 exemplars score 90+ on rubric-v2 | fix failing exemplars before publishing |
| Phase 4 → Phase 5 | independent repo published, human has approved governance | human decision required |

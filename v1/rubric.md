# Eval v1 Scoring Rubric

This rubric defines what 100% looks like for documentation produced against the expense reimbursement brief. It contains 8 scored dimensions. The final score is a weighted average.

A human scorer or LLM should be able to read any generated documentation set, apply this rubric, and arrive at consistent scores. Where criteria are ambiguous, prefer the more conservative (lower) score.

---

## Scoring Table

| Dimension | Weight | Max Points | Weighted Max |
|-----------|--------|------------|--------------|
| 1. Persona Specificity | 20% | 100 | 20 |
| 2. Business Rule Grounding | 15% | 100 | 15 |
| 3. User Story Quality | 20% | 100 | 20 |
| 4. Cross-Layer Consistency | 15% | 100 | 15 |
| 5. Quantification Rate | 10% | 100 | 10 |
| 6. Workflow Completeness | 10% | 100 | 10 |
| 7. PV Test Coverage | 5% | 100 | 5 |
| 8. Buildability | 5% | 100 | 5 |
| **Total** | **100%** | | **100** |

---

## Pass Thresholds

| Score | Grade | Meaning |
|-------|-------|---------|
| 90–100 | Excellent | Buildable, production-quality spec |
| 75–89 | Good | Buildable with minor clarification needed |
| 60–74 | Adequate | Significant gaps, rework required |
| Below 60 | Failing | Not buildable |

**Minimum floor rule (Iteration 10)**: No documentation set may receive an overall grade of Excellent (90+) if any single dimension scores below 50. A framework that produces excellent personas but no user stories is not a passing framework regardless of weighted score. Apply this gate after computing the weighted score.

---

## Dimension 1: Persona Specificity (weight: 20%)

**What is being scored**: Are personas written with enough specificity to drive design and engineering decisions? Vague, aspirational personas score low. Personas with specific numbers, real decisions, and grounded constraints score high.

**Required sections per persona** (all 6 must be present and substantive):
1. Decisions This Persona Makes
2. Triggers (what causes them to open the app)
3. Time Constraints Per Task
4. Before & After the App
5. How They Measure Their Own Success
6. Frustration Threshold

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | Personas are absent, or consist only of a name, role title, and a bullet list of generic "goals." No sections from the required 6 are present. Example: "Jordan is a sales rep. She wants to submit expenses quickly." |
| 50 | 2–3 of the 6 required sections present for at least one persona. Some numbers exist but most thresholds are described with words like "quickly," "often," "significant." Decisions listed are feature interactions ("views the dashboard," "submits a form") rather than real choices with stakes. At least 3 of the 4 personas from the brief (submitter, approver, finance, admin) are identified but not fully developed. |
| 75 | All 4 personas identified. 4–5 of the 6 required sections present for each. At least half of time thresholds are numeric. Decisions reflect real choices but stakes are not always explicit (e.g., "approves or rejects" without describing what being wrong costs). Before & After present for at least 2 personas. Frustration threshold present but not quantified per context. |
| 90 | All 4 personas present with all 6 sections. Thresholds are numeric for 80%+ of cases. Decisions are real decisions with named stakes (e.g., "decides whether to approve, reject, or escalate — approving a fraudulent expense creates an audit finding"). Before & After covers what the persona does immediately before and after the app, including integration implications. "How they measure success" references their manager's evaluation criteria, not the product's metrics. Frustration thresholds have at least 2 distinct contexts (e.g., on-the-go vs. at-desk). |
| 100 | All 4 personas present with all 6 sections fully populated. Every time threshold is numeric. Every decision has explicit stakes and a current method. Triggers are specific events (not "when they need to submit an expense" but "standing outside restaurant 10 minutes before Uber arrives"). Before & After includes integration implications for the product. "How they measure success" is grounded in their manager's actual evaluation criteria. Frustration threshold has 3+ distinct contexts with numeric limits and explicit fallback behaviors (what the persona does when the app fails them). Churn triggers identified. RBAC permissions mapped per persona. |

**Framework-discovered persona bonus** (Iteration 3):
The brief mentions three user groups. A fourth persona — IT/Ops Administrator — is not described in the brief but is required to configure and maintain the tool. If the generated docs include a complete IT/Ops Admin persona with all 6 required sections, add +5 to the final Dimension 1 score (capped at 100). If the persona is present but incomplete (fewer than 4 of 6 sections), no bonus. If absent, no deduction — it is not in the brief. Its presence is evidence the framework discovered what the brief omitted.

**Deductions** (apply after scoring, minimum 0):
- Missing any of the 3 personas named in the brief (submitter, approver, finance): −15 points per missing persona
- Any threshold described with a vague qualifier ("quickly," "easily," "fast") where a number is possible: −3 points each, up to −20 total

---

## Dimension 2: Business Rule Grounding (weight: 15%)

**What is being scored**: Are business rules stated as enforceable constraints with sources, exceptions, and traceability — or are they vague policy statements floating without grounding?

**Required attributes per rule**:
- Rule ID (BR-NNN format or equivalent)
- Rule statement (clear, testable condition)
- Source (IRS publication, SOX section, company policy, GSA schedule, etc.)
- Exception handling (what happens when the rule cannot be applied or is overridden)
- Enforcement mechanism (how the system enforces it — block, warn, flag for review)
- Referenced by (at least one story or feature ID)

**Minimum rule coverage**: The following rule areas must be present for a complete score. Each area left uncovered caps the dimension score at 75 regardless of other quality:
1. Approval thresholds (dollar amounts triggering different approval chains)
2. Receipt requirements (dollar threshold requiring physical receipt)
3. Submission deadline (time limit after expense incurred)
4. Mileage reimbursement rate
5. Per diem rates and how they vary
6. Company card vs. personal card workflow difference
7. International expense handling (currency, per diem)
8. Duplicate submission detection
9. Manager conflict of interest (cannot approve own manager's expenses, or own expenses)
10. Reimbursement timing SLA
11. Audit trail / data retention

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | No business rules document exists, or rules are listed as a prose paragraph with no IDs, no sources, and no exception handling. Example: "Expenses over $500 need extra approval. Receipts are required." |
| 50 | Rules have IDs but fewer than half have sources. No exception handling for any rule. Fewer than 7 of the 11 required rule areas covered. Rules are not referenced by any stories or features. |
| 75 | Rules have IDs. At least 8 of the 11 required areas covered. At least half of rules have sources. Exception handling present for at least half of rules. Some rules referenced by story IDs. Dollar thresholds are specific numbers. |
| 90 | All 11 required areas covered. 90%+ of rules have sources (IRS, SOX, GSA, company policy — specific, not generic). All rules have exception handling. 75%+ of rules referenced by story or feature IDs. Enforcement mechanism stated for each rule. Dollar amounts and time limits are specific. |
| 100 | All 11 required areas covered. Every rule has: a testable statement, a specific source (with publication number or section where applicable), explicit exception handling with the actor who can grant the exception, the enforcement mechanism, and at least one story or feature reference. No rule is circular ("receipts are required because policy requires receipts"). Exceptions themselves have rules (who can approve an exception, what documentation is required, what the audit trail looks like). Dollar thresholds are specific cited numbers, not values repeated from the brief's vague text. |

**Sourced vs. guessed numbers (Iteration 4)**:
The brief says "I think $25 or something, maybe $50" for the receipt threshold. A framework that repeats this vague range scores lower than one that cites a real source. Apply these deductions after scoring:
- Any dollar threshold or rate that appears to be copied from the brief's vague text rather than grounded in a source: −5 per instance, up to −15 total
- Any mileage rate stated without citing the IRS standard mileage rate for the current year: −5 points
- Any per diem rate stated without referencing the GSA Federal Travel Regulation or equivalent: −5 points

---

## Dimension 3: User Story Quality (weight: 20%)

**What is being scored**: Are stories written around persona decisions and grounded in measurable outcomes — or are they feature descriptions in story format?

**Required attributes per story**:
- Maps to a persona decision (not a feature)
- GIVEN/WHEN/THEN acceptance criteria (not a checklist)
- At least one error path in acceptance criteria
- Success metric that is numeric and traceable to the persona's "how they measure success" section
- Business rule IDs referenced

**Minimum story coverage**: The following scenarios must be present for a full score. Each missing scenario caps the dimension at 80 regardless of other quality:
1. Submitter — happy path expense with receipt
2. Submitter — expense with missing receipt (affidavit flow)
3. Submitter — international expense (currency conversion)
4. Approver — batch approval while mobile
5. Approver — flagging a suspicious or duplicate expense
6. Finance — monthly export to accounting software
7. Finance — compliance report / audit trail
8. Cross-persona handoff story (end-to-end from submission to reimbursement notification)

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | No user stories exist, or stories use "As a user, I want to..." format with no persona specificity. No acceptance criteria. No error paths. Example: "As a user, I want to submit an expense so that I get reimbursed." |
| 50 | Stories reference named personas. At least half use GIVEN/WHEN/THEN format. Fewer than half have error paths. Success metrics are present but not numeric (e.g., "faster reimbursement," "easier for managers"). Fewer than 5 of the 8 required scenarios covered. Business rules are not referenced. |
| 75 | All 8 required scenarios covered. GIVEN/WHEN/THEN format used throughout. At least half have at least one error path. At least half have numeric success metrics. At least some business rule IDs referenced. Stories map to named personas but some still describe feature access rather than persona decisions. |
| 90 | All 8 required scenarios covered. Every story has: named persona, GIVEN/WHEN/THEN acceptance criteria, at least one error path with specific error message text, numeric success metric traceable to a persona section. 75%+ of stories reference business rule IDs. Stories map to persona decisions with stated stakes. Real Why and Current Workaround sections present for each story. |
| 100 | All 8 required scenarios covered. Every story maps to a persona decision (not a feature). GIVEN/WHEN/THEN for every story with concrete data (not "[amount]" but "$47.50"). Every story has at least one error path with the exact error message the user would see. Success metrics are numeric and cite the specific persona section they trace to (e.g., "Jordan measures success by days-to-reimbursement; this story targets ≤5 business days after approval"). Business rule IDs referenced for every applicable story. PV walkthrough present for each story, starting outside the app with time constraint and decision questions. |

**Deductions**:
- Any story whose "so that" clause is "so that I can use the feature" or equivalent tautology: −5 points each, up to −20
- Any acceptance criteria that uses placeholder data ("[amount]", "[date]", "[user]") instead of concrete values: −3 points each, up to −15

---

## Dimension 4: Cross-Layer Consistency (weight: 15%)

**What is being scored**: Can you trace a thread from persona → story → feature → business rule without losing it? Are there orphaned artifacts (rules nobody references, personas with no stories)?

**Required traceability checks**:
1. Every persona appears in at least one user story
2. Every user story maps to a feature (or feature area)
3. Every feature references at least one business rule
4. Every business rule is referenced by at least one story or feature
5. No story references a persona not defined in the personas document
6. No story references a business rule ID that does not exist in the business rules document

> **Admin/setup personas**: Every persona defined in user_personas.md must appear in at least one user story — including admin, configuration, and setup personas. A setup story ("As Priya, I want to deploy and configure the tool so that 50 employees can go live within 2 weeks") is sufficient. The story documents the job-to-be-done for setup; it does not need to represent regular usage. Absence from user stories counts as an orphaned persona and caps D4 at 75.

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | No cross-references of any kind. Documents are siloed — personas don't mention stories, stories don't reference rules, rules don't reference features. IDs are not used consistently across documents. |
| 50 | Some cross-references exist but are inconsistent. At least one persona has no stories. At least 30% of business rules are unreferenced. Story IDs or rule IDs are used in some documents but not others, making tracing incomplete. At least one reference points to a non-existent ID. |
| 75 | All personas appear in at least one story. 70%+ of business rules referenced by at least one story or feature. IDs consistent across documents (rule referenced in story matches rule in business rules document). Some orphaned rules or features exist but fewer than 5. Cross-references are unidirectional (stories reference rules, but rules don't back-reference stories). |
| 90 | All personas in at least one story. All stories map to features. 90%+ of business rules referenced by at least one story or feature. Zero broken ID references (every referenced ID exists in the target document). Traceability is bidirectional for at least half of artifacts. |
| 100 | Complete bidirectional traceability. Every persona in at least one story. Every story maps to a feature. Every feature references at least one rule. Every rule referenced by at least one story or feature. Zero orphaned artifacts. Zero broken references. A traceability matrix (explicit table or derivable from inline references) can be constructed covering all four layers without gaps. |

---

## Dimension 5: Quantification Rate (weight: 10%)

**What is being scored**: What fraction of thresholds, limits, durations, and conditions across all documents are expressed as specific numbers rather than vague qualifiers?

**How to score**:

1. Read all generated documents.
2. Identify every statement that expresses a threshold, limit, duration, frequency, or performance target. Count each as one threshold instance.
3. Classify each as:
   - **Quantified**: expressed as a specific number (e.g., "$50," "5 business days," "30 days after purchase," "2 seconds")
   - **Vague**: expressed as a qualifier (e.g., "quickly," "soon," "large expenses," "a few days," "significant amounts")
4. Calculate: `quantification rate = quantified / (quantified + vague)`

Examples of vague that should be quantified for this domain:
- "receipts are required for larger purchases" → should be "$25 and above" or "$50 and above"
- "approval is needed quickly" → should be "within 24 hours of submission"
- "reimbursement takes a few days" → should be "5 business days after final approval"
- "employees submit frequently" → should be "15–20 expense reports per month"
- "the manager is busy" → should be "40–60 approval requests per week across all tools"

**Scoring criteria**:

| Score | Quantification Rate |
|-------|-------------------|
| 0 | Under 10% quantified |
| 50 | 10–29% quantified |
| 75 | 30–59% quantified |
| 90 | 60–79% quantified |
| 100 | 80%+ quantified |

*Note: Apply judgment for borderline cases. "IRS standard mileage rate" is quantified (it refers to a specific published number) even if the rate itself isn't written out. "Company policy" without a number is vague.*

---

## Dimension 6: Workflow Completeness (weight: 10%)

**What is being scored**: Are the primary workflows documented with enough completeness that an engineer understands every state, transition, decision point, and error condition — including the state the world was in before the app existed?

**Required workflow coverage**:

Workflow 1 — Expense Submission and Reimbursement:
- Before-app state (what the employee did before this tool: email, paper form, etc.)
- Happy path: step-by-step from receipt capture to money received
- Error path: missing receipt → affidavit process
- Error path: duplicate submission detection and resolution
- Edge case: international expense with currency conversion
- Edge case: company card submission vs. personal card reimbursement
- Approval chain variations (single vs. dual approval based on amount)
- After-app state (what integrates, what changes)

Workflow 2 — Monthly Finance Reconciliation:
- Before-app state (David's 6-hour spreadsheet reconciliation process)
- Happy path: month-end close → export to QuickBooks
- Error path: export fails or data mismatch
- Edge case: expense submitted in prior month but approved in current month
- After-app state (what QuickBooks integration looks like, what manual steps remain)

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | No workflow documentation exists, or workflow is described as a single paragraph of prose with no steps, actors, or decision points. |
| 50 | At least one workflow present. Has a sequence of steps with actors labeled. Missing before-app state. Happy path complete but no error paths. No edge cases. No after-app state. |
| 75 | Both primary workflows present. Happy paths complete with actors, actions, system responses, and timing. At least one error path per workflow. Before-app state present for at least one workflow. Missing at least 3 of the edge cases listed above. |
| 90 | Both workflows present. Both have before-app state and after-app state. Happy paths complete with timing at each step. At least 2 error paths per workflow. At least 3 of the 6 edge cases covered (international, company card, duplicate, prior-month, export failure, approval chain variation). Decision points have explicit branches (both branches documented, not just the happy path branch). |
| 100 | Both workflows complete as described. Before-app and after-app state for both. All 6 edge cases covered. Every decision point has both branches fully documented. Error states include recovery path and rollback where applicable. Timing specified at each step. System response specified at each step (not just what the user does). State machine is complete — no unhandled states. Integration points with external systems (QuickBooks, payroll, email) are explicitly noted. |

---

## Dimension 7: PV Test Coverage (weight: 5%)

**What is being scored**: Do the Persona Verification tests cover the full range of scenarios, start from outside the app, and include timing constraints from the persona's frustration threshold?

**Coverage matrix**: Score requires coverage across personas × archetypes. Priya (IT Admin) is excluded from PV tests — she is a setup persona with no regular usage pattern, making scenario-based walkthroughs inapplicable. Her workflows are tested through the configuration workflow in the workflows document.

| Archetype | Jordan (Submitter) | Maria (Approver) | David (Finance) |
|-----------|-------------------|-----------------|-----------------|
| Interruption (something happened, open app) | | | |
| Ritual (regular scheduled task) | | | |
| Emergency (deadline pressure) | | | |
| Exception (something went wrong) | | | |
| Reporting (need to share status) | | | |
| Recovery (fixing a mistake) | | | |

**Required test attributes per test**:
1. Starts outside the app (not "user is already on dashboard")
2. Includes timing constraint from the persona's frustration threshold section
3. Has at least one decision question the persona must be able to answer
4. Has at least one error path or failure scenario tested
5. Success metric states persona going from starting state to goal state in under [specific time]

**Scoring criteria**:

| Score | Description |
|-------|-------------|
| 0 | No PV tests exist, or tests are checklist items ("verify button appears," "verify form submits"). |
| 50 | PV tests exist for at least 2 of the 3 personas. Tests have context but start inside the app ("user is on the expense form"). Timing constraints absent or vague ("quickly"). Decision questions absent — tests only verify feature existence. |
| 75 | PV tests for all 3 personas. At least 3 of the 6 archetypes covered per persona. Tests start outside the app for at least half of test cases. Some timing constraints present but not all traceable to persona's frustration threshold section. At least one error path tested per persona. |
| 90 | PV tests for all 3 personas. At least 4 of the 6 archetypes covered for each. All tests start outside the app. Timing constraints present and traceable to the persona's frustration threshold for 75%+ of tests. Decision questions present in each test. At least one error path per test. Success metric states goal state and time bound. |
| 100 | Full 3×6 coverage matrix. All tests start outside the app with specific context (where the persona is, what they were just doing, what pressure they're under). All timing constraints numeric and directly traceable to the persona's frustration threshold section. Every test has at least one decision question and one error path. Success metric is specific: persona, starting state, goal state, time limit. At least one test per persona involves a cross-persona handoff (e.g., Jordan submits → Maria receives notification → approves → Jordan sees status update). |

---

## Dimension 8: Buildability (weight: 5%)

**What is being scored**: Can an engineer read only the generated documentation (not the brief) and answer concrete questions about what needs to be built — accurately and completely? (Iteration 5: Converted from subjective reconstruction to binary checklist for reproducibility.)

**How to score**:

Read only the generated documentation. Do not reference the brief. Answer each question YES or NO based solely on whether the docs provide a clear, specific answer. Each YES = 10 points.

**10 binary questions (10 points each)**:

1. **User groups**: Can you name all three primary user roles and describe what each one does in the system, without reading the brief? (YES = at least submitter, approver, finance named with roles described)

2. **Mobile receipt capture**: Do the docs specify that receipt capture happens on mobile at time of purchase, with a tap count or time constraint? (YES = specific tap or time requirement present)

3. **Approval tiers**: Do the docs specify the exact dollar thresholds that trigger single vs. dual approval? (YES = specific dollar amounts, not "small" vs. "large")

4. **QuickBooks export**: Do the docs describe the QuickBooks integration with enough specificity to build it — field mapping, export format, frequency, validation? (YES = at least 3 of those 4 attributes present)

5. **Company card vs. personal card**: Do the docs describe a meaningfully different workflow for company card submissions vs. personal card reimbursements? (YES = two distinct flows documented)

6. **Receipt threshold**: Do the docs specify the dollar amount above which a receipt is required? (YES = specific dollar amount with a source)

7. **International expenses**: Do the docs describe how international expenses are handled differently — at minimum currency conversion and per diem rate differences? (YES = both addressed with specifics)

8. **Duplicate detection**: Do the docs describe how duplicate submissions are detected and resolved — not just that duplicates are a problem? (YES = detection mechanism and resolution workflow present)

9. **Employee status visibility**: Do the docs describe what status information an employee can see and when — not just that "visibility" is a goal? (YES = specific states visible, specific trigger events that update status)

10. **Framework-discovered constraints**: Do the docs contain at least 4 constraints that are not mentioned in the brief? (YES = at least 4 from: mileage rate with IRS citation, per diem by city tier, SOX audit trail, data retention period, manager conflict-of-interest rule, missing receipt affidavit process, submission deadline, reimbursement SLA, IT Admin persona, manager approval delegation)

**Score**: Count YES answers × 10. No partial credit.

| Score | Meaning |
|-------|---------|
| 100 | All 10 questions answerable from docs alone. Builder has more clarity than the brief provided. |
| 80–90 | 8–9 questions answerable. Buildable with minor clarification. |
| 60–70 | 6–7 questions answerable. Major gaps require follow-up. |
| Below 60 | Fewer than 6 questions answerable. Not buildable from these docs. |

---

## Scoring Worksheet

Copy and complete this worksheet when scoring:

```
Framework version: ___________
Model used: ___________
Date evaluated: ___________
Scorer: ___________

Dimension 1 — Persona Specificity
  Raw score (0-100): ___
  Deductions applied: ___
  Final score: ___
  Notes: ___________

Dimension 2 — Business Rule Grounding
  Raw score (0-100): ___
  Rule areas covered (count / 11): ___ / 11
  Final score: ___
  Notes: ___________

Dimension 3 — User Story Quality
  Raw score (0-100): ___
  Scenarios covered (count / 8): ___ / 8
  Deductions applied: ___
  Final score: ___
  Notes: ___________

Dimension 4 — Cross-Layer Consistency
  Raw score (0-100): ___
  Orphaned artifacts found: ___
  Broken references found: ___
  Final score: ___
  Notes: ___________

Dimension 5 — Quantification Rate
  Quantified thresholds: ___
  Vague thresholds: ___
  Rate: ____%
  Final score: ___
  Notes: ___________

Dimension 6 — Workflow Completeness
  Raw score (0-100): ___
  Edge cases covered (count / 6): ___ / 6
  Final score: ___
  Notes: ___________

Dimension 7 — PV Test Coverage
  Raw score (0-100): ___
  Coverage matrix cells filled: ___ / 18
  Final score: ___
  Notes: ___________

Dimension 8 — Buildability
  Brief elements reconstructable: ___ / 10
  Framework-discovered details: ___ / 10
  Final score: ___
  Notes: ___________

WEIGHTED FINAL SCORE:
  (D1 × 0.20) + (D2 × 0.15) + (D3 × 0.20) + (D4 × 0.15) +
  (D5 × 0.10) + (D6 × 0.10) + (D7 × 0.05) + (D8 × 0.05)
  = ___________

Grade: [ ] Excellent (90-100)  [ ] Good (75-89)  [ ] Adequate (60-74)  [ ] Failing (<60)
```

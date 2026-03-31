# Exemplar: 100% Reference Answer for Eval v1

This directory contains the reference answer for the expense reimbursement brief (`../brief.md`). These documents define what a score of 100% looks like for the four scoreable artifact types. They are used to calibrate scoring and to provide a concrete comparison target when a generated document scores below 90.

---

## How to Use the Exemplar

**When scoring a generated documentation set:**

1. Score each dimension using the rubric (`../rubric.md`) on its own terms — do not compare against the exemplar first. Score based solely on the rubric criteria.
2. After scoring, if a dimension scores below 90, open the corresponding exemplar file to identify specifically what the generated document is missing. The exemplar makes the gap concrete.
3. Use the exemplar as a calibration reference: if the generated personas contain approximately the same level of specificity as the exemplar personas, the score should be close to 100 for Dimension 1.

**When improving a documentation framework:**

Run the eval against the brief, note which dimensions score below 90, read the exemplar to understand what "done" looks like for that dimension, and revise the framework's templates or prompts to close the gap.

---

## What Makes Each File Exemplary

### `personas.md`

Every persona has all 6 required sections populated with specific numbers and real decisions. There are no vague qualifiers — every time threshold is numeric (e.g., "3 taps maximum, 60-second total tolerance"), every decision has named stakes (what goes wrong if the decision is made incorrectly), and every frustration threshold includes what the persona does instead of using the app when the threshold is exceeded. The Priya (IT Admin) persona is framework-discovered — it is not described in the brief as a named persona, but a complete framework will identify the need for a system administrator persona and document it fully.

### `business_rules.md`

Every rule has a testable statement, a specific source with citation (IRS publication numbers, SOX section numbers, GSA schedule references), explicit exception handling that names the actor who can grant the exception, an enforcement mechanism that specifies whether the system blocks, warns, or flags, and at least one cross-reference to a story or feature. No rule is circular. The exceptions themselves have rules. The cross-reference matrix at the end shows full bidirectional traceability.

### `user_stories.md`

Every story maps to a persona decision — not a feature. The "Real Why" section in each story describes a concrete pain point in specific terms. Acceptance criteria use actual data values ($47.50, not "[amount]"; "Capital Grille," not "[vendor]"). Every story has at least one error path with the exact error message text a user would see. Success metrics cite the specific section of the persona document they trace to. The end-to-end lifecycle story (US-EXPENSE-008) crosses three personas and documents the handoff events explicitly.

### `features.md`

12 feature specifications, each grounded in at least one business rule and referenced by at least one user story. This file is required for Dimension 4 (Cross-Layer Consistency) — without a features document, stories cannot trace to features and the cross-layer chain is broken. The traceability summary at the end of this file is the explicit bidirectional matrix that makes a 100% score on Dimension 4 verifiable.

### `workflows.md`

Both primary workflows open with a before-app state that describes in numbered steps exactly what each actor did before the tool existed — including the cost in time and risk. Happy paths include timing at every step and system response at every step (not just what the human does). Every decision point documents both branches. Error paths include recovery paths. Edge cases include international expenses, company card vs. personal card, dual approval routing, prior-month submissions, and SLA breach handling. The after-app state documents what changes and what remains manual.

---

## Expected Score

If you score the exemplar documents against the rubric, you should arrive at approximately these scores:

| Dimension | Expected Score | Notes |
|-----------|---------------|-------|
| 1. Persona Specificity | 100 (+5 bonus for Priya) | All 6 sections, all thresholds numeric, Priya is framework-discovered |
| 2. Business Rule Grounding | 100 | All 11 areas, all sourced with publication numbers, all have exceptions |
| 3. User Story Quality | 100 | All 8 scenarios, GIVEN/WHEN/THEN, concrete values, error paths |
| 4. Cross-Layer Consistency | 100 | Complete bidirectional traceability via features.md traceability table |
| 5. Quantification Rate | 95+ | >90% of thresholds are specific numbers |
| 6. Workflow Completeness | 100 | Both workflows, all 6 edge cases, before/after state |
| 7. PV Test Coverage | — | PV tests are not in the exemplar (they are generated from the personas + stories) |
| 8. Buildability | 100 | All 10 binary questions answerable from docs |

If your scoring of the exemplar produces significantly lower scores on any dimension, recalibrate your scoring approach against the rubric criteria before scoring generated docs.

---

## Exemplar Versioning

These exemplar files are fixed artifacts for eval-v1. They define what 100% means for this brief under this rubric.

If a genuine improvement to the exemplar is identified — a missing business rule, a more accurate persona detail, a workflow edge case that was omitted — that improvement creates a new exemplar for eval-v2, not a patch to eval-v1. Patching the exemplar mid-evaluation would change what 100% means and make prior scores incomparable.

To propose an exemplar improvement: document the proposed change and the reason it is a genuine improvement (not just a style preference), and file it as a contribution to eval-v2 planning.

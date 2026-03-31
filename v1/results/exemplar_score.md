# Exemplar Scoring Worksheet

**Framework version**: exemplar v1
**Model used**: claude-sonnet-4-6
**Date evaluated**: 2026-03-28
**Scorer**: AI (automated)
**Source files evaluated**:
- `eval/v1/exemplar/personas.md`
- `eval/v1/exemplar/business_rules.md`
- `eval/v1/exemplar/features.md`
- `eval/v1/exemplar/user_stories.md`
- `eval/v1/exemplar/workflows.md`

---

## Dimension 1 — Persona Specificity (weight: 20%)

**Rubric tier**: 100
**Raw score**: 100
**Deductions applied**: 0

No vague qualifiers found in place of numeric thresholds. All threshold-bearing statements across all 4 personas are numeric: "60–90 seconds," "3 taps," "90–120 seconds," "5–8 minutes," "20 seconds," "7 minutes," "10 seconds," "5 minutes," "3 seconds," "30 seconds," "2 hours," "5 business days," "3 business days," "$500," "$25," "$75," "$2,000," "4 hours," "5 business days," "15 minutes," "30 minutes," "5 business days." No instance of "quickly," "soon," "often," or "fast" used as a threshold substitute.

**Priya bonus**: +5 earned — PER-004 (Priya) is present with all 6 required sections: Decisions This Persona Makes, Triggers, Time Constraints Per Task, Before & After the App, How They Measure Their Own Success, and Frustration Threshold. Persona table notes RBAC Status: Complete. Capped at 100.

**Final score**: 100

**Evidence notes**:
- All 4 personas present (PER-001 Jordan, PER-002 Maria, PER-003 David, PER-004 Priya) with all 6 required sections fully populated.
- Every time threshold is numeric. Examples: Jordan's receipt capture = "60–90 seconds, 3 taps maximum"; Maria's single mobile approval = "90–120 seconds"; David's QuickBooks export target = "90 minutes"; Priya's user deactivation = "15 minutes from receiving HR notice."
- Every decision has explicit stakes and current method. Example: Jordan's "whether to submit an expense incurred 35 days ago — Stakes if wrong: Submission rejected, out of pocket permanently. Current method: Does not know there is a deadline."
- Before & After includes integration implications for all 4 personas: mobile camera + push notifications (Jordan), app queue (Maria), QuickBooks OAuth/CSV (David), SSO/SAML/HRIS sync (Priya).
- "How they measure success" references manager evaluation criteria for all 4: Jordan's manager evaluates on sales quota and perceived professionalism; Maria's VP on team quota, retention, and compliance findings; David's CFO on reporting accuracy, clean audits, and days-to-close; Priya's VP Operations on system uptime, provisioning speed, and zero post-termination access incidents.
- Frustration thresholds have 3–4 distinct contexts with numeric limits and explicit fallback behaviors (churn triggers) for all 4 personas.
- RBAC permissions fully mapped per persona in tabular form.
- Churn triggers explicitly named for Jordan, Maria, David, and Priya.

---

## Dimension 2 — Business Rule Grounding (weight: 15%)

**Rule areas covered**: 11 / 11
1. Approval thresholds: BR-001 ($500 single), BR-002 ($500–$2,000 dual, >$2,000 Controller required) ✓
2. Receipt requirements: BR-003 ($25 threshold, IRS Publication 463) ✓
3. Submission deadline: BR-004 (30-day warning/flag, 60-day hard cutoff, IRS Rev Ruling 2006-56) ✓
4. Mileage reimbursement rate: BR-005 ($0.70/mile, IRS Notice 2025-5) ✓
5. Per diem rates: BR-007 (GSA FTR 41 CFR Part 301, FY2025: $68/day standard; Tier 1 $79–92/day) ✓
6. Company card vs. personal card workflow: BR-008 ✓
7. International expense handling: BR-011 (Federal Reserve H.10, State Dept Foreign Per Diem) ✓
8. Duplicate submission detection: BR-010 (fuzzy match ≥ 80%, ±5% amount, ±7 days) ✓
9. Manager conflict of interest: BR-009 (SOX Section 404, COSO Principle 10) ✓
10. Reimbursement timing SLA: BR-012 (5 business days, CA Labor Code §2802 cited) ✓
11. Audit trail / data retention: BR-014 (SOX Section 404/802) + BR-015 (7 years, IRS Rev Proc 98-25, SOX Section 802) ✓

**Rubric tier**: 100
**Raw score**: 100
**Deductions applied**: 0

- Receipt threshold $25 cited to IRS Publication 463 (specific section: "What Records to Keep") — not copied from the brief's vague "maybe $25 or $50." No vague-number deduction.
- Mileage rate $0.70/mile cited to IRS Notice 2025-5 (published December 2024) with IRS URL. No deduction.
- Per diem $68/day cited to GSA Federal Travel Regulation (41 CFR Part 301), FY2025 table with gsa.gov URL. Tier 1 city range ($79–$92) also provided. No deduction.

**Final score**: 100

**Evidence notes**:
- Every rule has: testable statement, specific source (IRS publication number/section, SOX section, GSA regulation cite with URL, COSO principle), exception handling with named actors, enforcement mechanism (Block/Warn/Flag/Route/Read-only), and at least one story or feature reference.
- Rule cross-reference matrix at end of business_rules.md maps every rule to personas, user stories, and features.
- Exception handling is specific: BR-001 exceptions name "manager's manager" and "Admin" as the actors. BR-004 exceptions distinguish 31–60 day range (Controller acknowledgment required) from >60 day range (treated as taxable wages). BR-006 names the specific limit (10 affidavits/year, 3 per report).
- Enforcement mechanisms include exact error message text: BR-003 displays "Receipt required for expenses of $25.00 or more. Attach a receipt or submit a missing receipt affidavit." BR-006 displays "You have reached the maximum number of missing receipt affidavits for this year. Contact your manager or Finance to proceed."
- No rule is circular. No threshold is guessed from the brief.
- BR-016 (Expense Category Limits) and BR-017 (Policy Violation Escalation) are framework-discovered additions beyond the core 11 required areas.

---

## Dimension 3 — User Story Quality (weight: 20%)

**Scenarios covered**: 8 / 8
1. Submitter — happy path with receipt: US-EXPENSE-001 ✓
2. Submitter — missing receipt/affidavit: US-EXPENSE-002 ✓
3. Submitter — international expense: US-EXPENSE-003 ✓
4. Approver — batch approval mobile: US-EXPENSE-004 ✓
5. Approver — duplicate/suspicious: US-EXPENSE-005 ✓
6. Finance — monthly QuickBooks export: US-EXPENSE-006 ✓
7. Finance — compliance report/audit trail: US-EXPENSE-007 ✓
8. Cross-persona handoff: US-EXPENSE-008 ✓

**Rubric tier**: 90 (not 100 — see notes below)
**Raw score**: 90
**Deductions applied**: 0

- Tautological "so that" clauses: None found. Every "so that" states a persona outcome with stakes. Examples: US-EXPENSE-001 "so that the reimbursement clock starts today, not when I eventually get around to sorting through crumpled receipts on Friday night"; US-EXPENSE-005 "so that I stop accidentally approving the same expense twice and protect the company from a pattern of fraud I can't currently detect."
- Placeholder data: None found. All acceptance criteria use concrete values throughout. Examples: "$47.50 at Chipotle," "€142.00 restaurant receipt from Berlin, Germany," "March 10 at 9:00am," "$195.00 at 'The Capital Grille,'" "EXP-2026-0312-0047," "87 expense reports."

**Why not 100**: The 100-tier rubric requires "PV walkthrough present for each story." The exemplar contains PV walkthroughs for only 4 of 8 stories:
- PV-001 present in US-EXPENSE-001 (Jordan — receipt capture) ✓
- PV-002 present in US-EXPENSE-002 (Jordan — missing receipt) ✓
- PV-003 present in US-EXPENSE-003 (Jordan — international) ✓
- PV-004 present in US-EXPENSE-004 (Maria — batch approval) ✓
- **US-EXPENSE-005 has no PV Walkthrough section** ✗
- **US-EXPENSE-006 has no PV Walkthrough section** ✗
- **US-EXPENSE-007 has no PV Walkthrough section** ✗
- **US-EXPENSE-008 has no PV Walkthrough section** ✗

The 90-tier does not mention PV walkthroughs. All 90-tier criteria are met: GIVEN/WHEN/THEN throughout, error paths with specific error message text, numeric success metrics traceable to persona sections, BR-NNN references, Real Why and Current Workaround present for all stories. The missing PV walkthroughs for stories 5–8 hold this dimension at 90 rather than 100.

**Final score**: 90

**Evidence notes**:
- Every story maps to a persona decision, not a feature. US-EXPENSE-001 maps to Jordan's decision "Submit now (mobile) or wait for desktop." US-EXPENSE-005 maps to Maria's decision "Is this flagged expense a genuine duplicate or a coincidental match?" US-EXPENSE-006 maps to David's decision "Whether to process end-of-month export with known exceptions outstanding."
- All GIVEN/WHEN/THEN criteria use concrete data: real names (Jordan Chen, Maria Rodriguez, David Chen), specific amounts ($47.50, $55.00, $195.00, $1,200.00), real dates (March 10, March 21, March 31, 2026), and exact error message text.
- Error paths present in all 8 stories with specific message text. Examples: "You have reached the maximum number of missing receipt affidavits for this year (10). Contact your manager or Finance to proceed." "Exchange rate source is required for foreign currency expenses." "This report requires two approvals."
- Success metrics are numeric and explicitly traced to persona sections: US-EXPENSE-001 "Traceable to PER-001 'How They Measure Their Own Success': zero reports sent back, 5 days to reimbursement." US-EXPENSE-006 "Traceable to PER-003: monthly reconciliation under 2 hours, zero audit findings."
- 4 of 8 stories include PV walkthroughs starting outside the app with specific physical context (standing outside restaurant, reviewing bank statement at home on Sunday, international trip 7 days ago, 5-minute break between client calls).

---

## Dimension 4 — Cross-Layer Consistency (weight: 15%)

**Orphaned artifacts found**: 3
1. PER-004 (Priya) has no user story. FEAT-011 explicitly acknowledges: "no specific user story; covered through Priya's workflow in workflows.md."
2. FEAT-011 (Admin Configuration) has no user story anchor (same cause as above).
3. No workflows.md document creates a PV walkthrough for Priya's admin configuration (workflows.md covers Priya's workflows implicitly through integration notes).

**Broken references found**: 2 categories of broken references identified

**Category A — Feature ID system mismatch (exemplar defect)**:
business_rules.md references features using a naming convention (`FEAT-APPROVAL-001`, `FEAT-SUBMISSION-001`, `FEAT-COMPLIANCE-001`, `FEAT-FRAUD-001`, `FEAT-AUDIT-001`, `FEAT-REIMBURSEMENT-001`, `FEAT-INTERNATIONAL-001`, `FEAT-EXPORT-001`) that does not exist anywhere in features.md. features.md uses a numeric registry (`FEAT-001` through `FEAT-012`). No FEAT-NNN-NAME ID from business_rules.md can be resolved against features.md. This means every business rule's "Referenced By" feature citations are broken cross-references.

Specific broken feature references in business_rules.md:
- BR-001: FEAT-APPROVAL-001 (does not exist)
- BR-002: FEAT-APPROVAL-001, FEAT-APPROVAL-002 (neither exists)
- BR-003: FEAT-SUBMISSION-001 (does not exist)
- BR-004: FEAT-SUBMISSION-001, FEAT-COMPLIANCE-001 (neither exists)
- BR-005: FEAT-SUBMISSION-001, FEAT-COMPLIANCE-001 (neither exists)
- BR-006: FEAT-SUBMISSION-001, FEAT-COMPLIANCE-001 (neither exists)
- BR-007: FEAT-SUBMISSION-001, FEAT-INTERNATIONAL-001 (neither exists)
- BR-008: FEAT-SUBMISSION-001, FEAT-EXPORT-001 (neither exists)
- BR-009: FEAT-APPROVAL-001, FEAT-COMPLIANCE-001 (neither exists)
- BR-010: FEAT-FRAUD-001, FEAT-APPROVAL-001 (neither exists)
- BR-011: FEAT-SUBMISSION-001, FEAT-INTERNATIONAL-001 (neither exists)
- BR-012: FEAT-REIMBURSEMENT-001 (does not exist)
- BR-013: FEAT-EXPORT-001 (does not exist)
- BR-014: FEAT-COMPLIANCE-001, FEAT-AUDIT-001 (neither exists)
- BR-015: FEAT-COMPLIANCE-001, FEAT-AUDIT-001 (neither exists)
- BR-016: FEAT-COMPLIANCE-001 (does not exist)
- BR-017: FEAT-COMPLIANCE-001, FEAT-FRAUD-001 (neither exists)

**Category B — Wrong business rule ID in features.md**:
FEAT-004 (Duplicate Detection) in features.md lists `BR-008` as its governing business rule. But BR-008 is "Company Card vs. Personal Card Workflow Difference." The actual Duplicate Submission Detection rule is BR-010. This is an incorrect rule citation — FEAT-004 should reference BR-010.

**Bidirectional traceability**:
- Forward (persona → story → feature): complete for Jordan, Maria, David. features.md traceability summary correctly uses FEAT-001/FEAT-012 IDs and US-EXPENSE-NNN IDs, which are internally consistent.
- Backward (rule → feature): broken. business_rules.md cross-reference matrix lists FEAT-NNN-NAME IDs that don't exist.
- The features.md traceability summary table is internally consistent (features.md → business_rules.md → user_stories.md), but the reverse path from business_rules.md → features.md is broken due to ID mismatch.

**Rubric tier**: 75 (capped at this tier due to the orphaned Priya/FEAT-011 artifact and broken cross-references; would otherwise qualify for 90-tier criteria on story/persona/rule coverage)

**Final score**: 75

**Evidence notes**:
- All 3 primary personas (Jordan, Maria, David) appear in multiple stories with correct ID references.
- All 8 user stories map to features via the features.md traceability summary.
- 17 of 17 business rules are referenced by at least one story or feature in the cross-reference matrix — exceeds the 90-tier threshold.
- features.md correctly references BR-NNN IDs that exist in business_rules.md (forward direction works).
- business_rules.md's "Referenced By" fields use FEAT-NNN-NAME IDs that have no corresponding entries in features.md (reverse direction is broken).
- The 75-tier cap is triggered by: (1) Priya/FEAT-011 orphan and (2) broken cross-references in the business_rules → features direction.

---

## Dimension 5 — Quantification Rate (weight: 10%)

**Quantified thresholds** (count: 47 identified):
1. $500 single/dual approval threshold (BR-001, BR-002)
2. $2,000 Controller-required approval threshold (BR-002)
3. $25 receipt threshold (BR-003)
4. $75 IRS receipt threshold (BR-003 note, context)
5. 2 business days escalation window for manager unavailability (BR-001)
6. 30 calendar days submission deadline (BR-004)
7. 60 days hard cutoff (BR-004)
8. 5 business days exception response window (BR-017)
9. $0.70/mile mileage rate (BR-005)
10. 3 affidavits per report limit (BR-006)
11. 10 affidavits per year limit (BR-006)
12. $100 affidavit threshold requiring additional documentation (BR-006)
13. $68/day standard GSA per diem (BR-007)
14. $79–$92/day Tier 1 city GSA per diem (BR-007)
15. 75% rate for first/last travel day (BR-007)
16. 80% fuzzy match threshold (BR-010)
17. ±5% amount tolerance for duplicate (BR-010)
18. 7 calendar day date tolerance for duplicate (BR-010)
19. 5 business days reimbursement SLA (BR-012)
20. 30 business days new employee SLA extension (BR-012)
21. 7 years data retention (BR-015)
22. $75/person solo meal limit (BR-016)
23. $150/person client meal limit (BR-016)
24. $25/recipient gift limit (BR-016, IRS §274(b))
25. $350/night U.S. hotel limit (BR-016)
26. $150 transportation single-trip limit (BR-016)
27. $1,500 conference registration limit (BR-016)
28. 60–90 seconds receipt capture time (Jordan persona, frustration threshold)
29. 3 taps maximum receipt capture (Jordan persona, multiple contexts)
30. 10 minutes batch submission window (Jordan persona)
31. 5 minutes rejection response window (Jordan persona)
32. 30 seconds status check tolerance (Jordan persona)
33. 5 business days days-to-reimbursement (Jordan success metric)
34. 45–60 minutes current weekly batch time (Jordan pain point)
35. 90–120 seconds single mobile approval (Maria persona)
36. 5–8 minutes batch approval window (Maria persona)
37. 20 seconds search tolerance (Maria frustration)
38. 7 minutes batch completion maximum (Maria frustration)
39. 10 seconds duplicate investigation start (Maria frustration)
40. 40–60 approval requests/week (Maria demographics)
41. 90 minutes target QuickBooks export (David persona)
42. 6 hours current reconciliation (David pain point)
43. 20–30 minutes high-value approval review (David time constraint)
44. 5 minutes audit trail retrieval (David frustration threshold)
45. 30 seconds expense search tolerance (David frustration)
46. 5 business days Priya's provisioning SLA for new hires (Priya triggers)
47. 4 hours Priya's account deactivation SLA (Priya triggers)

**Vague thresholds** (count: 0 material instances)
No instances found where a threshold, limit, or duration is expressed as a vague qualifier ("quickly," "soon," "often," "large," "significant") when a number was possible and expected. A small number of qualitative descriptors exist ("high urgency," "medium urgency") but these are priority classification labels in tabular contexts, not thresholds.

**Rate**: ~100% quantified (47+ quantified, 0 material vague thresholds identified)
**Final score**: 100

---

## Dimension 6 — Workflow Completeness (weight: 10%)

**Edge cases covered**: 6 / 6
1. International (currency conversion): ✓ — Edge Case 1 in Workflow 1 (€142 Berlin receipt, EUR/USD with credit card rate 1.0856, receipt threshold check applied to USD equivalent)
2. Company card vs. personal card: ✓ — Edge Case 2 in Workflow 1 (Jordan selects "Company Card," form changes to "Categorization Review," no reimbursement record created, separate QuickBooks export)
3. Duplicate: ✓ — Error Path 2 in Workflow 1 (Jordan submits $195 "Capital Grille" duplicate; two decision branches: confirmed duplicate → Maria rejects; legitimate similar → Maria overrides with justification)
4. Prior-month: ✓ — Edge Case 1 in Workflow 2 (February 25 expense approved March 3; system uses approval date for export inclusion; "Prior Period" note in Memo field)
5. Export failure: ✓ — Error Path 2 in Workflow 2 (QuickBooks returns date format error; root cause analysis; two paths: workaround via Excel or bug report to Priya)
6. Approval chain variation: ✓ — Edge Case 3 in Workflow 1 (Jordan submits $1,200; Maria approves → routes to David; both branches documented: single <$500 and dual ≥$500)

**Before-app state**: present for both workflows
- Workflow 1: 12-step detailed description of Jordan's current email+receipt process with cost metrics (45–60 minutes/week, 1-in-5 receipt loss, 3–4 week reimbursement, 6-week worst case)
- Workflow 2: 17-step description of David's 6-hour monthly reconciliation process with specific failure modes (Admin column renaming causing QuickBooks field mapping failure, formula error discovered on Day 3 of close)

**After-app state**: present for both workflows
- Workflow 1: Jordan's experience in 4 bullet points (push notifications, zero Slack messages, zero manual steps). Maria's (one-tap approval). David's (zero manual data entry).
- Workflow 2: David's time reduction (20 minutes vs. 6 hours), QuickBooks state, CFO visibility via dashboard, remaining manual steps explicitly listed (journal entry posting, ACH initiation if no payroll integration), all integration points named (QuickBooks Online, payroll system, HRIS).

**Error paths per workflow**:
- Workflow 1: 2 error paths (missing receipt → affidavit with 2 branches; duplicate submission with 2 resolution branches)
- Workflow 2: 2 error paths (unmapped categories with 2 branches: configure now vs. proceed with exceptions; QuickBooks import failure with manual workaround)

**Rubric tier**: 100
**Final score**: 100

**Evidence notes**:
- Every decision point documents both branches. Examples: "[Decision Point: Does Jordan have the receipt?] Branch A — Jordan can find the receipt... Branch B — Receipt is lost..." "[Decision Point: Single or dual approval?]... If the expense were $600.00..." "[Decision Point: Configure mapping now or proceed with exceptions?] Branch A — Configure mapping now... Branch B — Proceed with exceptions..."
- Timing specified at each step. Examples: "T+0," "T+5s," "T+45s," "T+50s," "T+51s," "T+55s," "T+2h," "T+2h+10s," "T+3 business days."
- System response specified at each step with exact content: "OCR processes photo; amount ($245.00) and merchant pre-filled in 2–3 seconds," "Maria receives: 'New expense for approval: Jordan Chen — $245.00 (1 item)'."
- Integration points explicitly documented in Workflow 2 after-app state: QuickBooks Online (OAuth), payroll system (API/ACH, optional), HRIS (optional sync).
- State machine appears complete: Draft → Submitted → Pending Approval → [single: Approved — Pending Reimbursement Processing] → Reimbursement Processed; [dual: Pending Finance Approval] → Approved — Pending Reimbursement; plus Flagged/Duplicate Review, Rejected.

---

## Dimension 7 — PV Test Coverage (weight: 5%)

**Coverage matrix** (Priya excluded per rubric):

| Archetype | Jordan (PER-001) | Maria (PER-002) | David (PER-003) |
|-----------|-----------------|-----------------|-----------------|
| Interruption | ✗ | ✗ | ✗ |
| Ritual | ✓ PV-001 (Uber waiting, weekly submission) | ✓ PV-004 (5-min break between meetings) | ✗ |
| Emergency | ✗ | ✓ PV-004 (12 minutes before next call — dual-coded with Ritual) | ✗ |
| Exception | ✓ PV-002 (damaged/lost receipt, affidavit) | ✗ | ✗ |
| Reporting | ✗ | ✗ | ✗ |
| Recovery | ✗ | ✗ | ✗ |

Additional walkthroughs found:
- PV-003: Jordan submits international expenses (Jordan: Interruption-adjacent — recently returned from trip, 30-day deadline pressure; closest to Ritual or Emergency, not Interruption as defined)

**Cells clearly filled**: 5–6 / 18 (generous counting; PV-004 is dual-coded Ritual + Emergency for Maria; PV-003 is Jordan's closest to Interruption or Emergency but driven by deadline not an unexpected event)

**Scoring notes on coverage gaps**:
- No PV tests exist for David (PER-003). Zero of David's 6 archetypes are covered.
- Interruption archetype: absent for all three personas. No test starts with an unexpected event pulling the persona away from something else.
- Recovery archetype: absent for all three personas. No test starts with "persona made a mistake and needs to fix it."
- Reporting archetype: absent for all three personas.
- Jordan: only Ritual (PV-001) and Exception (PV-002) clearly covered. PV-003 is deadline-driven and closer to Emergency, but does not begin with a surprise notification or interruption.
- Maria: only PV-004, which is Ritual + Emergency (batch queue + deadline pressure), counted once.
- PV tests for US-EXPENSE-005, US-EXPENSE-006, US-EXPENSE-007, and US-EXPENSE-008 are entirely absent.

**Tests start outside app**: yes for all 4 PV walkthroughs present — every one opens with specific physical/situational context (standing outside restaurant with Uber 8 minutes away; reviewing bank statement at home Sunday evening; returned from Berlin 7 days ago; hallway between meetings, phone in one hand).

**Timing constraints traceable to frustration threshold**: yes for all 4 PV tests present. All timing constraints are cited to the persona's Frustration Threshold or Time Constraints section.

**Rubric tier**: 50 (fewer than 3 archetypes covered per persona; David has zero coverage; Recovery absent for all)

**Final score**: 50

**Evidence notes**:
- The 75-tier requires "at least 3 of the 6 archetypes covered per persona." Jordan has 2–3 (depending on how PV-003 is classified). Maria has 1–2 (PV-004 counted as 1 test; dual-codes Ritual and Emergency but is a single walkthrough). David has 0.
- The 50-tier says "PV tests exist for at least 2 of the 3 personas. Tests have context but start inside the app." Tests are present for Jordan and Maria (2 of 3), and they do start outside the app — which is above the 50-tier criterion. However, David's complete absence and the 2-or-fewer archetypes per persona prevent reaching the 75-tier.
- Conservatively scoring at 50: the rubric's 75-tier requires "all 3 personas" and "at least 3 archetypes covered per persona." Neither criterion is met (David absent; Maria has 1–2 archetypes; Jordan has 2–3). The test quality for the 4 that exist is high (starts outside app, timing traceable), but coverage is insufficient for 75.

---

## Dimension 8 — Buildability (weight: 5%)

| Question | Answer | Evidence |
|----------|--------|---------|
| 1. User groups | YES | personas.md: Jordan (Submitter, PER-001), Maria (Approver, PER-002), David (Finance Reviewer, PER-003), Priya (System Admin, PER-004), each with role descriptions, RBAC tables, and system function definitions |
| 2. Mobile receipt capture | YES | FEAT-001: "Receipt photo captured in 3 taps from app launch to confirmation"; "Maximum time from app open to confirmation: 90 seconds on a 3-year-old device"; personas.md PER-001: "3 taps maximum, 60-second total time" |
| 3. Approval tiers | YES | BR-001: "≤$500.00 requires approval from the submitter's direct manager only"; BR-002: ">$500.00 requires approval from direct manager AND Controller"; sub-rule BR-002b: ">$2,000 requires Controller specifically" |
| 4. QuickBooks export | YES | BR-013: lists 9 required export fields (date, vendor, category mapped to QB account code, USD amount, employee name, expense report ID, payment method, approval timestamp + approver name, notes); FEAT-006: export format columns named, pre-validation described, OAuth integration specified, target time "<5 minutes for up to 500 records" |
| 5. Company card vs. personal card | YES | BR-008: two distinct flows documented (BR-008a company card = categorization only; BR-008b personal/cash = full reimbursement); Workflow 1 Edge Case 2 documents step-by-step both paths; separate export files documented |
| 6. Receipt threshold | YES | BR-003: "$25.00 or greater requires an attached receipt"; source cited as "IRS Publication 463, Section 'What Records to Keep'" |
| 7. International expenses | YES | BR-011: foreign currency with exchange rate source required (Federal Reserve H.10, card statement, or IRS yearly average); per diem via U.S. State Department DSSR; first/last day 75% proration; FEAT-009: specifics of currency entry and per diem lookup |
| 8. Duplicate detection | YES | BR-010: detection logic = fuzzy match ≥ 80% + amount within ±5% + date within ±7 days; three confidence levels (High Confidence, Probable, Low); resolution workflow = side-by-side comparison → reject as duplicate OR approve with written override justification; all in FEAT-004 |
| 9. Employee status visibility | YES | FEAT-008: status values enumerated (Draft / Submitted / Under Review / Approved / Rejected / Paid); push notification on every state change; "Approved status shows: estimated payment date"; "Paid status shows: amount paid, payment date, payroll reference number" |
| 10. Framework-discovered constraints | YES | At least 10 constraints not in the brief: (1) $0.70/mile mileage rate with IRS Notice 2025-5; (2) GSA per diem by city tier; (3) SOX Section 404 conflict-of-interest rule BR-009; (4) 7-year SOX data retention BR-015; (5) IRS accountable plan 60-day rule grounding BR-004 submission deadline; (6) missing receipt affidavit process BR-006 with 10/year limit; (7) 5-business-day reimbursement SLA with California Labor Code §2802; (8) IT Admin persona Priya PER-004; (9) company card vs. personal card workflow distinction BR-008; (10) U.S. State Department DSSR for international per diem |

**YES count**: 10 / 10
**Final score**: 100 (10 × 10)

---

## Weighted Final Score

| Dimension | Score | Weight | Contribution |
|-----------|-------|--------|-------------|
| D1 Persona Specificity | 100 | 20% | 20.00 |
| D2 Business Rule Grounding | 100 | 15% | 15.00 |
| D3 User Story Quality | 90 | 20% | 18.00 |
| D4 Cross-Layer Consistency | 75 | 15% | 11.25 |
| D5 Quantification Rate | 100 | 10% | 10.00 |
| D6 Workflow Completeness | 100 | 10% | 10.00 |
| D7 PV Test Coverage | 50 | 5% | 2.50 |
| D8 Buildability | 100 | 5% | 5.00 |
| **TOTAL** | | **100%** | **91.75** |

**Grade**: [X] Excellent (90–100)  [ ] Good (75–89)  [ ] Adequate (60–74)  [ ] Failing (<60)

**Minimum floor rule**: Any dimension below 50? No — D7 is at 50, which is the boundary (floor rule triggers only for scores *below* 50). D4 is 75, D7 is 50. Floor rule does not apply.

---

## Rubric/Exemplar Alignment

The exemplar scores 91.75 — Excellent grade, above the 90 pass threshold. However, D3, D4, and D7 score below 100. D7 at 50 is the most significant gap. This section documents whether each sub-100 score reflects a rubric problem, an exemplar problem, or both.

---

### D3 — User Story Quality (score: 90)

**Gap**: 4 of 8 stories lack PV Walkthrough sections. The 100-tier requires "PV walkthrough present for each story." Stories US-EXPENSE-005, US-EXPENSE-006, US-EXPENSE-007, and US-EXPENSE-008 have no PV Walkthrough.

**Is this a rubric problem?**
No. The rubric's 100-tier specification is clear and reasonable: if PV walkthroughs are required per story, an exemplar claiming 100% should have them. The rubric is correct to require this.

**Is this an exemplar problem?**
Yes. The exemplar is missing PV walkthroughs for 4 of 8 user stories. This is a genuine content gap. The 4 missing walkthroughs would need:
- PV for US-EXPENSE-005 (Maria investigating a duplicate flag — could start: "Maria is between meetings and receives a 'High Confidence Duplicate' notification on her phone. She has 4 minutes before her next call.")
- PV for US-EXPENSE-006 (David running month-end close — could start: "David arrives at his desk at 8am on March 31. CFO review is scheduled for 3pm. This is the only morning session available for the export.")
- PV for US-EXPENSE-007 (David responding to auditor — could start: "David's phone rings at 2pm. External auditors want documentation for three specific expenses within the hour.")
- PV for US-EXPENSE-008 (cross-persona handoff — could start with Jordan outside a restaurant and trace through to Maria's phone notification and David's reimbursement processing)

**What should be fixed**: Add PV Walkthrough sections to US-EXPENSE-005, US-EXPENSE-006, US-EXPENSE-007, and US-EXPENSE-008. This would push D3 to 100.

---

### D4 — Cross-Layer Consistency (score: 75)

**Gap 1 — Priya/FEAT-011 orphan**: Same gap as seen in the baseline. PER-004 has no user story.

**Is this a rubric problem?**
Partially. The rubric's D7 explicitly excludes Priya from PV test coverage, acknowledging she is a "setup persona with no regular usage pattern." The D4 rubric does not grant a similar exemption. A scorer applying D4 strictly must cap at 75 for the Priya orphan even though she is a system-administration persona whose workflows are covered in workflows.md. The rubric is internally inconsistent: it excuses Priya from D7 but not from D4.

**What should be fixed in the rubric**: Add a note to D4 parallel to D7's Priya exemption. Suggested text: "Note: PER-004 (IT/Ops Administrator) is exempt from the story-layer traceability requirement when the persona's workflows are fully documented in the workflows document. Priya's absence from user stories is not counted as an orphaned artifact if workflows.md documents her configuration and administration workflows."

**Gap 2 — Feature ID mismatch**: business_rules.md references `FEAT-APPROVAL-001`, `FEAT-SUBMISSION-001`, etc. in every "Referenced By" field. features.md uses `FEAT-001` through `FEAT-012`. These are incompatible naming systems. Every business rule's feature citation is a broken reference.

**Is this a rubric problem?**
No. The rubric correctly requires zero broken ID references. Broken references are a genuine consistency defect, not a rubric design flaw.

**Is this an exemplar problem?**
Yes. This is a concrete exemplar defect — the business rules document was authored with a different feature ID convention than the features document. One of the two must be updated to use consistent IDs.

**Additional exemplar defect**: FEAT-004 (Duplicate Detection) in features.md lists `BR-008` (Company Card workflow) as its governing business rule instead of `BR-010` (Duplicate Submission Detection). This is a wrong rule citation.

**What should be fixed in the exemplar**:
- Option A (preferred): Update business_rules.md "Referenced By" fields to use FEAT-001 through FEAT-012 IDs matching features.md. Every rule's citations would need updating.
- Option B: Update features.md to use the NNN-NAME format and rebuild the registry.
- Fix FEAT-004's business rule citation from `BR-008` to `BR-010`.

Fixing these issues would push D4 to 90. To reach 100, Priya would also need at least one user story (or the rubric would need a D4 Priya exemption as noted above).

---

### D7 — PV Test Coverage (score: 50)

**Gap**: The exemplar contains PV tests (walkthroughs) for only Jordan and Maria, covering 4 of 18 archetype cells. David has zero PV coverage. The Recovery archetype is absent for all personas. Interruption, Reporting, and Recovery archetypes are absent for all 3 personas.

**Is this a rubric problem?**
No. The rubric's coverage matrix (3 personas × 6 archetypes = 18 cells) is well-defined. The rubric's D7 criteria at 75, 90, and 100 tiers are clear about minimum archetype coverage requirements. This is not a rubric problem.

**Is this an exemplar problem?**
Yes. This is the most significant exemplar defect found. The exemplar was authored with PV walkthroughs embedded only in the first 4 user stories (US-EXPENSE-001 through US-EXPENSE-004). Stories 5–8 have no PV walkthroughs, and no standalone PV test document exists. The result is:
- David (PER-003): 0 PV tests. Finance personas have no walkthrough coverage at all.
- Recovery archetype: absent for all 3 personas. No test covers a persona correcting a mistake.
- Interruption archetype: absent for all 3 personas.
- Reporting archetype: absent for all 3 personas.

To reach the 75-tier (all 3 personas, at least 3 archetypes each), the exemplar needs at minimum:
- David: 3 PV tests (Ritual: month-end close walkthrough; Emergency: auditor-on-phone walkthrough; Exception or Reporting: monitoring for SLA breach walkthrough)
- Jordan: 1 additional PV test (Recovery: fixing an incorrectly categorized expense; or Interruption: receiving a rejection notification mid-day)
- Maria: 2 additional PV tests (Exception or Interruption: responding to a duplicate-flag notification; Recovery: reversing an approval after discovering a fraud)

To reach 100 (full 3×6 matrix): 9–10 additional PV walkthroughs needed.

**What should be fixed**: Add a standalone PV test section to user_stories.md or a separate `pv_tests.md` file covering the full 3×6 matrix. At minimum, add David's Ritual, Emergency, and one other archetype to achieve the 75-tier. Recovery for all 3 personas should be added to close the systematic gap.

---

### Summary of Alignment Status

| Dimension | Score | Problem Location | Fix Required |
|-----------|-------|-----------------|-------------|
| D1 | 100 | — | None |
| D2 | 100 | — | None |
| D3 | 90 | Exemplar: missing PV walkthroughs for stories 5–8 | Add 4 PV walkthroughs to US-EXPENSE-005/006/007/008 |
| D4 | 75 | Exemplar: feature ID mismatch (FEAT-NNN-NAME vs FEAT-NNN); wrong BR citation in FEAT-004. Rubric: no Priya exemption for D4 despite D7 exemption | Fix ID consistency in exemplar; fix FEAT-004 BR citation; add D4 Priya exemption note to rubric |
| D5 | 100 | — | None |
| D6 | 100 | — | None |
| D7 | 50 | Exemplar: David has zero PV coverage; Recovery, Interruption, Reporting archetypes absent for all 3 personas | Add PV walkthroughs for David (3+ tests) and missing archetypes for Jordan and Maria |
| D8 | 100 | — | None |

**Is the exemplar a reliable ceiling?**
Partially. For D1, D2, D5, D6, and D8 — yes, the exemplar is a reliable 100% ceiling. For D3, D4, and D7, the exemplar scores below 100 due to genuine content gaps, not rubric ambiguity. A framework producing documentation identical to the exemplar would score 91.75, not 100.

**Recommended action**: Fix the exemplar's three gaps before using this eval framework in production. The D7 gap (score: 50) is the most damaging — it means the exemplar provides no reference ceiling for PV test coverage, which is a key quality signal. The D4 gap (score: 75) is caused by an ID naming bug that is straightforward to fix. The D3 gap (score: 90) requires adding 4 PV walkthroughs, which are the lowest-weight addition.

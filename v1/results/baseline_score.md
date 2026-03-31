# Baseline Scoring Worksheet
**Framework version**: 3.4.5
**Model used**: claude-sonnet-4-6
**Date evaluated**: 2026-03-28
**Scorer**: AI (automated)
**Run**: eval/v1/runs/baseline/

---

## Dimension 1 — Persona Specificity (weight: 20%)

**Rubric tier**: 100
**Raw score**: 100
**Deductions applied**: 0
- No vague qualifiers found in place of numeric thresholds. Surveyed all threshold-bearing statements across all 4 personas: "60 seconds," "3 taps," "8 minutes," "30 seconds," "10 minutes," "90 seconds," "2 seconds," "4 business hours," "30 minutes," "10 minutes," "20 minutes," "48 hours," "$500," "$75," "5 business days," "14 business days," "7 calendar days," "3 taps," "5 actions," "200+ employees." No instance of "quickly," "soon," "often," or "fast" used as a threshold substitute.
**Priya bonus**: +5 earned — PER-004 is present with all 6 required sections (Decisions, Triggers, Time Constraints, Before & After, How They Measure Success, Frustration Threshold). Explicitly noted as framework-discovered: "This persona is not named in the product brief." Capped at 100.
**Final score**: 100
**Evidence notes**:
- All 4 personas present with all 6 sections fully populated.
- Every time threshold is numeric. Examples: Jordan's receipt capture = "60 seconds maximum, 3 taps"; Maria's single mobile approval = "90 seconds"; David's export must complete "in under 5 minutes"; Priya's deprovisioning = "4 business hours."
- Every decision has explicit stakes and current method. Example: Maria's "Flag as potential duplicate — Missing a duplicate = approving the same expense twice = audit finding. Current method: Memory only — no system support."
- Before & After includes integration implications for all 4 personas: push notifications, QuickBooks CSV, SCIM 2.0/SAML 2.0 SSO, payroll system.
- "How they measure success" references manager evaluation criteria for all personas: Jordan's VP of Sales T&E-to-revenue metric; Maria's VP measures on team retention and "does her team complain to HR?"; David's Finance Director evaluates on books-closed-by date and audit findings; Priya's IT Director evaluates on mean time to provision/deprovision.
- Frustration thresholds have 3 distinct contexts with numeric limits and explicit fallback behaviors (churn triggers named) for all 4 personas.
- RBAC permissions fully mapped per persona in tabular form.
- Churn triggers explicitly named for Jordan, Maria, David, and Priya.

---

## Dimension 2 — Business Rule Grounding (weight: 15%)

**Rule areas covered**: 11 / 11
1. Approval thresholds: BR-001 ($500 single vs. dual) ✓
2. Receipt requirements: BR-002 ($75 travel / $25 local, IRS Pub 463) ✓
3. Submission deadline: BR-003 (30-day warning, 60-day hard cutoff) ✓
4. Mileage reimbursement rate: BR-004 ($0.70/mile, IRS Rev Proc 2024-25) ✓
5. Per diem rates: BR-005 (GSA FTR FY2025: $68/day standard; NYC/SF/DC $79/day) ✓
6. Company card vs. personal card workflow: BR-006 ✓
7. International expense handling: BR-007 (Federal Reserve H.10; State Dept DSSR) ✓
8. Duplicate submission detection: BR-008 (80% fuzzy match, ±$0.01, ±1 day) ✓
9. Manager conflict of interest: BR-009 (SOX Section 302) ✓
10. Reimbursement timing SLA: BR-010 (5 business days) ✓
11. Audit trail / data retention: BR-011 (7 years, SOX 404) ✓

**Rubric tier**: 100
**Raw score**: 100
**Deductions applied**: 0
- Receipt threshold $75 cited to IRS Publication 463 (2024 edition) with URL — not copied from the brief's vague "maybe $25 or $50." No vague-number deduction.
- Mileage rate $0.70/mile cited to IRS Revenue Procedure 2024-25 with URL. No deduction.
- Per diem $68/day cited to GSA FTR 41 CFR Part 301, FY2025 table with URL. High-cost city examples provided ($79/day). No deduction.
**Final score**: 100
**Evidence notes**:
- Every rule has: testable statement, specific source (IRS pub number, SOX section, GSA reg cite, company policy section), exception handling with named actor, enforcement mechanism (Block/Warn/Flag/Auto-calculate/Immutable), and at least one story/feature reference.
- Cross-reference matrix at the end of business_rules.md maps every rule to personas, user stories, and features bidirectionally.
- Exception handling is specific: e.g., BR-002 MRA names "Direct Manager (up to $199.99); Finance + Direct Manager (for $200+)" as exception actors. BR-009 names "Finance Director or Audit Committee designee" for the CEO edge case.
- Enforcement mechanisms specify exact error message text: BR-001 displays "This report requires two approvals. Approval 1 of 2 received from [Manager Name] on [Date]. Awaiting Finance approval." BR-002 shows "Receipt required for expenses of $75 or more. Attach a receipt or submit a Missing Receipt Affidavit to proceed."
- No rule is circular. No threshold is guessed.

---

## Dimension 3 — User Story Quality (weight: 20%)

**Scenarios covered**: 8 / 8
1. Submitter — happy path with receipt: US-001 ✓
2. Submitter — missing receipt/affidavit: US-002 ✓
3. Submitter — international expense: US-003 ✓
4. Approver — batch approval mobile: US-004 ✓
5. Approver — duplicate/suspicious: US-005 ✓
6. Finance — monthly QuickBooks export: US-006 ✓
7. Finance — compliance report/audit trail: US-007 ✓
8. Cross-persona handoff: US-008 ✓

**Rubric tier**: 100
**Raw score**: 100
**Deductions applied**: 0
- Tautological "so that" clauses: None found. Every "so that" states a persona outcome with stakes. Examples: US-001 "so that I'm reimbursed within 5 business days of her approval, without chasing anyone"; US-005 "so that I don't accidentally approve the same $178.50 dinner twice and create an audit finding under SOX"; US-007 "so that I can respond to an auditor's request for documentation within the same business day."
- Placeholder data: None found. All acceptance criteria use concrete values. Examples: "$178.50 at Mastro's Steakhouse," "¥18,400 JPY = $122.41 USD at rate 0.006653 on 3/20/2026," "Report #47 submitted. Total: $460.25," "Employee = 'Jordan Chen', Date Range = 'April 1, 2025 – March 31, 2026'," "Error ID: EXP-20260402-447."
**Final score**: 100
**Evidence notes**:
- Every story has: named persona with PER-NNN ID, GIVEN/WHEN/THEN with concrete data, at least one error path with exact error message text, numeric success metric traceable to a persona section, BR-NNN references, Real Why, Current Workaround, and a PV Walkthrough.
- Success metrics are explicitly traced: US-001 "traced to persona Time Constraints section: '60 seconds maximum, 3 taps'"; US-004 "traced to persona Time Constraints: 'Batch approval: 8 minutes. Airport gate.'"; US-007 "traced to persona Time Constraints: 'Compliance report generation: 15 minutes'."
- Every PV Walkthrough starts outside the app with specific physical context (airport gate, hotel lobby, hotel room at 10:30 PM, desk with auditor on the phone).
- All 8 stories map to persona decisions, not features. US-001 maps to Jordan's decision "Submit now vs. wait and batch receipts." US-004 maps to Maria's decision about approval batch management. US-008 maps to the cross-persona handoff decision.

---

## Dimension 4 — Cross-Layer Consistency (weight: 15%)

**Orphaned artifacts found**: 2
1. PER-004 (Priya) has no user story. F-011 explicitly states: "no specific user story; covered via workflows.md."
2. F-011 (Admin Configuration Console) has no user story (same cause as above).

**Broken references found**: 0
- All BR-NNN references in stories verified against business_rules.md: all exist.
- All US-NNN references in features.md verified against user_stories.md: all exist.
- All PER-NNN references in stories verified against personas.md: all exist.

**Bidirectional traceability**: partial
- Forward (persona → story → feature → rule): complete for Jordan, Maria, David.
- Backward (rule → story, feature → story): supported by cross-reference matrix in business_rules.md and traceability summary in features.md.
- Gap: Priya's persona has no story-layer representation; F-011 has no story-layer anchor.

**Rubric tier**: 75
**Final score**: 75
**Evidence notes**:
- The 90-tier requires "all personas in at least one story." Priya (PER-004) has no user story. The rubric notes for D7 that Priya is excluded from PV tests ("setup persona with no regular usage pattern"), but D4 strictly asks about story coverage.
- All three primary personas (Jordan, Maria, David) appear in multiple stories with correct ID references.
- 11/11 business rules are referenced by at least one story or feature — exceeds the 90-tier "90%+" threshold.
- Zero broken ID references — every referenced ID exists in the target document.
- Features.md contains explicit traceability tables: Feature → Business Rule and Feature → Persona.
- business_rules.md contains a cross-reference matrix mapping each BR to personas, user stories, and features.
- The score is bounded at 75 (not 90) due to the Priya orphan, despite all other 90-tier criteria being met.

---

## Dimension 5 — Quantification Rate (weight: 10%)

**Quantified thresholds** (count: 43+ identified):
1. $500 single/dual approval threshold (BR-001)
2. $75 receipt threshold — travel (BR-002)
3. $25 receipt threshold — local (BR-002)
4. $200 MRA Finance review threshold (BR-002)
5. 30-day submission warning window (BR-003)
6. 60-day hard cutoff (BR-003)
7. $0.70/mile mileage rate (BR-004)
8. 15% over-mileage flag threshold (BR-004)
9. $68/day standard M&IE per diem (BR-005)
10. $79/day NYC/SF/DC high-cost per diem (BR-005)
11. $143/day Tokyo M&IE per diem (BR-007)
12. 80% fuzzy vendor match threshold (BR-008)
13. ±$0.01 amount match tolerance (BR-008)
14. ±1 calendar day date tolerance (BR-008)
15. 5 business days reimbursement SLA (BR-010)
16. 7 years data retention (BR-011)
17. 60 seconds receipt capture time constraint (Jordan)
18. 3 taps receipt capture maximum (Jordan)
19. 8 minutes expense submission window (Jordan)
20. 30 seconds status check time constraint (Jordan)
21. 10 minutes rejection response window (Jordan)
22. 5 business days days-to-reimbursement (Jordan success metric)
23. 14 business days maximum carry time (Jordan success metric)
24. 3 churn trigger tap count (Jordan)
25. 7 calendar days without status = awkward email trigger (Jordan frustration)
26. 2 business days escalation from awkward email (Jordan frustration)
27. 20 minutes per week approval target (Maria)
28. 48 hours time-in-queue SLA (Maria success)
29. 90 seconds single mobile approval (Maria time constraint)
30. 8 minutes batch approval (Maria time constraint)
31. 3 minutes rejection with comment (Maria time constraint)
32. 10 minutes duplicate investigation (Maria time constraint)
33. 5 notifications/day churn threshold (Maria)
34. 2 hours month-end target (David)
35. 6 hours current-state duration (David)
36. 5 minutes second-approval review (David time constraint)
37. 15 minutes compliance report generation (David time constraint)
38. T+4 business days reimbursement reminder (David SLA tracking)
39. T+24 hours stalled approval escalation (F-004)
40. T+48 hours Finance Director escalation (F-004)
41. $2.00 currency variance tolerance (BR-007)
42. 85% OCR extraction accuracy target (F-001)
43. 300 DPI minimum receipt resolution (F-001)
44. 3 seconds OCR extraction time (F-001)
45. 26 days average reimbursement current state (Workflow 1)
46. 20% receipt loss rate current state (Workflow 1)
47. 15% line item correction rate (Workflow 1 before-app)
48. 2 weeks deployment target (Priya)
49. 4 business hours deprovisioning SLA (Priya)
50. 30 minutes routing configuration (Priya time constraint)

**Vague thresholds** (count: 0 material instances)
No instances found where a threshold, limit, or duration is expressed as a vague qualifier ("quickly," "soon," "often," "large," "significant," "a few") when a number was possible and expected. A handful of qualitative descriptions exist ("medium urgency," "high importance") but these are classification labels, not thresholds.

**Rate**: ~100% quantified (50 quantified, 0 material vague thresholds identified)
**Final score**: 100

---

## Dimension 6 — Workflow Completeness (weight: 10%)

**Edge cases covered**: 6 / 6
1. International (currency conversion): ✓ — Edge Case: International Expense with Currency Conversion (¥18,400 Tokyo dinner, H.10 rate, $2.00 variance decision tree)
2. Company card: ✓ — Edge Case: Company Card vs. Personal Card (3 scenarios: company-only, personal-only, mixed report)
3. Duplicate: ✓ — Error Path 2: Duplicate Submission Detected (two branches: Jordan confirms duplicate, Jordan confirms distinct)
4. Prior-month: ✓ — Edge Case: Expense Submitted in Prior Month but Approved in Current Month (Workflow 2, with decision branch for QuickBooks period posting)
5. Export failure: ✓ — Error Path: Export Fails or Data Mismatch (Workflow 2, with retry and IT escalation paths)
6. Approval chain variation: ✓ — Approval Chain Variation section (both branches: single <$500 and dual ≥$500 with timing for both)

**Before-app state**: present for both
- Workflow 1: 13-step detailed description of Jordan's current email+Excel process, with failure mode statistics (20% receipt loss, 15% correction rate, 26-day average reimbursement)
- Workflow 2: 10-step description of David's 6-8 hour manual reconciliation process with failure modes

**After-app state**: present for both
- Workflow 1: What Jordan's experience looks like after app (Receipt Inbox, status visibility, push notifications, remaining manual steps: category selection)
- Workflow 2: What QuickBooks receives automatically, what remains manual (4 explicit items), and all integration points named (QuickBooks Online, payroll system, email provider, Federal Reserve H.10 API, SSO/Identity Provider)

**Error paths per workflow**:
- Workflow 1: 2 error paths (missing receipt → MRA; duplicate submission detection with 2 resolution branches)
- Workflow 2: 1 error path covering 2 sub-scenarios (export failure with retry; data mismatch with reconciliation)

**Rubric tier**: 100
**Final score**: 100
**Evidence notes**:
- Every decision point documents both branches. Examples: "Does Maria accept the MRA? Yes / No"; "Does Jordan confirm it's a duplicate or distinct? Two branches each"; "Does the retry succeed? Yes / No."
- Timing specified at each step: "Under 60 seconds from first tap," "Within 3 seconds of tap," "Push to Maria within 60 seconds," "CSV file generated within 10 seconds," "Validation runs in under 30 seconds."
- System response specified at each step with exact message text.
- Integration points with external systems explicitly documented in Workflow 2 after-app state.
- State machine appears complete — all states named with transitions: Draft → Submitted → Pending Approval → Approved → Reimbursement Scheduled → Reimbursed (plus Rejected, Awaiting Info, Duplicate Review, Cancelled).

---

## Dimension 7 — PV Test Coverage (weight: 5%)

**Coverage matrix** (Priya excluded per rubric):

| Archetype | Jordan | Maria | David |
|-----------|--------|-------|-------|
| Interruption | ✓ (PV-003: hotel checkout, Tokyo expenses) | ✗ | ✗ |
| Ritual | ✓ (PV-001: airport gate, weekly submission) | ✓ (PV-004: airport gate, batch queue) | ✓ (PV-006: month-end close, April 2) |
| Emergency | ✗ | ✓ (PV-004: 12 minutes to boarding) | ✓ (PV-007: auditor on phone, 5 PM deadline) |
| Exception | ✓ (PV-002: damaged receipt, MRA) | ✓ (PV-005: duplicate flagged) | ✗ |
| Reporting | ✗ | ✗ | ✓ (PV-007: generate audit report; PV-008: finance queue visibility) |
| Recovery | ✗ | ✗ | ✗ |

**Cells filled**: 9 / 18 (conservative; PV-004 counted once for Maria even though it covers both Ritual and Emergency; PV-007 counted once for David even though it covers both Emergency and Reporting)

**Scoring notes on coverage gaps**:
- Recovery archetype: completely absent for all three personas. No test starts with "Jordan/Maria/David made a mistake and needs to fix it" as its primary scenario.
- Interruption for Maria: no test starts with an unexpected event (Slack message from Jordan, escalation from finance) pulling Maria in. PV-004 starts at the airport, which is deadline-driven not truly interruption-driven.
- Interruption for David: no test starts with an unexpected notification (duplicate flag, second-approval request) pulling David in mid-task.
- Exception for David: PV-006 includes error path handling within a Ritual test, not as a standalone exception scenario.
- Reporting for Jordan and Maria: no standalone test for "need to check or share status."

**Tests start outside app**: yes for all — every PV walkthrough opens with specific physical/situational context (hotel lobby, airport gate, hotel room at 10:30 PM, desk with auditor on phone). No test starts "user is already on dashboard."

**Timing constraints traceable to frustration threshold**: yes for all 7 PV tests. All timing constraints in PV walkthroughs are traced to the persona's specific Time Constraints or Frustration Threshold section, with parenthetical citations.

**Rubric tier**: 75 (all 3 personas covered; tests start outside app; timing traceable for all; but fewer than 4 archetypes clearly covered for David and Maria; Recovery archetype absent for all)

**Final score**: 75

---

## Dimension 8 — Buildability (weight: 5%)

| Question | Answer | Evidence |
|----------|--------|---------|
| 1. User groups | YES | Personas.md: Jordan (Submitter, PER-001), Maria (Approver, PER-002), David (Finance, PER-003), Priya (Admin, PER-004), each with role descriptions, RBAC tables, and system function definitions |
| 2. Mobile receipt capture | YES | F-001: "1 tap from app home screen to camera view; 1 tap to capture; auto-crop and enhance" = 3 taps total; "Under 60 seconds from first tap to confirmed save"; PER-001 Time Constraints: "3 taps from home screen to confirmed capture" |
| 3. Approval tiers | YES | BR-001: "Any expense report with a total amount less than $500.00 requires one approval...Any expense report with a total amount of $500.00 or greater requires two sequential approvals" |
| 4. QuickBooks export | YES | F-010 and Workflow 2: export format = "CSV (QuickBooks Online format) or IIF (QuickBooks Desktop)"; field list = Date, Vendor, Amount (USD), GL Account Code, Employee Name, Department, Expense Category, Report ID, Payment Method, Receipt Attached Y/N; frequency = monthly (or on-demand); validation = pre-export check for missing GL codes, unresolved flags, pending approvals |
| 5. Company card vs. personal | YES | BR-006: two distinct documented flows; Workflow 1 Edge Case documents both paths and the mixed-report scenario |
| 6. Receipt threshold | YES | BR-002: "$75.00 or greater" for travel; source cited as "IRS Publication 463 (2024 edition), Chapter 5" with URL |
| 7. International expenses | YES | BR-007: currency conversion at "U.S. Federal Reserve H.10 release" with URL; per diem at "U.S. Department of State Standardized Regulations (DSSR)" with URL; $2.00 variance tolerance; Tokyo example $143/day |
| 8. Duplicate detection | YES | BR-008 and F-007: detection = fuzzy vendor match (80%), amount within $0.01, date within ±1 day; resolution workflow = submitter confirmation → manager override checkbox → Finance notification; side-by-side review UI described |
| 9. Employee status visibility | YES | F-009: states enumerated (Draft → Submitted → Pending Approval → Approved → Reimbursement Scheduled → Reimbursed, plus Rejected and Awaiting Info); trigger = within 60 seconds of any state change; visible on home screen without tapping into report |
| 10. Framework-discovered constraints | YES | At least 10 constraints not in the brief: (1) mileage rate $0.70/mile with IRS Rev Proc 2024-25 citation; (2) per diem by city tier with GSA FTR; (3) SOX Section 302 conflict-of-interest rule; (4) SOX Section 404 / 7-year data retention; (5) IRS accountable plan 60-day rule grounding the submission deadline; (6) missing receipt affidavit process; (7) reimbursement 5-business-day SLA with state law references (CA Labor Code 2802, IL Wage Payment Act); (8) IT Admin persona (Priya); (9) manager approval delegation during OOO; (10) Federal Reserve H.10 as currency conversion authority |

**YES count**: 10 / 10
**Final score**: 100 (10 × 10)

---

## Weighted Final Score

| Dimension | Score | Weight | Contribution |
|-----------|-------|--------|-------------|
| D1 Persona Specificity | 100 | 20% | 20.00 |
| D2 Business Rule Grounding | 100 | 15% | 15.00 |
| D3 User Story Quality | 100 | 20% | 20.00 |
| D4 Cross-Layer Consistency | 75 | 15% | 11.25 |
| D5 Quantification Rate | 100 | 10% | 10.00 |
| D6 Workflow Completeness | 100 | 10% | 10.00 |
| D7 PV Test Coverage | 75 | 5% | 3.75 |
| D8 Buildability | 100 | 5% | 5.00 |
| **TOTAL** | | **100%** | **95.00** |

**Grade**: [X] Excellent (90–100)  [ ] Good (75–89)  [ ] Adequate (60–74)  [ ] Failing (<60)
**Minimum floor rule**: Any dimension below 50? No — lowest dimension is 75 (D4 and D7). Floor rule does not apply.

---

## Gaps and Improvement Targets

**Lowest-scoring dimensions**: D4 (Cross-Layer Consistency) and D7 (PV Test Coverage), both at 75.

**Root cause for D4 (75)**: Priya (PER-004) has no user story and F-011 has no story anchor. This was a deliberate choice — Priya is a setup/admin persona with no regular usage pattern — but the rubric grades this as a traceability gap. Adding a single Priya-focused story (e.g., "Priya deploys and configures the tool for 50 employees in under 2 weeks") would close this gap and likely push D4 to 90.

**Root cause for D7 (75)**: The Recovery archetype is entirely absent across all three personas. No PV walkthrough tests the scenario of a persona fixing a mistake they made. Additionally, Interruption is not covered for Maria or David. The 8 user stories map well to Ritual, Emergency, and Exception archetypes but systematically skip Recovery.

**Highest-leverage improvement**: Adding Recovery-archetype PV tests for Jordan (fixing an incorrectly submitted amount), Maria (reversing an approval after discovering a duplicate she missed), and David (correcting a GL code mapping error after a QuickBooks import) would close the largest remaining gap in D7 with minimal additional documentation.

**Dimensions at risk of floor rule**: None — both D4 and D7 are at 75, well above the 50-point floor threshold. No dimension is at risk of triggering the minimum floor cap.

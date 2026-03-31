# Business Rules: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 2 (Business Rule Grounding). Every rule has a testable statement, a specific source, explicit exception handling, an enforcement mechanism, and at least one cross-reference. Compare generated business rules against this document when scoring.

---

## Overview

These rules govern how the expense reimbursement system must behave. They derive from IRS regulations, SOX compliance requirements, GSA per diem schedules, and company policy. Rules marked "Company Policy" represent configurable defaults — administrators can adjust them within the bounds of IRS and SOX constraints.

**Affected Entities**: Expense, ExpenseReport, Reimbursement, ApprovalAction, User, AuditLog

**Rule Owners**:
- IRS-sourced rules: Controller (David, PER-003)
- SOX-sourced rules: Controller (David, PER-003) + external auditor
- Company policy rules: Controller sets, Admin (Priya, PER-004) configures
- GSA-sourced rules: Controller (David, PER-003) updates annually

---

## Rule Index

| Rule ID | Short Name | Category | Weight |
|---------|------------|----------|--------|
| BR-001 | Single Approval Threshold | Approval | — |
| BR-002 | Dual Approval Threshold | Approval | — |
| BR-003 | Receipt Requirement Threshold | Documentation | — |
| BR-004 | Submission Deadline | Compliance | — |
| BR-005 | Mileage Reimbursement Rate | Calculation | — |
| BR-006 | Missing Receipt Affidavit | Documentation | — |
| BR-007 | Per Diem Rates | Calculation | — |
| BR-008 | Company Card vs. Personal Card | Workflow | — |
| BR-009 | Manager Conflict of Interest | Authorization | — |
| BR-010 | Duplicate Submission Detection | Fraud Prevention | — |
| BR-011 | International Expense Handling | Calculation | — |
| BR-012 | Reimbursement Timing SLA | Workflow | — |
| BR-013 | Expense Export Format | Integration | — |
| BR-014 | SOX Audit Trail Requirements | Compliance | — |
| BR-015 | Data Retention | Compliance | — |
| BR-016 | Expense Category Limits | Policy | — |
| BR-017 | Policy Violation Escalation | Compliance | — |

---

## BR-001: Single Approval Threshold

**Rule ID**: BR-001
**Status**: Active
**Version**: 1.0

**Rule Statement**: Any expense report with a total amount of $500.00 or less requires approval from the submitter's direct manager only and proceeds to reimbursement processing upon that approval.

**Source**: Company Policy (configurable by Controller). Default value of $500 is a common industry threshold for single-approver expense control. Source reference: COSO Internal Controls Framework, Principle 10 (Control Activities — segregation of duties below materiality threshold).

**Scope**: All expense reports submitted by employees with the Submitter role, for any expense category, where total report amount ≤ $500.00.

**Exception Handling**:
- Exception: If the submitter's direct manager is unavailable (PTO, system access issue) for more than 2 business days, the report escalates to the manager's manager automatically.
- Exception: If the submitter IS the direct manager (self-submission), rule BR-009 applies and the report routes to the manager's manager instead.
- Exception: Admin (PER-004) may configure a different single-approval threshold between $100 and $999. Changes are logged in audit trail and require David's confirmation (BR-014).

**Enforcement Mechanism**: System automatically routes newly submitted expense reports to the submitter's assigned approver. Routing is determined at submission time based on the user's `manager_id` in the user record. If `total_amount ≤ threshold_single_approval`, report enters `Pending Single Approval` state. System does not allow reimbursement processing from `Pending Single Approval` state.

**Referenced By**: US-EXPENSE-001, US-EXPENSE-004, FEAT-003

---

## BR-002: Dual Approval Threshold

**Rule ID**: BR-002
**Status**: Active
**Version**: 1.0

**Rule Statement**: Any expense report with a total amount greater than $500.00 requires approval from the submitter's direct manager AND the Controller (or designated Finance Reviewer). Both approvals must be recorded in the audit trail before reimbursement processing begins.

**Source**: Company Policy with SOX alignment. SOX Section 302 requires management certification that internal controls over financial reporting are effective. Dual approval for material expense amounts is a standard control. $500 single-approval cap / $2,000 Controller-required escalation are configurable defaults.

**Sub-rule BR-002a**: Expenses between $500.01 and $2,000.00 require manager approval first, then Finance Reviewer approval.
**Sub-rule BR-002b**: Expenses above $2,000.00 require manager approval first, then Controller approval (specifically the Controller role, not any Finance Reviewer).

**Exception Handling**:
- Exception: If the Controller is unavailable, expenses above $2,000 queue in `Awaiting Controller Approval` state and do not proceed to reimbursement. A daily alert is sent to the Controller and CFO after 2 business days.
- Exception: Admin may adjust the $500 and $2,000 thresholds. Changes take effect on reports submitted after the change; reports already in flight use the threshold at time of submission.

**Enforcement Mechanism**: When a manager approves a report that meets the dual-approval criteria, system transitions report to `Pending Finance Approval` state. Finance dashboard displays all reports in `Pending Finance Approval` state. Reimbursement processing is blocked until Finance approval is recorded.

**Referenced By**: US-EXPENSE-004, US-EXPENSE-006, FEAT-003

---

## BR-003: Receipt Requirement Threshold

**Rule ID**: BR-003
**Status**: Active
**Version**: 1.0

**Rule Statement**: Any individual line item with an amount of $25.00 or greater requires an attached receipt (photo, scan, or digital receipt) before the expense report can be submitted.

**Source**: IRS Publication 463 (Travel, Gift, and Car Expenses), Section "What Records to Keep" — requires adequate records for business expenses. IRS considers an adequate record to include a receipt showing amount, date, place, and business purpose for expenses of $75 or more. Company policy sets a more conservative threshold of $25.00 to reduce audit risk and establish a habit of receipt capture across all significant purchases.

**Note on IRS $75 threshold**: IRS Publication 463 establishes $75 as the minimum threshold for required receipts for travel expenses (not meals). Company policy at $25 is stricter than IRS minimum, which is acceptable and reduces audit exposure.

**Exception Handling**:
- Exception: Line items under $25.00 may be submitted without a receipt.
- Exception: If a receipt has been genuinely lost and the line item is $25.00 or greater, the submitter may attach a Missing Receipt Affidavit (see BR-006) in lieu of the receipt. Affidavit triggers a review flag visible to the approver.
- Exception: Per diem reimbursements (BR-007) do not require individual meal receipts — per diem rates are fixed regardless of actual spend.
- Exception: Mileage reimbursements (BR-005) require only a mileage log, not fuel receipts.

**Enforcement Mechanism**: System blocks submission of any expense report containing a line item ≥ $25.00 without an attached receipt or affidavit. Inline error message: "Receipt required for expenses of $25.00 or more. Attach a receipt or submit a missing receipt affidavit." Submit button remains disabled until all qualifying line items have attachments.

**Referenced By**: US-EXPENSE-001, US-EXPENSE-002, US-EXPENSE-003, FEAT-002

---

## BR-004: Submission Deadline

**Rule ID**: BR-004
**Status**: Active
**Version**: 1.0

**Rule Statement**: Expense reports must be submitted within 30 calendar days of the date of the earliest expense in the report. Reports submitted after 30 days from the earliest expense date will be flagged for Controller review before processing.

**Source**: IRS Revenue Ruling 2006-56 — establishes accountable plan rules. Under IRS accountable plan requirements (IRC §62(c)), employees must substantiate expenses and return any excess reimbursements within a reasonable time. The IRS safe harbor under Revenue Procedure 2006-41 defines "reasonable time" as 60 days. Company policy sets a 30-day deadline — within the IRS safe harbor — to maintain timely cash flow visibility and ensure expenses are captured in the correct accounting period.

**Exception Handling**:
- Exception: Reports submitted 31–60 days after the earliest expense date are flagged with a `Late Submission` warning and require Controller acknowledgment before reimbursement, but are not automatically rejected.
- Exception: Reports submitted more than 60 days after the earliest expense date are flagged for Finance review and may be denied at the Controller's discretion. If reimbursed, the amount may be treated as taxable wages per IRS guidance.
- Exception: Extended business travel (trips longer than 30 days) requires interim submissions every 30 days for expenses incurred during the trip.

**Enforcement Mechanism**: System calculates `days_since_earliest_expense` at submission time. If > 30 days, system adds a `Late Submission` flag to the report visible to approver and finance. System does not block submission but displays warning to submitter: "This report includes expenses from more than 30 days ago. Late submissions may require Controller approval and could affect reimbursement timing."

**Referenced By**: US-EXPENSE-001, US-EXPENSE-002, FEAT-002, FEAT-007

---

## BR-005: Mileage Reimbursement Rate

**Rule ID**: BR-005
**Status**: Active
**Version**: 2025.1 (updated annually)

**Rule Statement**: Personal vehicle mileage for business purposes is reimbursed at the IRS standard mileage rate in effect at the time of the trip. For 2025, the rate is $0.70 per mile (67 cents per mile through 2024, updated to 70 cents for 2025 per IRS Notice 2025-5). The total reimbursement is calculated as: `miles × IRS_rate = reimbursement_amount`.

**Source**: IRS Notice 2025-5 (published December 2024), which sets the standard mileage rate for business use of a personal vehicle at $0.70/mile for 2025. Rate is updated by IRS each calendar year, typically announced in December for the following year. Source document: IRS.gov/newsroom/irs-issues-standard-mileage-rates-for-2025.

**Exception Handling**:
- Exception: If an employee can demonstrate that actual vehicle costs (fuel, depreciation, maintenance) exceed the standard mileage rate calculation, they may submit actual cost documentation instead. Requires Controller (David) approval.
- Exception: Commuting miles (home to regular office) are not reimbursable under any method per IRS guidance.
- Exception: If the IRS updates the rate mid-year, expenses incurred before the update date use the old rate; expenses after use the new rate. The system must store which rate was in effect at the time of the trip.

**Enforcement Mechanism**: Mileage line items use a dedicated `mileage` entry type. Submitter enters: trip date, start location, end location, purpose, and odometer start/end (or total miles). System calculates reimbursement amount automatically using the IRS rate in effect on the trip date. Amount field is read-only for mileage entries (not manually entered). Admin can update the stored IRS rate each January.

**Referenced By**: US-EXPENSE-005 (implicit), FEAT-002, FEAT-012, FEAT-007

---

## BR-006: Missing Receipt Affidavit

**Rule ID**: BR-006
**Status**: Active
**Version**: 1.0

**Rule Statement**: When a receipt for a line item ≥ $25.00 has been genuinely lost or is unavailable, the submitter may submit a Missing Receipt Affidavit as a substitute. The affidavit must include: (1) date of purchase, (2) vendor name, (3) amount, (4) business purpose, and (5) a statement that the submitter certifies the expense was legitimate and incurred for business purposes. The completed affidavit is subject to the same approval chain as a receipt-backed expense.

**Source**: Company Policy, with legal basis in IRS Revenue Ruling 2006-56 (accountable plan substantiation). IRS allows reconstruction of expense records when original records are lost through reasonable and unforeseeable circumstances, provided the taxpayer can reconstruct the record from other credible evidence. The affidavit format provides the required substantiation fields.

**Limit**: No more than 3 affidavits per expense report and no more than 10 affidavits per employee per calendar year without Controller approval.

**Exception Handling**:
- Exception: Approvers may require additional documentation (e.g., bank statement showing the charge) when the affidavit amount is ≥ $100.
- Exception: If an employee submits more than 10 affidavits in a calendar year, subsequent affidavits require dual approval (manager + Controller) regardless of amount.
- Exception: Affidavit is not available for per diem line items (not applicable by design) or mileage line items (mileage log substitutes).

**Enforcement Mechanism**: In the submission flow, if a line item ≥ $25.00 has no receipt attached, the system offers a "Missing Receipt" option that opens the affidavit form. Submitter must check a certification checkbox ("I certify this expense was incurred for legitimate business purposes and the receipt is not available"). Affidavit submissions are tagged in the approver queue with a distinct visual indicator. System tracks affidavit count per employee per year and blocks submission if limit (10) is reached, displaying: "You have reached the maximum number of missing receipt affidavits for this year. Contact your manager or Finance to proceed."

**Referenced By**: US-EXPENSE-002, FEAT-002, FEAT-010, FEAT-007

---

## BR-007: Per Diem Rates

**Rule ID**: BR-007
**Status**: Active
**Version**: FY2025 (GSA rates effective October 1, 2024 through September 30, 2025)

**Rule Statement**: Employees on overnight business travel may elect to claim a per diem meal allowance in lieu of submitting individual meal receipts. Per diem rates are set by the U.S. General Services Administration (GSA) and vary by destination city tier. For FY2025:
- **Standard rate** (applies to all locations not listed separately): $68/day ($17 breakfast, $17 lunch, $34 dinner, as allocable)
- **Tier 1 cities** (e.g., New York City, San Francisco, Washington D.C., Chicago Loop, Boston, Los Angeles): $79–$92/day (exact rate varies by city — system uses GSA lookup table)
- **Non-CONUS travel**: U.S. State Department per diem rates apply for international destinations (BR-011)
- First and last day of travel: 75% of the applicable daily rate

**Source**: GSA Federal Travel Regulation (41 CFR Part 301), FY2025 per diem rates published at gsa.gov/travel/plan-book/per-diem-rates. Updated annually on October 1.

**Exception Handling**:
- Exception: An employee may choose to submit actual meal receipts instead of claiming per diem. The two methods cannot be mixed for the same day — must choose one method per travel day.
- Exception: Meals with clients or business guests are submitted as a separate `Business Meal` category with required attendee list, not as per diem.
- Exception: If the GSA updates rates mid-fiscal-year, expenses incurred on or after the effective date use the new rate.

**Enforcement Mechanism**: Per diem entries use a dedicated `per_diem` entry type. Submitter enters: travel start date, travel end date, and destination city. System looks up the applicable GSA rate for the destination and calculates the per diem total automatically. System applies 75% for first/last day automatically. Amount field is read-only. Admin can update the GSA rate table annually.

**Referenced By**: US-EXPENSE-003, FEAT-002, FEAT-009

---

## BR-008: Company Card vs. Personal Card Workflow Difference

**Rule ID**: BR-008
**Status**: Active
**Version**: 1.0

**Rule Statement**: Expenses paid with a corporate credit card follow a categorization-and-receipt workflow only — no reimbursement is issued. Expenses paid with a personal payment method (personal credit card, cash, debit card) follow the full reimbursement workflow including approval chain and payment processing.

**Sub-rule BR-008a (Company Card)**: Submitter must categorize the expense and attach a receipt if amount ≥ $25.00 (BR-003). Report enters approval chain for categorization confirmation, not for reimbursement authorization. Approved company card reports are exported to accounting software (BR-013) but do not generate a reimbursement transaction.

**Sub-rule BR-008b (Personal Card / Cash)**: Full reimbursement workflow applies. Approved report generates a reimbursement record with amount equal to the total approved expense. Payment is processed per BR-012.

**Source**: Company Policy. Separation of company card and personal card workflows is required to avoid double-reimbursement (paying the employee for an expense the company card already covered). This is a common internal control requirement under COSO Principle 10.

**Exception Handling**:
- Exception: If an employee inadvertently selects "personal card" for a company card expense, Finance (David) can reclassify the payment method before processing. Reclassification is logged in audit trail.
- Exception: If a company card is not accepted at a vendor (e.g., some international markets), the employee may pay personally and submit as a personal card expense even when they hold a company card.

**Enforcement Mechanism**: Every line item includes a required `payment_method` field with options: Personal Card, Cash, Company Card. Reports containing only Company Card line items enter a simplified approval flow and do not display a `Reimbursement Amount` field. System generates separate batch exports: one for reimbursements (personal card/cash) and one for company card categorization records.

**Referenced By**: US-EXPENSE-001, US-EXPENSE-003, FEAT-002, FEAT-006

---

## BR-009: Manager Conflict of Interest

**Rule ID**: BR-009
**Status**: Active
**Version**: 1.0

**Rule Statement**: A manager may not serve as the primary approver for their own expense reports. A manager may not serve as the primary approver for their direct manager's expense reports.

**Sub-rule BR-009a (Self-approval prohibited)**: When a user submits their own expense report, the system must not route to them as an approver. Report routes to their manager's manager instead.

**Sub-rule BR-009b (Upward approval prohibited)**: When a manager submits an expense report, and their configured approver is someone who reports to them (organizational inversion), the system detects the inversion and routes to the manager's manager or Controller.

**Source**: SOX Section 404 (internal control assessment) and COSO Principle 10. Self-approval of expense reports is a material weakness in internal controls and will generate an audit finding. Prohibition on approving the manager's expenses is a best-practice internal control to prevent pressure on subordinates.

**Exception Handling**:
- Exception: For the highest-level manager in the organization (typically the CEO), the Controller or CFO serves as the approver. Admin configures this top-level escalation path.
- Exception: If no valid approver can be identified due to organizational gaps, report enters `Approval Routing Error` state and alerts are sent to Admin and Controller simultaneously.

**Enforcement Mechanism**: At submission time, system evaluates the submitter's `manager_id` chain against the configured approval routing. If the designated approver is the submitter themselves (or is below the submitter in the org hierarchy), the system overrides the routing and uses the next-level approver. System logs the routing override and the reason. Approver UI does not show expenses from direct reports who are senior to the approver.

**Referenced By**: FEAT-003, FEAT-007

---

## BR-010: Duplicate Submission Detection

**Rule ID**: BR-010
**Status**: Active
**Version**: 1.0

**Rule Statement**: The system must flag any expense line item as a probable duplicate if it matches an existing approved or pending expense line item from the same submitter with: (a) same vendor name OR similar vendor name (fuzzy match ≥ 80% similarity), AND (b) same amount within ±5%, AND (c) expense date within 7 calendar days of the prior submission.

**Probability levels**:
- **High Confidence Duplicate**: Same vendor (exact), same amount (exact), same date (±1 day) → system flags for mandatory Finance review before approval
- **Probable Duplicate**: Fuzzy match + similar amount + within 7 days → system flags as warning visible to approver
- **Low Confidence Duplicate**: Any two of the three criteria → system notes in approver view but does not flag

**Source**: Company Policy and fraud prevention best practice. Duplicate expense submissions are a common form of employee fraud (source: ACFE 2024 Report to the Nations — expense reimbursement fraud accounts for 11% of occupational fraud cases with a median loss of $26,000). This rule implements an automated control to reduce fraud risk.

**Exception Handling**:
- Exception: Legitimate duplicate-appearing expenses (e.g., two coffee meetings at the same café in one week) may proceed with an explanation note entered by the submitter. Note is visible to approver and stored in audit trail.
- Exception: Approver may override a High Confidence Duplicate flag with a written justification. Override is flagged for Finance review regardless of amount.

**Enforcement Mechanism**: Duplicate check runs at submission time and again at approval time. High Confidence Duplicates block the approval action: the approver sees a modal explaining the duplication and must either reject the expense or enter a written override justification. Probable Duplicates show a yellow warning badge on the expense item in the approver queue. All duplicate flags and override actions are logged in the audit trail.

**Referenced By**: US-EXPENSE-005, FEAT-004, FEAT-003

---

## BR-011: International Expense Handling

**Rule ID**: BR-011
**Status**: Active
**Version**: 1.0

**Rule Statement**: Expenses incurred in foreign currencies must be submitted in the original foreign currency amount with the exchange rate in effect on the date of purchase. The system displays the USD equivalent using the documented exchange rate. Reimbursement is issued in USD at the documented exchange rate, not at the rate on the reimbursement date.

**Sub-rule BR-011a (Exchange Rate Source)**: The exchange rate used must be one of: (1) the rate shown on the credit card statement for that transaction, (2) the official rate published by the U.S. Federal Reserve (H.10 statistical release) for the purchase date, or (3) the IRS yearly average exchange rate (for international trips where transaction-level rates are unavailable). Source must be documented.

**Sub-rule BR-011b (International Per Diem)**: For international travel, per diem rates are determined by the U.S. State Department Foreign Per Diem Rates (not GSA rates). Rates vary by country and city. Current rates: available at state.gov/ofm/per_diem.

**Sub-rule BR-011c (International Receipt Threshold)**: Receipt requirement threshold (BR-003) of $25 USD equivalent applies to international expenses. Amount is converted to USD at the documented rate to determine whether a receipt is required.

**Source**: IRS Publication 516 (U.S. Government Civilian Employees Stationed Abroad), IRS Publication 463 (international travel provisions), and U.S. State Department Foreign Per Diem Rates. Exchange rate source for IRS purposes: IRS.gov/individuals/international-taxpayers/yearly-average-currency-exchange-rates.

**Exception Handling**:
- Exception: If credit card statement is unavailable and the IRS yearly average rate is used, a note must be added explaining why the transaction-level rate is unavailable.
- Exception: International expenses incurred in countries under OFAC sanctions require Controller and Legal approval before reimbursement.

**Enforcement Mechanism**: International expense line items include required fields: foreign currency (dropdown, ISO 4217 codes), foreign amount, exchange rate source (dropdown: Card Statement / Federal Reserve / IRS Average), and exchange rate value (numeric). System calculates USD equivalent as `foreign_amount × exchange_rate` and displays both values. Export to QuickBooks (BR-013) uses USD equivalent only.

**Referenced By**: US-EXPENSE-003, FEAT-002, FEAT-009, FEAT-006

---

## BR-012: Reimbursement Timing SLA

**Rule ID**: BR-012
**Status**: Active
**Version**: 1.0

**Rule Statement**: Upon final approval (manager approval for single-approval reports; Finance/Controller approval for dual-approval reports), a reimbursement record is created and must be processed within 5 business days. The employee must receive payment — either via direct deposit to their bank account or via inclusion in the next payroll run — within 5 business days of final approval.

**Source**: Company Policy. While no federal law mandates a specific expense reimbursement timeline (California Labor Code §2802 requires "prompt" reimbursement; other states have similar provisions with varying specificity), 5 business days is the company-adopted standard designed to eliminate the 3–4 week delays described in the founding brief and meet the standard of "prompt" reimbursement under California law.

**SLA measurement**: Clock starts when the final approver's approval action is recorded in the system. Clock stops when payment is confirmed (ACH settlement date or payroll run date). Finance is responsible for meeting the SLA. System tracks SLA status for every reimbursement record.

**Exception Handling**:
- Exception: If the reimbursement cannot be processed within 5 business days due to payroll schedule constraints, Finance must notify the employee with a specific expected payment date.
- Exception: Reimbursements for employees in their first 30 days of employment may take up to 10 business days due to bank account verification requirements.
- Exception: If an expense is under Finance review for a policy violation (BR-017), the SLA clock is paused until review is complete.

**Enforcement Mechanism**: System creates a `Reimbursement` record upon final approval with `sla_due_date = approval_date + 5 business days`. Finance dashboard shows all reimbursements approaching SLA (within 1 business day) and all SLA breaches in red. System sends email alert to David (PER-003) when an SLA is at risk (1 business day before due date) and when an SLA is breached.

**Referenced By**: US-EXPENSE-001, US-EXPENSE-007, FEAT-005, FEAT-008

---

## BR-013: Expense Export Format

**Rule ID**: BR-013
**Status**: Active
**Version**: 1.0

**Rule Statement**: The system must produce a monthly export of all approved expenses in a format compatible with QuickBooks Online. The export must include, at minimum: (1) transaction date, (2) vendor name, (3) expense category mapped to a QuickBooks account code, (4) amount in USD, (5) employee name, (6) expense report ID (for audit trail), (7) payment method (personal card/cash vs. company card), (8) approval timestamp and approver name, and (9) any applicable notes or policy flags.

**Export types**:
- **Reimbursement export**: Personal card and cash expenses only — becomes the basis for reimbursement payments
- **Company card categorization export**: Company card expenses only — for posting to the corporate card liability account
- **Full audit export**: All expenses, all fields, including attachments as a ZIP archive

**Source**: QuickBooks Online import requirements (QuickBooks Desktop also supported via CSV with IIF format). Internal requirement from David (PER-003) for zero-manual-entry month-end close.

**Exception Handling**:
- Exception: If an expense's category does not map to a QuickBooks account code (new category not yet configured), the export flags the line item as `UNMAPPED — requires manual classification`. Export proceeds; Finance manually assigns the account code in QuickBooks.
- Exception: Export may be run at any time (not only month-end) for partial-month reporting.

**Enforcement Mechanism**: Export configuration screen (Finance role only) allows David to: (1) map expense categories to QuickBooks account codes (one-time setup, persisted), (2) filter by date range and status, (3) preview the export before generating the file, and (4) download the file in QuickBooks Online format (CSV with specific column headers) or IIF (QuickBooks Desktop). System validates that all included expenses have final approval before including in the export.

**Referenced By**: US-EXPENSE-006, FEAT-006

---

## BR-014: SOX Audit Trail Requirements

**Rule ID**: BR-014
**Status**: Active
**Version**: 1.0

**Rule Statement**: The system must maintain an immutable, timestamped audit log for every state change on every expense record and every administrative action. The audit log must record: (1) action performed, (2) actor (user ID + name), (3) timestamp (UTC + local time), (4) previous state, (5) new state, (6) any data changes (field name, old value, new value), and (7) IP address of the actor. The log must be read-only to all users including system administrators. Log entries may not be deleted or modified.

**Source**: Sarbanes-Oxley Act Section 404 (Management Assessment of Internal Controls) and Section 802 (Criminal Penalties for Altering Documents). SOX requires companies to maintain records related to financial reporting for 5 years (civil) and 7 years (criminal). The audit trail is a key control required for external auditor review of the expense reimbursement process.

**Coverage**: Every event that affects the expense lifecycle must be logged, including but not limited to: submission, approval, rejection, escalation, category change, amount dispute, affidavit submission, export inclusion, and all administrative configuration changes (threshold updates, user role changes, routing rule changes).

**Exception Handling**:
- There are no exceptions to this rule. All events must be logged. The system architecture must make it technically impossible to perform an expense-related action without creating an audit log entry.

**Enforcement Mechanism**: Audit trail is written synchronously as part of every state-change transaction. If the audit log write fails, the state change is rolled back and an error is returned to the user. The audit log is stored in an append-only database table with no DELETE or UPDATE permissions granted to any application-level database user. Admin (Priya) can read the audit log but cannot write to it. Export to PDF or CSV available to Finance and Admin roles (read-only).

**Referenced By**: FEAT-007, all other features implicitly

---

## BR-015: Data Retention

**Rule ID**: BR-015
**Status**: Active
**Version**: 1.0

**Rule Statement**: All expense records, receipts, attachments, audit logs, and approval records must be retained for a minimum of 7 years from the date of the expense. Records may not be permanently deleted within the retention period. Records older than 7 years may be archived to cold storage or permanently deleted.

**Source**: IRS Revenue Procedure 98-25 (electronic records retention) and SOX Section 802 (7-year retention for records related to financial statements). California Business & Professions Code §17538.5 requires retention of certain financial records for 3 years (California operations). Company policy adopts the most conservative applicable standard: 7 years.

**Exception Handling**:
- Exception: An employee may request deletion of their personal data under GDPR or CCPA. For expense records, the company may retain the financial record with the employee identifier anonymized, but retains the right to maintain sufficient detail for audit purposes. Legal review required for any GDPR/CCPA deletion request touching financial records.
- Exception: If an expense is under active litigation or regulatory investigation, the retention period extends until the matter is resolved regardless of the 7-year standard (litigation hold).

**Enforcement Mechanism**: System has no delete functionality for expense records or audit logs. Records may be `archived` (moved to read-only cold storage after 7 years, no longer displayed in active UI) but not deleted. Archive is also append-only. Admin deactivation of a user account does not delete or modify their expense records. System displays a warning if any bulk action would touch records within the 7-year retention window.

**Referenced By**: FEAT-007

---

## BR-016: Expense Category Limits

**Rule ID**: BR-016
**Status**: Active
**Version**: 1.0

**Rule Statement**: The following per-occurrence limits apply to specific expense categories. Expenses exceeding these limits require Finance review regardless of total report amount:

| Category | Per-Occurrence Limit | Basis |
|----------|---------------------|-------|
| Business Meals (employee only) | $75/person | IRS meals deductibility threshold; above $75 triggers receipts and attendee list |
| Business Meals (with clients) | $150/person | Company policy |
| Gifts to clients | $25/recipient | IRS §274(b) — $25 limit for business gifts deductibility |
| Hotel accommodations | $350/night (U.S.) | GSA lodging per diem rates (varies by city) |
| Transportation (single trip) | $150 | Company policy |
| Conference registration | $1,500 | Company policy |
| Electronics / equipment | $0 (requires PO process instead) | Company policy — all electronics purchased through procurement |

**Source**: IRS Publication 463 (meals, gifts, entertainment), GSA lodging per diem rates, and company policy. Category limits are configurable by Admin within Finance-approved ranges.

**Exception Handling**:
- Exception: Expenses exceeding category limits require Controller approval (Finance review queue) with a written justification from the submitter.
- Exception: International travel has different hotel per diem limits (State Department rates per BR-011).
- Exception: Category limits may be exceeded during conferences (multi-day events) if the daily average stays within limits.

**Enforcement Mechanism**: System flags line items that exceed category limits with an orange warning badge. Approval queue shows the flag prominently. Expenses flagged under this rule require the approver to either reject or add a written explanation before approving. Finance sees all category-limit-exceeded approvals in a dedicated view.

**Referenced By**: US-EXPENSE-001, US-EXPENSE-004, FEAT-002, FEAT-007

---

## BR-017: Policy Violation Escalation

**Rule ID**: BR-017
**Status**: Active
**Version**: 1.0

**Rule Statement**: When Finance (Controller role) identifies an expense as a policy violation, the following escalation path applies: (1) Finance marks the expense as a policy violation with a reason code; (2) the submitter is notified by email and in-app notification; (3) the expense is held from reimbursement processing; (4) the submitter has 5 business days to respond (resubmit with correction or provide justification); (5) if no response in 5 days, the expense is denied and the SLA clock (BR-012) is reset to zero. All policy violation actions are logged (BR-014).

**Reason codes**:
- POL-001: Receipt missing or insufficient (BR-003)
- POL-002: Submission after deadline (BR-004)
- POL-003: Category limit exceeded without justification (BR-016)
- POL-004: Suspected duplicate (BR-010)
- POL-005: Personal expense misclassified as business expense
- POL-006: Company card expense submitted for reimbursement (BR-008)
- POL-007: International expense — missing exchange rate documentation (BR-011)

**Source**: Company Policy. The escalation structure ensures employees have an opportunity to correct errors before denial, which reduces disputes while maintaining policy integrity.

**Exception Handling**:
- Exception: If a pattern of violations (3 or more in 12 months) is detected for a single employee, Finance may notify HR. HR notification is optional and configurable per company size.
- Exception: Intentional fraud (confirmed duplicate after investigation) bypasses the 5-day cure window and proceeds directly to denial with HR notification.

**Enforcement Mechanism**: Finance dashboard includes a "Mark as Policy Violation" action on any expense at any stage (pending, approved, or even post-reimbursement for audit findings). Selecting this action requires a reason code selection and an optional free-text explanation. System sends notification to submitter, manager, and HR (if configured) upon marking. Reimbursement is blocked or reversed (if already processed) pending resolution.

**Referenced By**: US-EXPENSE-002, US-EXPENSE-005, FEAT-004, FEAT-007

---

## Rule Cross-Reference Matrix

| Rule | Persona | Stories | Features |
|------|---------|---------|---------|
| BR-001 | PER-001, PER-002 | US-EXPENSE-001, US-EXPENSE-004 | FEAT-003 |
| BR-002 | PER-002, PER-003 | US-EXPENSE-004, US-EXPENSE-006 | FEAT-003 |
| BR-003 | PER-001 | US-EXPENSE-001, US-EXPENSE-002, US-EXPENSE-003 | FEAT-002 |
| BR-004 | PER-001 | US-EXPENSE-001, US-EXPENSE-002 | FEAT-002, FEAT-007 |
| BR-005 | PER-001 | US-EXPENSE-005 | FEAT-002, FEAT-012 |
| BR-006 | PER-001, PER-002 | US-EXPENSE-002 | FEAT-002, FEAT-010 |
| BR-007 | PER-001 | US-EXPENSE-003 | FEAT-002, FEAT-009 |
| BR-008 | PER-001, PER-003 | US-EXPENSE-001, US-EXPENSE-003 | FEAT-002, FEAT-006 |
| BR-009 | PER-002 | US-EXPENSE-004 | FEAT-003 |
| BR-010 | PER-002, PER-003 | US-EXPENSE-005 | FEAT-004, FEAT-003 |
| BR-011 | PER-001, PER-003 | US-EXPENSE-003 | FEAT-002, FEAT-009 |
| BR-012 | PER-001, PER-003 | US-EXPENSE-001, US-EXPENSE-007 | FEAT-005, FEAT-008 |
| BR-013 | PER-003 | US-EXPENSE-006 | FEAT-006 |
| BR-014 | PER-003, PER-004 | US-EXPENSE-006, US-EXPENSE-007 | FEAT-007 |
| BR-015 | PER-003, PER-004 | US-EXPENSE-007 | FEAT-007 |
| BR-016 | PER-001, PER-002 | US-EXPENSE-001, US-EXPENSE-004 | FEAT-002, FEAT-007 |
| BR-017 | PER-001, PER-003 | US-EXPENSE-002, US-EXPENSE-005 | FEAT-004, FEAT-007 |

---

## Exception Override Register

| Rule | Can Override? | Who Can Override | Override Documentation Required | Audit Required |
|------|---------------|------------------|--------------------------------|----------------|
| BR-001 | Yes (threshold) | Admin (Priya) with Finance sign-off | Written confirmation from David | Yes — BR-014 |
| BR-002 | Yes (thresholds) | Admin (Priya) with Finance sign-off | Written confirmation from David | Yes — BR-014 |
| BR-003 | No (IRS-sourced) | N/A — affidavit process (BR-006) applies | Affidavit required | Yes — BR-014 |
| BR-004 | Yes (per-case) | Controller (David) | Written justification in system | Yes — BR-014 |
| BR-005 | Yes (actual cost) | Controller (David) | Actual cost documentation | Yes — BR-014 |
| BR-006 | No | N/A — affidavit is the exception mechanism | — | Yes — BR-014 |
| BR-007 | Yes (actual receipts) | Per-employee election | Election recorded at trip level | Yes — BR-014 |
| BR-008 | Yes (reclassification) | Finance (David) | Logged at reclassification | Yes — BR-014 |
| BR-009 | No | Cannot override self-approval prohibition | — | Yes — BR-014 |
| BR-010 | Yes (with justification) | Approver (for warnings); Controller (for blocks) | Written justification required | Yes — BR-014 |
| BR-011 | No (IRS-sourced) | N/A | — | Yes — BR-014 |
| BR-012 | Yes (notification required) | Finance (David) | Notification to employee required | Yes — BR-014 |
| BR-013 | Yes (partial export) | Finance (David) | — | Yes — BR-014 |
| BR-014 | No | Cannot disable audit trail | — | N/A (is the audit) |
| BR-015 | Legal override only | Legal counsel | Litigation hold or GDPR order | Yes — BR-014 |
| BR-016 | Yes (with justification) | Controller (David) | Written justification | Yes — BR-014 |
| BR-017 | Yes (close with no action) | Controller (David) | Reason required | Yes — BR-014 |

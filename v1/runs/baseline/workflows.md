# Workflows: Expense Reimbursement Tool

> **Purpose**: Document the two primary workflows with before-app state, step-by-step happy paths, error paths, edge cases, and after-app state. Every decision point documents both branches. Every state has an actor and a system response.

---

## Workflow 1: Expense Submission and Reimbursement

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Jordan incurs a business expense and needs to be reimbursed, OR uses a company card and needs to categorize the expense |
| **End State** | Personal card: Jordan's bank account credited and expense marked "Reimbursed." Company card: expense marked "Categorized & Filed." |
| **Frequency** | 2–4 times per month per submitter; ~80 submissions/month across 50-employee company |
| **Duration** | Happy path (personal card, under $500): 5 minutes submission + 1 business day approval + 5 business days reimbursement = ~7 business days total. Current state: 3–6 weeks. |
| **Business Value** | Employees are paid back within a predictable window; company maintains an accurate, auditable expense record |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jordan | Submits expenses, responds to approver questions | PER-001 |
| Maria | Approves or rejects expense reports, first leg of dual approval | PER-002 |
| David | Second approval ($500+), final reimbursement processing | PER-003 |
| System | Routes reports, enforces policy rules, sends notifications, tracks SLA | — |

---

### Before-App State (What Jordan Does Today)

1. Jordan incurs an expense at a restaurant (e.g., $178.50 at Mastro's Steakhouse for a client dinner).
2. He takes a photo of the receipt with his iPhone camera app and emails it to himself (subject: "EXPENSE — Mastro's 3/14").
3. Over the next 3–7 days, he accumulates more receipts in the same way — some emailed, some just photos in his camera roll, some paper receipts in his jacket pocket.
4. At some point before the end of the month (often after 2–3 weeks), Jordan finds time to compile. He downloads all the JPEG attachments from his email, gathers any paper receipts he hasn't lost, and opens the company's Excel expense form.
5. He manually fills in each line item: date, vendor, amount, category (guessing at the right category names), business purpose.
6. He calculates the subtotal manually. He attaches the JPEG images as separate files.
7. He emails the completed Excel file and all JPEG attachments to Maria with subject: "Expense Report — week of [date]."
8. Jordan receives no confirmation. He does not know if Maria received the email.
9. Maria processes approvals from her email inbox when she gets around to it — typically 2–5 days later. She replies "Approved" and forwards the email to finance@company.com.
10. David receives the forward, manually enters each line item into his QuickBooks import spreadsheet, and processes at month-end.
11. Jordan finds out the reimbursement was processed when the money appears in his paycheck — no notification, no breakdown of what was included.
12. **Total elapsed time**: 18–42 days. Average: 26 days. SLA: undefined.
13. **Failure modes**: ~20% of receipts are lost before submission. ~15% of reports come back from finance with category corrections, adding 5–10 days. ~10% of reports sit in Maria's email for over 7 days unprocessed.

---

### Happy Path: Personal Card Expense Under $500

**Step 1 — Receipt capture at venue**
- **Actor**: Jordan
- **Action**: Opens expense app, taps camera icon (tap 1), photographs receipt (tap 2), taps Confirm (tap 3)
- **System response**: OCR extracts: Vendor = "Mastro's Steakhouse", Amount = $178.50, Date = today's date, Currency = USD. Receipt saved to Receipt Inbox. System shows: "Receipt saved. Add to an expense report?"
- **Timing**: Under 60 seconds from first tap to confirmed save (BR-002: receipt required for $178.50 ≥ $75)
- **State**: Receipt in Receipt Inbox; not yet attached to an expense report

**Step 2 — Create expense report**
- **Actor**: Jordan
- **Action**: After accumulating 3 receipts from the trip, opens "New Expense Report" from the home screen. Adds all 3 receipts from the Receipt Inbox. Reviews OCR-extracted fields, corrects any errors.
- **System response**: For each line item, system checks: (a) expense date vs. current date — all within 7 days, no BR-003 warning; (b) amount vs. $75 threshold — $178.50 triggers receipt-required check; receipt is already attached, requirement met; (c) payment method (Jordan selects "Personal Card" for all 3)
- **Timing**: Under 8 minutes for a 3-item report on mobile
- **State**: Report in Draft status; not yet submitted

**Step 3 — Review and submit**
- **Actor**: Jordan
- **Action**: Reviews the summary screen. Sees: line items, categories, subtotal ($460.25 reimbursable), "No policy flags." Taps Submit.
- **System response**: System runs final pre-submission validation. All checks pass. System records submission timestamp and transitions report to "Submitted" status. System sends push notification to Maria: "Jordan Chen has submitted Expense Report #47 ($460.25) for your approval." System sends confirmation to Jordan: "Expense report #47 submitted. Total: $460.25. Maria Rodriguez has been notified and will review within 48 hours."
- **Timing**: Confirmation within 3 seconds of tap; push to Maria within 60 seconds
- **State**: Report status = "Pending Approval — Maria Rodriguez"

**Step 4 — Manager approval**
- **Actor**: Maria
- **Action**: Receives push notification. Opens approval queue. Sees Report #47: Jordan Chen, $460.25, 3 items, all receipts attached, no flags. Taps Approve.
- **System response**: System records approval: "Approved by Maria Rodriguez at [UTC timestamp]." Report status transitions to "Approved." Jordan receives push notification within 60 seconds: "Expense Report #47 approved by Maria Rodriguez. Reimbursement of $460.25 expected by [date, 5 business days from now]." David sees the expense in his Finance dashboard as "Approved — pending reimbursement."
- **Timing**: Approval action under 90 seconds on mobile; Jordan notification within 60 seconds of approval
- **State**: Report status = "Approved"; Reimbursement SLA clock starts (BR-010: 5 business days)

**Decision point: Is this report ≥$500?**
- **Under $500** (Report #47 = $460.25): Manager approval is final → proceed to Step 5
- **At or above $500**: Manager approval is Approval 1 of 2 → report routes to David's dual-approval queue → see "Approval Chain Variation" below

**Step 5 — Reimbursement processing**
- **Actor**: David
- **Action**: On next payroll run (or ACH processing day within 5 business days), David marks Report #47 as reimbursed with payroll reference ID.
- **System response**: Report status transitions to "Reimbursed." Jordan receives push notification: "Expense Report #47 has been reimbursed: $460.25 credited to your payroll on [date]. Payroll reference: REF-2026-0327-447." Audit log records: "Reimbursement marked by David Kim at [UTC timestamp]. Reference: REF-2026-0327-447."
- **Timing**: Within 5 business days of Maria's approval (BR-010)
- **State**: Report status = "Reimbursed" (terminal state for personal card expense)

---

### Approval Chain Variation: Single vs. Dual Approval

**Single approval (report total < $500)**
- Report submits → routes to direct manager only → manager approves → Finance notified → reimbursement processed
- Approval count: 1
- Typical elapsed time: same day to 2 business days

**Dual approval (report total ≥ $500)**
- Report submits → routes to direct manager (Approval 1 of 2) → manager approves → system automatically routes to Finance (David) (Approval 2 of 2) → David approves → reimbursement processed
- Approval count: 2 (sequential, not parallel)
- Typical elapsed time: 2–4 business days for both approvals
- After manager approves (Approval 1): system shows Jordan: "Approval 1 of 2 received from Maria Rodriguez on [date]. Awaiting Finance approval."
- After David approves (Approval 2): system shows Jordan: "Final approval received. Reimbursement of $847.50 expected by [date]."
- If David does not act within 24 hours: system sends automated reminder to David
- If David does not act within 48 hours: system escalates to Finance Director

---

### Error Path 1: Missing Receipt

**Trigger**: Jordan attempts to submit a $124.00 expense for The Capital Grille, Dallas. The receipt was damaged. No attachment.

**Step 1 — Submission attempt blocked**
- **Actor**: Jordan
- **Action**: Tries to submit expense report with the $124.00 line item and no receipt attached
- **System response**: Submit button is disabled. System shows inline warning: "Receipt required for expenses of $75 or more. Attach a receipt or submit a Missing Receipt Affidavit to proceed." (BR-002 enforcement)
- **State**: Report in Draft; submission blocked

**Step 2 — Jordan chooses the affidavit path**
- **Actor**: Jordan
- **Action**: Taps "Submit a Missing Receipt Affidavit"
- **System response**: MRA form opens with pre-filled fields (vendor, amount, date from the line item). Jordan completes the form: Reason = "Receipt damaged by rain. Contacted vendor for re-issue; no response."
- **Timing**: Under 3 minutes to complete MRA form on mobile

**Step 3 — MRA attached; submission unblocked**
- **Actor**: Jordan
- **Action**: Submits the MRA form
- **System response**: MRA is permanently attached to the line item. Line item shows "MRA Filed" badge. The $124.00 line item is now submittable. Jordan submits the full report.
- **State**: Report submitted with MRA; status = "Pending Approval"

**Step 4 — Manager approval with MRA acknowledgment**
- **Actor**: Maria
- **Action**: Opens the report in her approval queue; sees the "MRA Filed" badge; reviews the affidavit
- **System response**: System shows an explicit acknowledgment checkbox: "I confirm this Missing Receipt Affidavit is sufficient documentation for this expense." The standard Approve button is disabled until this checkbox is checked.
- **Decision point**: Does Maria accept the MRA?
  - **Yes**: Maria checks the box and taps Approve → report proceeds normally → Jordan notified
  - **No**: Maria taps Reject and enters a reason: "Please request an itemized receipt from The Capital Grille. Contact [manager's assistant] for help." → Jordan notified immediately → Jordan must resolve before resubmitting

**Step 5 — Normal approval and reimbursement**
- If Maria accepts the MRA, the report proceeds to reimbursement exactly as the happy path.
- **State**: Reimbursed (if accepted); Draft (if rejected and Jordan corrects it)

---

### Error Path 2: Duplicate Submission Detected

**Trigger**: Jordan submits Report #51 containing a $178.50 Mastro's Steakhouse charge from 3/14. Report #47 (already approved) also contained a $178.50 Mastro's Steakhouse charge from 3/14. BR-008 duplicate detection fires.

**Step 1 — Duplicate detection at submission**
- **Actor**: System
- **Action**: System evaluates Report #51 at submission time. Fuzzy vendor match: "Mastro's Steakhouse" vs. "Mastro's Steakhouse" = 100% match (exceeds 80% threshold). Amount: $178.50 = $178.50 (within $0.01). Date: 3/14 = 3/14 (within ±1 day). Duplicate flag fires.
- **System response**: Report #51 enters "Duplicate Review" status. System notifies Jordan: "Potential duplicate detected: Your expense for $178.50 at Mastro's Steakhouse (3/14) appears in both Report #47 and Report #51. Please confirm these are distinct expenses or withdraw one." System notifies Maria: "Expense report #51 from Jordan Chen is on hold pending duplicate review. Jordan has been notified."
- **State**: Report #51 = "Duplicate Review" (not in Maria's approval queue); Report #47 = unchanged (already approved)

**Step 2A — Jordan confirms it is a duplicate**
- **Actor**: Jordan
- **Action**: Jordan reviews both and confirms: "Yes, this is a duplicate. Withdrawing Report #51."
- **System response**: Report #51 is cancelled. Jordan sees: "Report #51 cancelled." Report #47 remains approved. Maria receives notification: "Duplicate resolved: Jordan Chen withdrew Report #51. No action required."
- **State**: Report #51 = Cancelled (terminal); Report #47 = Approved

**Step 2B — Jordan confirms they are distinct expenses**
- **Actor**: Jordan
- **Action**: Jordan provides explanation (minimum 30 characters per BR-008): "3/14 was a client dinner with 4 Acme Corp attendees. 3/15 I returned for a team dinner with 6 people — same venue two nights in a row."
- **System response**: Both reports are released from "Duplicate Review" to Maria's approval queue. Each shows a banner: "Duplicate flag — submitter has confirmed these are distinct. Your confirmation required." Maria must check "I confirm these are not duplicates" before Approve activates. System notifies David of the override.
- **State**: Both reports = "Pending Approval (Duplicate Override)" in Maria's queue

**Step 3 — Maria resolves the override**
- **Decision point**: Does Maria agree these are distinct?
  - **Yes**: Maria checks the confirmation box and approves both → proceeds to reimbursement
  - **No**: Maria rejects one with comment "I believe this is a duplicate — please withdraw Report #51" → Jordan notified with Maria's reason

---

### Edge Case: International Expense with Currency Conversion

**Trigger**: Jordan submits a ¥18,400 dinner expense from Tokyo. Payment method: personal card (Visa).

**Step 1 — Currency selection**
- **Actor**: Jordan
- **Action**: Opens new expense line item; selects "JPY — Japanese Yen" from currency dropdown; enters ¥18,400
- **System response**: System fetches Federal Reserve H.10 rate for the expense date (3/20/2026). Displays: "Amount converted: ¥18,400 JPY = $122.41 USD at rate 0.006653 on 3/20/2026. Source: U.S. Federal Reserve H.10." The USD field is auto-populated at $122.41.
- **Timing**: Conversion display within 2 seconds of amount entry

**Step 2 — Per diem comparison (BR-005/BR-007)**
- **Actor**: System
- **Action**: System checks: Is $122.41 for one person's meal on 3/20/2026 in Tokyo within the State Department per diem ($143/day M&IE)?
- **System response**: Yes — $122.41 < $143.00. No per diem warning shown.

**Decision point: Does the submitter override the auto-converted amount?**
- **No override**: Jordan accepts $122.41 → proceeds to submission normally
- **Override by ≤$2.00** (e.g., Jordan enters $121.50 because his card charged $121.50): System accepts without flagging; stores both original rate and submitted amount
- **Override by >$2.00** (e.g., Jordan enters $119.50 — $2.91 difference): System flags: "Currency conversion variance of $2.91 exceeds $2.00 tolerance. Finance review required before approval." The line item is marked for David's review before Maria's approval can proceed.

**Step 3 — Submission and Finance review (if flagged)**
- If the variance flag fires, the report routes to David for conversion review before entering Maria's queue
- David sees: "Currency conversion variance: Jordan entered $119.50 for ¥18,400 on 3/20/2026. System rate: $122.41. Variance: $2.91. To approve, attach card statement showing USD charge, or accept system conversion."
- **Decision point**: David accepts system conversion OR Jordan provides card statement
  - **System conversion accepted**: David approves the review; report proceeds to Maria's queue at $122.41
  - **Card statement provided**: David reviews the card statement; if it shows $119.50, David approves $119.50 as the correct amount; report proceeds to Maria at $119.50

---

### Edge Case: Company Card vs. Personal Card

**Company card path**:
- Jordan selects "Company Card" at the payment method field
- System shows: "$178.50 — Company Card. No reimbursement will be generated for this line item."
- Report proceeds through the same approval chain (Maria approves the categorization)
- After final approval: report status = "Categorized & Filed." Jordan receives: "Expense Report #48 has been processed. Company card expenses have been categorized. No reimbursement is generated for company card charges."
- David sees the categorized expense in the Finance dashboard for month-end GL coding; it is excluded from the reimbursement payment step

**Personal card path**:
- Jordan selects "Personal Card / Cash" at the payment method field
- System shows the reimbursable total including this line item
- Report proceeds to approval → David marks as reimbursed → Jordan notified with dollar amount

**Mixed report (both card types)**:
- Jordan can mix payment methods within a single report
- System shows a split summary: "Personal card / cash: $213.25 (reimbursable) | Company card: $247.00 (categorization only)"
- Only the personal card total ($213.25) appears in the reimbursement payment step

---

### After-App State (What Changes for Jordan)

- Jordan no longer emails receipts to himself. He captures them in the app at the point of purchase.
- Jordan's Receipt Inbox serves as a buffer — receipts are never lost even if he doesn't complete a report immediately.
- Jordan submits expense reports within 30 days (BR-003) without thinking about it — the app reminds him at day 25 if he has receipts in his inbox.
- Jordan never asks "did you get my expense report?" — he can see the status on his phone at any time.
- Jordan receives a specific expected reimbursement date after approval. He knows before any paycheck arrives exactly what will be in it.
- **Remaining manual step**: Jordan must still select the correct category for ambiguous expenses. The app provides a pre-configured list, but judgment is still required for edge cases.
- **Integration**: Push notifications require Jordan to allow notifications for the app. The reimbursement date is derived from the payroll schedule — if payroll runs are irregular, the expected date may shift.

---

## Workflow 2: Monthly Finance Reconciliation

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | The 1st–2nd of each month; David opens the Finance dashboard to close last month's expenses |
| **End State** | All approved expenses for the prior month exported to QuickBooks, books closed, no unresolved flags |
| **Frequency** | Monthly; spikes at year-end |
| **Duration** | Happy path: under 2 hours. Current state: 6–8 hours. |
| **Business Value** | Accurate general ledger, clean books closed by the 5th, SOX-compliant audit trail |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| David | Runs pre-export validation, reviews flags, exports to QuickBooks, marks reimbursements | PER-003 |
| Maria | Resolves any outstanding approval-stage issues flagged during pre-validation | PER-002 |
| System | Aggregates approved expense data, runs validation, generates export file, enforces audit log | — |

---

### Before-App State (David's Current 6-Hour Process)

1. On the 2nd of each month, David opens his email and searches for forwarded expense reports from all managers. He typically finds 22–35 emails in various formats, sent over the past 30 days.
2. David opens each email and its attachments. Some are Excel files. Some are PDF scans. Some are email threads with inline descriptions and JPEG receipts embedded.
3. David opens his QuickBooks import template (an Excel file he maintains with specific column headers). For each line item in each expense report, he manually types: date, vendor, amount, GL account code (from his separate Word document mapping guide), employee name, and department.
4. David runs a VLOOKUP across all line items to find obvious duplicates. He finds 2–3 potential duplicates per month; he emails the submitter to ask.
5. David checks that all categories map to valid GL codes. He finds 3–8 items with categories he doesn't recognize (employees used the wrong name or typed it freeform). He emails the manager to ask.
6. Managers respond within 1–3 days. If a correction is needed, David waits. The books can't close until corrections are in.
7. Once all corrections are received, David finalizes the CSV, imports it into QuickBooks, and reconciles the totals against the bank statement.
8. David sends a "books closed" email to the Finance Director.
9. **Total elapsed time**: 6–8 hours of active work spread over 2–7 calendar days. Books close on average on the 7th–8th of the month.
10. **Failure modes**: ~15% of line items require correction from managers. Corrections sometimes arrive too late for the payroll-cycle deadline. International expenses with manual currency conversion are frequently wrong, adding additional correction loops.

---

### Happy Path: Month-End Close → QuickBooks Export

**Step 1 — David opens Finance dashboard on the 2nd**
- **Actor**: David
- **Action**: Logs into the app, navigates to Finance > Month-End Export
- **System response**: Dashboard shows: "March 2026: 47 approved expense line items, $12,847.30 total. 2 unresolved duplicate flags. 0 uncategorized items. 1 pending dual-approval. Pre-export validation not yet run."
- **Timing**: Dashboard loads in under 3 seconds
- **State**: David sees the full picture before taking any action

**Step 2 — Run pre-export validation**
- **Actor**: David
- **Action**: Taps "Run Pre-Export Validation"
- **System response**: System checks all approved March expenses for: missing GL code mappings, unresolved duplicate flags, conversion variance flags, items in "Pending Approval" status (not yet approved, cannot be exported), and SLA breaches. Validation completes in under 30 seconds. Results: "2 items require attention: [Issue 1] Report #51, Jordan Chen — duplicate flag unresolved. [Issue 2] Report #62, Alex Patel — GL code mapping missing for category 'Software — Demo License.' 45 items are clean and ready to export."
- **Timing**: Validation runs in under 30 seconds; results displayed as a numbered list

**Step 3 — Resolve pre-export issues**
- **Actor**: David
- **Action**: Resolves Issue 1 (duplicate flag — contacts Jordan via in-app message or resolves based on audit trail context). Resolves Issue 2 (maps "Software — Demo License" to GL account 6100 in the admin settings).
- **System response**: After each resolution, the pre-export dashboard updates: "47 items ready to export. 0 unresolved flags."
- **Timing**: Each resolution under 5 minutes; total issue resolution under 15 minutes
- **Decision point**: Are all items resolved?
  - **Yes**: Proceed to Step 4 (export)
  - **No, some items cannot be resolved before the close deadline**: David can exclude specific line items from this export and include them in the April export. Excluded items are flagged as "Deferred to April 2026 export."

**Step 4 — Export to QuickBooks**
- **Actor**: David
- **Action**: Taps "Export to QuickBooks Online — March 2026" and confirms the dialog: "47 line items, $12,847.30. Export as CSV (QuickBooks Online format)?"
- **System response**: CSV file generated within 10 seconds. File: "QuickBooks_Expenses_March_2026.csv". File contains: Date, Vendor, Amount (USD), GL Account Code, Employee Name, Department, Expense Category, Report ID, Payment Method (Personal/Company Card), Receipt Attached (Y/N). Export logged in export history: "March 2026: 47 items, $12,847.30, exported by David Kim at 09:14 UTC 4/2/2026."
- **Timing**: File generation under 10 seconds
- **State**: Export complete; file available for download

**Step 5 — QuickBooks import**
- **Actor**: David
- **Action**: Opens QuickBooks Online in another tab. Navigates to Import Transactions. Uploads the CSV file.
- **System response (QuickBooks)**: All 47 line items import without errors. GL account codes map to existing chart of accounts. David reconciles the imported total ($12,847.30) against the expected total in the expense system — they match.
- **Timing**: Import under 2 minutes in QuickBooks Online
- **State**: All March expenses reflected in QuickBooks general ledger

**Step 6 — Mark reimbursements as processed**
- **Actor**: David
- **Action**: After payroll runs (typically the 5th or the next scheduled payroll date), David bulk-marks all personal card expenses from the March export as "Reimbursed" in the expense system, attaching the payroll batch reference ID.
- **System response**: Each marked expense transitions to "Reimbursed" status. All submitters (Jordan and others) receive push notifications: "Your expense from [date] ($[amount]) has been reimbursed via payroll on [date]. Reference: [payroll batch ID]."
- **Timing**: Bulk-mark action under 5 minutes for up to 50 expenses
- **State**: All personal card expenses = "Reimbursed" (terminal); audit trail complete

---

### Error Path: Export Fails or Data Mismatch

**Trigger**: David taps "Export to QuickBooks" and the system returns an error.

**Step 1 — Export failure**
- **Actor**: System
- **Action**: Export process fails mid-generation (network error, timeout, or data integrity issue)
- **System response**: System shows: "Export failed. Please try again or contact support. Error ID: EXP-20260402-447. Your data has not been modified. No partial file has been created." The failed attempt is logged in export history with status "Failed."
- **State**: No export file created; no data modified in the expense system; no QuickBooks import has occurred

**Step 2 — Retry**
- **Actor**: David
- **Action**: Taps "Retry Export"
- **Decision point**: Does the retry succeed?
  - **Yes**: Proceeds to Step 4 in the happy path
  - **No (second failure)**: David contacts IT support with the Error ID. System generates a support package (anonymized log data) attached to the Error ID. Estimated resolution: same day for infrastructure issues.

**Trigger**: Export succeeds but the QuickBooks total ($12,847.30) doesn't match David's manual spot-check ($12,747.30 — $100 discrepancy).

**Step 1 — Mismatch identified**
- **Actor**: David
- **Action**: David runs the pre-export total report from the expense system: shows $12,847.30. QuickBooks shows $12,847.30. Discrepancy is in David's spot-check calculation, not in the export.
- **Decision point**: Is the discrepancy in the export or in David's spot-check?
  - **In the spot-check**: David corrects his calculation and the reconciliation is clean
  - **In the export vs. the expense system**: David runs the expense system's Reconciliation Report to identify which line item(s) are at variance. Report shows: "Report #54, line item 3: $247.00 in expense system vs. $147.00 in export. Export field truncation error." David contacts support with the specific record.

---

### Edge Case: Expense Submitted in Prior Month but Approved in Current Month

**Scenario**: Jordan submitted Report #58 ($312.40) on March 28, 2026. Maria was traveling and didn't approve it until April 3, 2026.

**David runs the March export (March 1–31, 2026)**:
- System evaluates each expense's approval date (not submission date) for inclusion in monthly exports
- Report #58 has an approval date of April 3, 2026 → **not included** in the March export
- David's March export shows 46 items (not 47) because Report #58 is excluded
- David sees a note in the pre-export summary: "1 item excluded: Report #58 (Jordan Chen, $312.40) — submitted 3/28/2026 but approved 4/3/2026. This item will appear in your April export."

**April export**:
- Report #58 appears in the April export with both dates visible: "Expense Date: 3/28/2026 | Approval Date: 4/3/2026"
- The QuickBooks import preserves both dates; the transaction posts to April in QuickBooks but the expense date (March) is available for reporting

**Decision point**: David needs to post this expense to March in QuickBooks (not April) for accurate period reporting.
- **Yes, re-period to March**: David can manually override the QuickBooks period after import — this is a QuickBooks action outside the expense system
- **No, April posting is acceptable**: Report #58 posts to April as-is — no action needed in the expense system

---

### After-App State (What QuickBooks Sees, What Remains Manual)

**What QuickBooks receives automatically**:
- A clean, structured CSV with all approved expense line items, properly categorized by GL account code
- Employee name, department, expense date, and report ID for each line item
- Payment method (personal card vs. company card) for each line item — enables David to filter for payroll reimbursements vs. direct-charge categorizations
- The export is importable directly into QuickBooks Online with no column remapping

**What remains manual** (areas not fully eliminated by the tool):
- David must still review the pre-export validation issues each month (typically 2–5 items requiring judgment)
- The connection between "marked as reimbursed" in the expense system and the actual payroll disbursement is not automated — David must manually reconcile that reimbursements were actually paid (the app tracks the intent to reimburse, not the bank transaction)
- QuickBooks chart of accounts must be maintained in parallel with the expense system's GL mapping — if a GL account is added to QuickBooks, it must also be added to the expense system's mapping by David (or Priya via the admin console)
- Foreign currency transactions: the expense system stores the USD equivalent; David may need to record the original currency amount separately in QuickBooks for multi-currency entity reporting

**Integration points with external systems**:
- **QuickBooks Online**: CSV import (or future: direct API via QuickBooks Online API)
- **Payroll system**: Not automated; David manually associates payroll run dates; future enhancement could automate this via payroll provider API
- **Email/push notifications**: App sends push notifications and email notifications at each status change; email provider (e.g., SendGrid, SES) is a dependency
- **Federal Reserve H.10 API**: Currency conversion rates fetched daily for international expenses (BR-007)
- **SSO / Identity Provider**: User provisioning and authentication via SAML 2.0 or SCIM 2.0 (Priya configures)

---

## Business Rules Applied Across Both Workflows

| Rule ID | Rule | Where Applied in Workflows |
|---------|------|---------------------------|
| BR-001 | Approval thresholds | Workflow 1: routing at submission; dual-approval variation |
| BR-002 | Receipt requirements | Workflow 1: Step 1 (capture); Error Path 1 (missing receipt) |
| BR-003 | 30-day submission deadline | Workflow 1: Step 2 (inline check during report creation) |
| BR-004 | Mileage rate | Workflow 1: Step 2 (mileage line item calculation) |
| BR-005 | Per diem rates | Workflow 1: international edge case |
| BR-006 | Company vs. personal card | Workflow 1: Step 2 (payment method); company card edge case |
| BR-007 | International expense handling | Workflow 1: international edge case |
| BR-008 | Duplicate detection | Workflow 1: Error Path 2; Workflow 2: Step 2 (pre-export validation) |
| BR-009 | Conflict of interest | Workflow 1: Step 3 (routing check at submission) |
| BR-010 | Reimbursement SLA | Workflow 1: Step 5; SLA breach notification in US-008 |
| BR-011 | Audit trail / retention | Both workflows: every status change, every export, every approval |

---

## Related Documents

- [personas.md](personas.md) — Actors in these workflows
- [business_rules.md](business_rules.md) — Rules applied at each decision point
- [features.md](features.md) — Features that implement each workflow step
- [user_stories.md](user_stories.md) — Stories that exercise specific workflow paths

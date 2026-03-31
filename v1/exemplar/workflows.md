# Workflows: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 6 (Workflow Completeness) and contributes to Dimension 8 (Buildability). Both primary workflows are documented with before-app state, step-by-step flows with actors and timing, decision points with both branches, error states, edge cases, and after-app state. Compare generated workflows against this document when scoring.

---

## Workflow Index

1. [Expense Submission and Reimbursement](#workflow-1-expense-submission-and-reimbursement) — End-to-end from Jordan has a receipt to money in Jordan's bank account
2. [Monthly Finance Reconciliation](#workflow-2-monthly-finance-reconciliation) — End-to-end from accounting period close to QuickBooks reconciled

---

## Workflow 1: Expense Submission and Reimbursement

### Before-App State

**What Jordan did before this tool existed:**

1. Jordan finishes a business lunch, requests a receipt from the server.
2. Receipt goes into jacket pocket, sometimes into a wallet, sometimes into a bag.
3. At the end of each travel week (Friday evening or Sunday), Jordan finds the receipts:
   - 1 in the jacket pocket (crumpled)
   - 1 photographed in camera roll from a different trip
   - 1 in the hotel room wastebasket (discovered too late)
   - 1 missing entirely
4. Jordan opens a blank email and types a summary table: date, vendor, amount, category (approximate).
5. Jordan attaches photos of receipts (varying quality) and the one paper receipt.
6. Jordan emails to manager (Maria) with subject: "Expense report — [trip name] — [date range]."
7. Jordan waits. No acknowledgment unless Jordan follows up by Slack.
8. Maria reviews when she has time, replies "approved" to the email.
9. Maria forwards the approved email to an admin or directly to finance.
10. Finance (David or an admin) manually enters the data into an Excel spreadsheet.
11. Finance processes payment at month-end or during payroll.
12. Jordan sees the deposit in their bank account with no notification or correspondence. If Jordan checks the deposit date versus the trip date: 3–4 weeks typical, 6 weeks worst case.

**Cost of the before state:**
- Jordan: 45–60 minutes per week compiling; 3–4 weeks waiting; 1 in 5 receipts lost; anxiety about status
- Maria: 20–30 minutes per week managing email approval queue; risk of missing items
- David: 6 hours per month reconciling three spreadsheet sources
- Company: risk of duplicate approvals; risk of policy violations undetected until month-end; SOX audit exposure

---

### Happy Path: Jordan submits a $245 domestic expense with receipt, Maria approves, David processes

**Actors**: Jordan (Submitter), Maria (Approver), David (Finance), System

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Jordan | Opens app from lock screen, taps "+" New Expense | Camera opens immediately | T+0 |
| 2 | Jordan | Photographs restaurant receipt | OCR processes photo; amount ($245.00) and merchant pre-filled in 2–3 seconds | T+5s |
| 3 | Jordan | Reviews pre-filled fields; confirms amount, selects category "Meals - With Clients," enters business purpose "Lunch with Acme Inc. procurement team — 3 attendees: Jordan, Lisa Acme, Tom Acme," selects payment method "Personal Card" | Form validates in real time; no errors | T+45s |
| 4 | Jordan | Taps "Submit" | System runs: (a) receipt requirement check [pass: receipt attached], (b) duplicate check [pass: no similar submissions in 7 days], (c) late submission check [pass: expense from today], (d) category limit check [3 people × $75 limit = $225; actual $245 > limit → warning generated but not block] | T+50s |
| 5 | System | Routes to Maria (Jordan's configured manager) per BR-001; creates ExpenseReport with status "Pending Approval"; sends push notification to Maria | Maria receives: "New expense for approval: Jordan Chen — $245.00 (1 item)" | T+51s |
| 6 | Jordan | Sees confirmation screen: "Submitted — awaiting Maria Rodriguez's approval" | — | T+55s |
| 7 | Jordan | Puts phone away | Expense record persists; Jordan can check status anytime | — |

**[Decision Point: Is the expense flagged?]**

In this scenario: yes — category limit warning (BR-016: $245 for 3 people = $81.67/person, exceeds $75/person guideline). Maria's queue shows an orange "Over Guideline" badge.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 8 | Maria | Opens Approvals screen from push notification (between meetings, 90 seconds available) | Queue shows Jordan's item at top with orange badge; item shows: "Jordan Chen — $245.00 — Meals With Clients — 3 attendees — over per-person guideline" | T+2h (Maria's next break) |
| 9 | Maria | Taps item to open detail | Full detail screen shows: receipt thumbnail, attendee list, business purpose, category, flag explanation: "Per-person amount $81.67 exceeds $75 guideline. Review before approving." | T+2h+10s |
| 10 | Maria | Reviews the receipt thumbnail (full-size on tap), confirms attendees match Jordan's stated 3 people, decides this is a legitimate client meal | — | T+2h+70s |
| 11 | Maria | Taps "Approve" | System transitions status to "Approved — Pending Reimbursement Processing"; creates Reimbursement record with `sla_due_date = today + 5 business days`; sends push notification to Jordan | T+2h+80s |
| 12 | Jordan | Receives push notification: "Your $245.00 expense has been approved by Maria Rodriguez. Reimbursement expected by [date+5 business days]." | — | T+2h+85s |
| 13 | David | Sees expense on Finance dashboard's "Approved — Pending Reimbursement" list | Dashboard total outstanding liability updates | T+2h+90s |

**[Decision Point: Single or dual approval?]**

This expense is $245.00, under the $500 single-approval threshold (BR-001). Maria's approval is final. No Finance approval required before reimbursement.

If the expense were $600.00 (over $500 threshold, under $2,000), Maria's approval would trigger routing to Finance for second approval (BR-002a). The flow would continue at Step 13a below.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 14 | David | During weekly reimbursement processing batch, sees $245.00 approved expense in reimbursement queue | — | T+3 business days |
| 15 | David | Marks reimbursement as processed (or ACH integration marks automatically if payroll integration is active) | System transitions status to "Reimbursement Processed"; records payment date and ACH confirmation number | T+3 business days |
| 16 | Jordan | Receives push notification: "Reimbursement of $245.00 has been processed. Expected in your bank account within 1–2 business days via ACH." | — | T+3 business days + 30s |
| 17 | Jordan | Sees deposit in bank account | — | T+5 business days |
| 18 | System | SLA check confirms reimbursement processed within 5-business-day window; no SLA breach alert | — | T+5 business days |

**After-App State (Happy Path):**
- Jordan: spent $245, reimbursed $245 within 5 business days, received two push notifications (approved + processed), zero Slack messages to Maria, zero manual steps
- Maria: one tap to approve, 90-second interaction, no email threads
- David: zero manual data entry; expense appears in monthly export automatically
- System: complete audit trail logged; expense in QuickBooks-ready export

---

### Error Path 1: Missing Receipt

**Entry point**: Step 4 of happy path. Jordan attempts to submit a $55 expense without a receipt.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 4a | Jordan | Taps "Submit" without attaching a receipt for a $55 expense | System detects: amount $55 ≥ $25 threshold (BR-003); no receipt attached; no affidavit | T+50s |
| 4b | System | Blocks submission | Error displayed inline: "Receipt required for expenses of $25.00 or more. Attach a receipt or submit a missing receipt affidavit." Submit button remains disabled. | T+50s |

**[Decision Point: Does Jordan have the receipt?]**

**Branch A — Jordan can find the receipt:**

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 4c | Jordan | Taps camera icon, photographs the receipt | Receipt attached; Submit button re-enables | T+60s |
| 4d | Flow continues at Step 5 (happy path) | — | — | — |

**Branch B — Receipt is lost:**

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 4e | Jordan | Taps "I don't have a receipt" link | Affidavit form opens inline | T+60s |
| 4f | Jordan | Fills in affidavit: date, vendor (Airport Taxi), amount ($55), business purpose ("Transport to SFO for Acme customer visit, March 15"), checks certification checkbox | System validates all 5 required fields are complete | T+3m |
| 4g | Jordan | Taps "Submit with Affidavit" | System checks affidavit count (e.g., Jordan's 4th this year, under 10-per-year limit); routes to Maria with Affidavit flag (yellow badge in Maria's queue) | T+3m+10s |
| 4h | Maria | Reviews affidavit; reads business purpose; decides it is credible | — | Next Maria session |

**[Decision Point: Is the business purpose sufficient?]**

**If sufficient:** Maria approves. Flow continues at Step 12 of happy path.

**If insufficient:** Maria rejects with reason "Insufficient business purpose." Jordan receives push notification with rejection reason. Jordan can edit the business purpose and resubmit (without filling out a new affidavit).

---

### Error Path 2: Duplicate Submission Detected

**Entry point**: Jordan submits the same $195 restaurant expense a second time (accidental or fraudulent).

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 4a | System | Jordan submits $195.00 at "Capital Grille" | Duplicate detection runs: finds approved submission for "The Capital Grille" $195.00 from 11 days ago; fuzzy vendor match 88%; same amount; within 14-day window | T+50s |
| 4b | System | Flags as High Confidence Duplicate (BR-010) | Expense is submitted with status "Flagged — Pending Finance Review." Jordan sees: "This expense may be a duplicate of a submission from [date]. Your manager and Finance will review." Jordan is not blocked from submitting but is informed of the flag. | T+51s |
| 4c | Maria | Opens approval queue | Item appears with red "High Confidence Duplicate" badge | Next Maria session |
| 4d | Maria | Taps item; sees side-by-side comparison | Both submissions shown with all fields | — |

**[Decision Point: Is it a real duplicate?]**

**If confirmed duplicate:** Maria taps "Reject as Duplicate." Jordan receives: "Expense rejected: Duplicate of your approved submission from [date]. If you believe this is a separate expense, contact your manager."

**If legitimate similar expense:** Maria taps "Approve (Override)" and enters written justification. Override logged in audit trail. Finance sees override flag in monthly export.

---

### Edge Case 1: International Expense — Euro Amount

**Entry point**: Step 2 of happy path. Jordan is submitting a €142 receipt from Berlin.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 2a | Jordan | Photographs €142 receipt | OCR reads amount; system detects non-USD currency symbol | T+5s |
| 2b | System | Displays foreign currency fields | "Foreign currency detected. Please confirm the currency and exchange rate." | T+8s |
| 3a | Jordan | Confirms EUR, enters exchange rate 1.0856 from credit card statement, selects "Credit Card Statement" as source | System calculates USD equivalent: $154.16 | T+60s |
| 3b | System | Displays: "Reimbursement amount: $154.16 (€142.00 × 1.0856)" | Amount field is read-only | — |
| 4a | System | Receipt requirement check: $154.16 ≥ $25 threshold (BR-011c); receipt attached → pass | — | T+65s |
| 4b | Flow continues at Step 5 | Expense is submitted in USD equivalent; foreign currency details stored for audit trail | — | — |

---

### Edge Case 2: Company Card vs. Personal Card Submission

**Entry point**: Step 3 of happy path. Jordan selects "Company Card" instead of "Personal Card."

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 3a | Jordan | Selects payment method "Company Card" | Form changes: "Reimbursement Amount" field disappears; label changes to "Categorization Review" | T+45s |
| 4a | System | Routes to Maria with "Company Card — Categorization" flag | Maria's queue shows "Company Card" badge (not reimbursement) | T+51s |
| 11a | Maria | Approves the categorization | No reimbursement record created | — |
| 13a | System | Expense included in "Company Card Categorization Export" at month-end (not in reimbursement export) | David's QuickBooks export: posted to corporate card liability account, not employee payables | Month-end |

---

### Edge Case 3: Approval Chain Variation — Dual Approval Required

**Entry point**: Step 11. Jordan submits a $1,200 report (over $500 threshold, under $2,000 — BR-002a).

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 11a | Maria | Approves the $1,200 report | Status transitions to "Pending Finance Approval" (not "Approved — Pending Reimbursement Processing") | T+2h |
| 11b | System | Sends notification to David: "Expense from Jordan Chen ($1,200.00) requires your approval. Manager Maria Rodriguez has approved." | — | T+2h+5s |
| 11c | David | Reviews in Finance > Pending Approvals queue; sees full detail including Maria's approval timestamp and notes | — | T+4h |
| 11d | David | Approves the $1,200 expense | Status transitions to "Approved — Pending Reimbursement Processing"; SLA clock starts | T+4h+30s |
| 12 | Flow continues at Step 12 (Jordan receives notification with payment date) | — | — | — |

---

## Workflow 2: Monthly Finance Reconciliation

### Before-App State

**What David did before this tool existed:**

1. David sends an email on the 28th of each month to 3 admins: "Please send me your updated expense spreadsheets by 5pm today."
2. Admin 1 sends an Excel file with columns: Date, Name, Amount, Category, Approved (Y/N)
3. Admin 2 sends a different Excel file with columns: Employee, Date, Vendor, $Amount, Manager Approved, Finance Approved, Check#
4. Admin 3 sends a Google Sheet export (CSV) with columns: Submitter, DateIncurred, DateSubmitted, ReceiptPath, Amount, Status
5. David opens all three files, creates a new Master Excel file.
6. David copies rows from each source, manually normalizing column names and date formats.
7. David runs a VLOOKUP to identify duplicates across the three sources.
8. David manually assigns QuickBooks account codes to each expense based on category.
9. David exports the Master file to CSV.
10. David opens QuickBooks, navigates to Import, uploads the CSV.
11. QuickBooks field mapping wizard runs — field names don't match (because Admin 2 renamed columns this month), so David manually remaps 7 of 12 fields.
12. Import completes with 3 errors (invalid date formats from Admin 3's CSV export).
13. David fixes date formats in the CSV, re-imports.
14. David posts the journal entry in QuickBooks.
15. Total time: 6 hours across 2 business days (typically Day 1 and Day 2 of month-end close).
16. On month-end close Day 3 (CFO review), David discovers that Admin 1's spreadsheet contained a formula error in the "Approved" column — 4 unapproved expenses were included in the export.
17. David re-exports, re-imports, re-posts. CFO review delayed to Day 4.

**Cost of before state:**
- 6 hours of David's time per month
- Month-end close at 4 business days instead of target 2 days
- Risk of formula errors, duplicate entries, invalid data
- No SOX-compliant audit trail (email timestamps are not immutable records)

---

### Happy Path: Month-end close, 87 approved expenses, zero exceptions

**Actors**: David (Finance Reviewer), System, QuickBooks Online

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | David | Opens Finance > Dashboard on morning of March 31 | Dashboard shows: 87 approved/reimbursed expenses (this month), 4 pending approval, total approved amount $14,847.33, total pending amount $2,211.00 | T+0 |
| 2 | David | Reviews the 4 pending expenses to determine whether to wait or proceed without them | 4 items listed with submitter names, amounts, and submission dates | T+5m |

**[Decision Point: Include pending or close with known open items?]**

In this scenario: David decides to proceed with the 87 approved expenses and close the 4 pending in the next period.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 3 | David | Navigates to Finance > Export > Monthly Export | Export configuration screen loads | T+6m |
| 4 | David | Sets date range: March 1–31, 2026; selects "Approved and Reimbursed" status; selects "Personal Card + Cash (Reimbursements)" | — | T+7m |
| 5 | David | Taps "Validate Before Export" | System runs pre-export validation:
  - 87 expenses included
  - 0 validation errors
  - 0 unmapped categories
  - 0 missing required fields
  - Displays summary: "87 expenses, $14,847.33 total. 0 validation errors. Ready to export." | T+7m+30s |
| 6 | David | Reviews summary, confirms | — | T+8m |
| 7 | David | Taps "Generate Export" | System generates QuickBooks Online-formatted CSV file:
  - Columns: Date, Description, Account, Amount, Currency, Memo, Employee Name, ExpenseReportID, ApproverName, ApprovalDate
  - All 87 transactions, with QuickBooks account codes pre-mapped
  - Export action logged in audit trail (BR-014)
  - Export ID: EXP-EXPORT-2026-03-001 | T+8m+15s |
| 8 | David | Downloads the file; opens QuickBooks Online | — | T+9m |
| 9 | David | In QuickBooks: Transactions > Import; uploads the CSV | QuickBooks field mapping is pre-configured from initial setup (no manual remapping required — columns match QuickBooks expected headers) | T+12m |
| 10 | QuickBooks | Validates 87 transactions | 87 transactions pass validation; 0 errors | T+13m |
| 11 | David | Confirms QuickBooks import | 87 transactions posted to employee payables account | T+14m |
| 12 | David | Runs second export: Company Card Categorization (separate export for 23 company card expenses) | Export ID: EXP-EXPORT-2026-03-002; separate CSV for corporate card liability account | T+15m |
| 13 | David | Imports company card categorization export to QuickBooks | 23 transactions posted to corporate card liability account | T+20m |
| 14 | David | Month-end close for expenses is complete | — | T+20m |

**Total time (happy path): 20 minutes** (vs. 6 hours in the before state).

**After-App State (Happy Path):**
- QuickBooks: 110 expense transactions posted (87 reimbursements + 23 company card categorizations)
- System: export action logged in audit trail; all 87 expenses in "Exported" state
- David: month-end close expenses completed on Day 1 (contributing to 2-day close target)
- CFO review: can proceed on schedule

---

### Error Path 1: Pre-Export Validation Finds Unmapped Categories

**Entry point**: Step 5. Validation runs and finds 3 expenses with an unmapped category.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 5a | System | Pre-export validation detects 3 expenses in category "Team Event" with no QuickBooks account code | Validation result: "3 validation errors: Category 'Team Event' has no QuickBooks account mapping." Shows the 3 affected expenses with submitter names, amounts. | T+7m+30s |

**[Decision Point: Configure mapping now or proceed with exceptions?]**

**Branch A — Configure mapping now (preferred):**

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 5b | David | Taps "Configure Mapping" | Opens Settings > Category Mapping in new tab | T+8m |
| 5c | David | Maps "Team Event" to QuickBooks account "5300 — Team Expenses" | Mapping saved | T+10m |
| 5d | David | Returns to Export, re-runs validation | 0 validation errors | T+11m |
| 5e | Flow continues at Step 6 | — | — | — |

**Branch B — Proceed with exceptions (urgent close):**

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 5b | David | Taps "Proceed with UNMAPPED exceptions" | System generates export with 84 expense transactions; 3 "Team Event" expenses included with account code "UNMAPPED — MANUAL CLASSIFICATION REQUIRED" | T+8m |
| 5c | David | Downloads the file; imports to QuickBooks | QuickBooks import skips the 3 UNMAPPED rows; posts 84 transactions successfully | T+12m |
| 5d | David | Manually classifies the 3 Team Event expenses in QuickBooks | — | T+20m |
| Note | — | This branch adds manual work. Branch A is preferred. | — | — |

---

### Error Path 2: QuickBooks Import Fails

**Entry point**: Step 10. QuickBooks returns import errors.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 10a | QuickBooks | Returns error: "3 transactions failed: invalid date format in column 'Date'" | — | T+13m |

**[Root cause analysis]:** This should not happen if the system generates the CSV correctly. If it occurs, it indicates a bug in the export generation.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 10b | David | Downloads the CSV and inspects the failing rows | Identifies: 3 rows have date format "3/15/26" instead of "2026-03-15" (ISO 8601 required by QuickBooks) | T+15m |
| 10c | David | Opens a bug report in the system (or contacts Priya) | — | T+17m |
| 10d | David | As a workaround, opens the CSV in Excel, fixes the 3 date fields, saves, re-imports | 87 transactions post successfully | T+25m |
| 10e | David | Notes the bug for Priya to file with the vendor | — | T+26m |

*Prevention: System must validate all exported date values are in ISO 8601 format before generating the file. This error should never occur in a production-quality implementation.*

---

### Edge Case 1: Expense Submitted in Prior Month, Approved in Current Month

**Scenario**: Jordan submitted a $180 expense on February 25. Maria didn't approve until March 3. David is running the March export.

**[Decision Point: Which month does this expense belong to?]**

The system must have a clear rule. In this implementation:

- **Date of expense (expense incurred date)**: February 25 — this is the `expense_date`, which is the IRS-relevant date for tax purposes
- **Date of approval**: March 3 — this is the `approval_date`, which determines cash flow
- **Export inclusion rule**: Expenses are included in the export for the period in which they were **approved** (cash-basis accounting default). David can configure the system to use expense date instead (accrual basis).

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1a | David | Runs March export | February 25 expense appears in March export (approved March 3) | — |
| 1b | David | Export preview shows: "1 expense with an expense date in a prior month (February 25). This expense was approved in March. It will be included in the March export per your accounting basis setting (cash)." | — | — |
| 1c | David | Confirms | Expense included in March export with a "Prior Period" note in the Memo field | — |

---

### Edge Case 2: SLA Breach — Expense Approved but Not Reimbursed Within 5 Days

**Scenario**: Maria approved Jordan's $245 expense on March 10. David has not processed the reimbursement by March 17 (5-business-day SLA, per BR-012).

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| SLA-1 | System | SLA monitoring runs daily | Detects: $245 expense (Jordan, approved March 10) has not been processed; SLA due March 17; today is March 16 (1 business day remaining) | March 16 |
| SLA-2 | System | Sends alert to David | "SLA at risk: 1 expense approaching 5-day reimbursement deadline tomorrow. Jordan Chen — $245.00 (Approved: March 10). Process now to avoid SLA breach." | March 16 morning |
| SLA-3 | David | Processes the reimbursement same day | SLA met; no breach | March 16 |

**If David does not process and March 17 passes:**

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| SLA-4 | System | SLA breach detected | Sends alert to David: "SLA breached: Jordan Chen — $245.00 was not reimbursed within 5 business days of approval. Please process immediately and notify the employee of the delay." | March 18 morning |
| SLA-5 | David | Processes the reimbursement; system prompts: "SLA was breached. Would you like to notify the employee?" | — | March 18 |
| SLA-6 | David | Confirms notification | Jordan receives: "Your reimbursement of $245.00 was processed on March 18. We apologize for the delay. The amount will appear in your account within 1–2 business days." | March 18 |

*Note: Jordan does not receive an SLA breach notification automatically — the system waits for David to process and confirm the notification, giving Finance control over the communication.*

---

### After-App State: Monthly Finance Reconciliation

**What changes after this workflow is in production:**

- **David's time**: Monthly reconciliation drops from 6 hours to 20–45 minutes (depending on exception volume). Day 1 of month-end close can be completed by noon.
- **QuickBooks**: Receives a consistent, pre-validated CSV with correct column headers every month. Zero manual field remapping after initial setup.
- **Audit trail**: Every export is logged with timestamp, actor, records included, and export file hash. David can prove to auditors exactly which expenses were included in each month's export.
- **CFO visibility**: Real-time dashboard showing outstanding expense liability is available at any time — not only after month-end compilation.
- **Remaining manual steps**: David must still post the journal entry in QuickBooks (the export handles the transaction-level data; journal entry posting remains a QuickBooks manual step). ACH payment processing is also manual unless the company's payroll system is integrated.

**Integration points:**
- **QuickBooks Online**: OAuth integration with fixed field mapping. System exports to QuickBooks-compatible CSV format with pre-configured account code mapping.
- **Payroll system (optional)**: If integrated via API, reimbursements can be automatically included in the next payroll run, eliminating the manual ACH step. If not integrated, David manually initiates ACH from the export file.
- **HRIS (optional, Priya's setup)**: Employee roster sync for automatic user provisioning/deprovisioning. If not integrated, Priya manually manages users.

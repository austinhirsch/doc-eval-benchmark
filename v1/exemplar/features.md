# Feature Specifications: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 4 (Cross-Layer Consistency). Every feature here is referenced by at least one user story and grounded in at least one business rule. Every user story in `user_stories.md` maps to a feature defined here. No orphaned artifacts.

---

## Feature Registry

| ID | Feature | Persona(s) | Business Rules | Priority | Status |
|----|---------|-----------|----------------|----------|--------|
| FEAT-001 | Mobile Receipt Capture | PER-001 (Jordan) | BR-003, BR-005 | P0 | Defined |
| FEAT-002 | Expense Report Submission | PER-001 (Jordan) | BR-001, BR-002, BR-003, BR-004, BR-006, BR-007 | P0 | Defined |
| FEAT-003 | Approval Queue | PER-002 (Maria) | BR-001, BR-002, BR-008, BR-009, BR-010 | P0 | Defined |
| FEAT-004 | Duplicate Detection | PER-002 (Maria), PER-003 (David) | BR-008 | P0 | Defined |
| FEAT-005 | Finance Dashboard and Liability View | PER-003 (David) | BR-010, BR-011, BR-012 | P1 | Defined |
| FEAT-006 | QuickBooks Export | PER-003 (David) | BR-013, BR-014 | P0 | Defined |
| FEAT-007 | Audit Trail | PER-003 (David), PER-004 (Priya) | BR-014, BR-015 | P0 | Defined |
| FEAT-008 | Employee Status Visibility | PER-001 (Jordan) | BR-011 | P1 | Defined |
| FEAT-009 | International Expense Handling | PER-001 (Jordan), PER-003 (David) | BR-007, BR-013 | P1 | Defined |
| FEAT-010 | Missing Receipt Affidavit | PER-001 (Jordan), PER-002 (Maria) | BR-006 | P1 | Defined |
| FEAT-011 | Admin Configuration | PER-004 (Priya) | BR-001, BR-002, BR-014, BR-015 | P1 | Defined |
| FEAT-012 | Mileage Reimbursement | PER-001 (Jordan) | BR-004 | P1 | Defined |

---

## FEAT-001: Mobile Receipt Capture

**Summary**: Allow submitters to photograph a receipt immediately after purchase, with OCR auto-fill of merchant name and amount, completing the capture in 3 taps or fewer.

**Persona**: PER-001 (Jordan, Field Sales Rep)

**Decision this feature serves**: Jordan decides whether to capture receipt immediately (mobile) or wait for desktop. This feature eliminates the wait-for-desktop option by making immediate capture fast enough to do in the 60–90 seconds available outside a restaurant or shop.

**Business Rules**: BR-003 (receipts required above $75), BR-005 (mileage rate capture)

**User Stories**: US-EXPENSE-001, US-EXPENSE-003

**Acceptance Criteria**:
- Receipt photo captured in 3 taps from app launch to confirmation
- OCR reads merchant name and amount from receipt image within 5 seconds
- User can edit OCR-filled fields before saving
- Receipt image stored at sufficient resolution to be legible in PDF export (min 150 DPI)
- Works offline; queues for sync when connectivity restored
- Maximum time from app open to confirmation: 90 seconds on a 3-year-old device

**Out of Scope**:
- Automatic GL code assignment (this is manual in v1)
- Batch upload of multiple receipts simultaneously (v2)
- Receipt parsing for line-item splitting

**Integration Points**: Device camera API, OCR service, local storage for offline queue, sync service

**Performance Requirement**: 3-second maximum from tap to camera view. 5-second OCR result. No delay on offline mode — capture is instantaneous, sync happens in background.

---

## FEAT-002: Expense Report Submission

**Summary**: Allow submitters to compile captured receipts into an expense report, categorize line items, and submit for approval — with validation preventing incomplete or policy-violating submissions.

**Persona**: PER-001 (Jordan, Field Sales Rep)

**Decision this feature serves**: Jordan decides how to categorize each expense and whether to submit now or batch for later. This feature surfaces the category list and policy constraints at submission time, eliminating the "best guess" categorization that causes finance to send reports back.

**Business Rules**: BR-001 (single approval threshold), BR-002 (dual approval threshold), BR-003 (receipt requirement), BR-004 (mileage rate), BR-006 (missing receipt affidavit), BR-007 (international handling)

**User Stories**: US-EXPENSE-001, US-EXPENSE-002, US-EXPENSE-003, US-EXPENSE-008

**Acceptance Criteria**:
- Submitter sees all captured-but-unsubmitted receipts as a pending list
- Each line item requires: date, vendor, amount, category (dropdown), receipt (required if amount ≥ $75 per BR-003, or affidavit attachment per BR-006)
- Category list matches GL codes configured by admin; descriptions in plain language
- System detects if submission is within 30-day deadline (BR-004); warns if within 5 days of deadline, blocks if past deadline
- System routes to correct approval chain based on total amount (BR-001: ≤$499.99 → single approval; BR-002: $500–$1,999.99 → dual approval; ≥$2,000 → dual approval + finance review)
- Submitter receives push notification and email confirmation within 30 seconds of submission
- Submitter can see report status (Pending / Approved / Rejected / Paid) at any time after submission

**Out of Scope**:
- Expense policy advice (not suggesting whether expenses are appropriate, only validating against known rules)
- Multi-currency auto-conversion at submission time (v2 — handled in FEAT-009 for international)

---

## FEAT-003: Approval Queue

**Summary**: Provide approvers with a unified, prioritized queue of pending expense reports with enough context to approve or reject in a single screen without opening attachments.

**Persona**: PER-002 (Maria, Regional Sales Manager)

**Decision this feature serves**: Maria decides whether to approve, reject, or escalate each expense. This feature provides the information required for that decision (amount, category, receipt thumbnail, duplicate risk flag, submitter history) in a single view, eliminating the current process of opening email attachments.

**Business Rules**: BR-001 (single approval authority), BR-002 (dual approval escalation), BR-008 (duplicate detection), BR-009 (conflict of interest), BR-010 (approval SLA)

**User Stories**: US-EXPENSE-004, US-EXPENSE-005, US-EXPENSE-008

**Acceptance Criteria**:
- Queue shows all pending items for approver's direct reports, sorted by submission date (oldest first)
- Each item in queue view shows without opening: submitter name, submission date, total amount, expense category, receipt thumbnail, duplicate risk indicator (if triggered by BR-008)
- Single-tap approve action. Single-tap reject action with required reason selector (dropdown + optional text)
- Bulk select and bulk approve supported for multiple items without opening each (available only when no duplicate flags are present in selection)
- Queue respects conflict-of-interest rule: approver cannot see or approve their own expense reports (BR-009)
- Approver cannot approve expense ≥ $2,000 without system forcing escalation to finance (BR-002)
- Push notification sent to approver when new items arrive in queue; maximum 1 notification per 4-hour window to prevent notification fatigue (see PER-002 churn trigger)
- Queue loads in 2 seconds on LTE; individual item opens in 1 second

**Off-limits (this feature cannot write to)**:
- Expense record amounts or categories (read-only to approvers; only finance can modify after submission)
- Approval routing configuration (admin only)

---

## FEAT-004: Duplicate Detection

**Summary**: Automatically flag expense submissions that match prior submissions by the same person within 60 days on amount, vendor, and date — surfacing the flag to the approver at the moment of approval.

**Persona**: PER-002 (Maria), PER-003 (David)

**Decision this feature serves**: Maria decides whether a flagged expense is a genuine duplicate or a coincidental match. David decides whether a confirmed duplicate should be reversed. This feature provides the side-by-side comparison needed to make that decision without relying on memory.

**Business Rule**: BR-008 (duplicate submission detection)

**User Stories**: US-EXPENSE-005

**Acceptance Criteria**:
- System compares each submission against all prior submissions by the same employee within 60 days
- Match criteria: amount within ±$5 AND same vendor name (normalized) AND submission date within ±3 days of prior submission
- Fuzzy vendor matching: "Capital Grille" and "Capital Grille - Chicago" treated as same vendor
- When match found: flag appears on expense in approver queue before approval action is available; approver must view the comparison before approving or clearing the flag
- Comparison view shows: both submissions side by side with all fields, differences highlighted, submitter's prior submission history for context
- Approver can: Approve (and log that duplicate was reviewed and cleared), Reject with "Duplicate" reason code, or Escalate to Finance for decision
- Finance can reverse an already-approved duplicate and trigger a payroll adjustment
- All duplicate flag events logged in audit trail with actor and decision

---

## FEAT-005: Finance Dashboard and Liability View

**Summary**: Provide the finance controller with a real-time view of outstanding expense liability by status (pending / approved-not-reimbursed / reimbursed this period) without navigating to a report.

**Persona**: PER-003 (David, Controller)

**Decision this feature serves**: David decides whether to process end-of-month export with known exceptions outstanding. This feature provides the current liability state before he makes that call.

**Business Rules**: BR-010 (reimbursement SLA tracking), BR-011 (real-time liability visibility), BR-012 (month-end close support)

**User Stories**: US-EXPENSE-006, US-EXPENSE-007

**Acceptance Criteria**:
- Dashboard is the default landing screen for finance role
- Shows without clicking into reports: pending total ($), approved-not-yet-reimbursed total ($), current period reimbursed total ($), prior period comparison
- Filters: by team, by date range, by approval status, by category
- SLA breach indicator: any approved expense not reimbursed within 5 business days appears highlighted
- Policy violation flag: any expense submitted but not yet reviewed that matches a policy violation pattern (duplicate, amount over threshold without required approvals, submission past deadline) is surfaced here
- Dashboard loads in 3 seconds on desktop; data no more than 5 minutes stale (near-real-time)
- Drill-down: clicking any total reveals the list of expenses comprising it

---

## FEAT-006: QuickBooks Export

**Summary**: Generate a correctly-mapped CSV export that posts to QuickBooks Online without manual field remapping, with pre-export validation that flags open issues before export is committed.

**Persona**: PER-003 (David, Controller)

**Decision this feature serves**: David decides whether to process end-of-month export with known exceptions. This feature surfaces exceptions before export (not after), so the decision is informed.

**Business Rules**: BR-013 (QuickBooks export format), BR-014 (audit trail for export events)

**User Stories**: US-EXPENSE-006

**Acceptance Criteria**:
- "Export for QuickBooks" generates a CSV with fields mapped to David's configured QuickBooks account codes
- Pre-export validation runs before file is generated: flags any approved expense with missing required fields (category, receipt for amounts ≥$75, GL code), flags any open policy violations, shows count and total of items that will be included vs. excluded
- David can choose to: export with exceptions excluded (flagged in export notes), or resolve exceptions first
- Export file format is fixed and consistent — field order, field names, and encoding never change unless David explicitly reconfigures the mapping
- Export event is logged in audit trail: who ran it, when, how many records, total amount, any excluded items (BR-014)
- QuickBooks Online OAuth integration: David authorizes once; subsequent exports post directly without re-authentication
- Target: export generation + validation < 5 minutes for up to 500 expense records

---

## FEAT-007: Audit Trail

**Summary**: Maintain an immutable, timestamped log of every state change on every expense and every configuration change — exportable to PDF within 5 minutes.

**Persona**: PER-003 (David), PER-004 (Priya)

**Decision this feature serves**: David decides whether a specific expense is sufficiently documented for audit purposes. This feature makes the answer retrievable in under 5 minutes instead of the current 14-hour reconstruction from email.

**Business Rules**: BR-014 (immutable audit trail), BR-015 (7-year data retention)

**User Stories**: US-EXPENSE-007

**Acceptance Criteria**:
- Every expense record has an immutable event log: created, modified, submitted, approved (with approver ID and timestamp), rejected (with reason), escalated, exported, reversed
- Every configuration change (approval threshold updated, user role changed, routing rule modified) logged with actor and timestamp
- No record can be deleted; archive only (archived records excluded from active views but included in audit export)
- Search by: employee name, expense ID, date range, approver name, status
- Audit report for a single expense: displays complete event log with all actors and timestamps, exportable to PDF
- Audit report for a date range: displays all expenses by status with approver chain, exportable to PDF and CSV
- Retrieval time: complete audit trail for a single expense in under 30 seconds; date-range report in under 2 minutes for up to 12 months
- Data retained for 7 years from expense date (BR-015); archived after 2 years of inactivity in active views

---

## FEAT-008: Employee Status Visibility

**Summary**: Show submitters the real-time status of every expense report they have submitted — pending, in review, approved, rejected, or paid — with estimated payment date after approval.

**Persona**: PER-001 (Jordan, Field Sales Rep)

**Decision this feature serves**: Jordan decides whether to follow up with the manager (awkward) or trust the system. This feature eliminates the need for the decision by making status visible at a glance.

**Business Rule**: BR-011 (reimbursement timing SLA)

**User Stories**: US-EXPENSE-008

**Acceptance Criteria**:
- Status visible on home screen widget or notification without opening app: pending count, most recent status change
- Status values: Draft / Submitted / Under Review / Approved / Rejected / Paid
- Push notification on every status change: approved, rejected (with reason), paid (with amount and date)
- Approved status shows: estimated payment date (based on configured SLA — default 5 business days after approval)
- Paid status shows: amount paid, payment date, payroll reference number if available
- Rejected status shows: reason text and next action (resubmit / attach affidavit / contact manager)
- History: complete list of all expenses submitted with status, sortable by date and status

---

## FEAT-009: International Expense Handling

**Summary**: Support expense submission for purchases made in foreign currencies, with exchange rate capture at time of purchase and per diem rate enforcement for international travel.

**Persona**: PER-001 (Jordan), PER-003 (David)

**Decision this feature serves**: Jordan decides whether to submit an international expense and how to categorize it. This feature provides the per diem rate for the destination city at submission time, eliminating the guesswork.

**Business Rules**: BR-007 (international expense handling), BR-013 (export with original and converted amounts)

**User Stories**: US-EXPENSE-003

**Acceptance Criteria**:
- When submitter selects a foreign currency, system shows exchange rate sourced from a public rate at time of purchase (not time of submission)
- Exchange rate source and timestamp displayed to submitter and stored with expense record
- Per diem lookup: submitter selects destination country/city; system shows current GSA rate for that city tier
- If submitted meal amount exceeds per diem for the city, system warns before submission (does not block — policy allows manager override with explanation)
- Export (FEAT-006): international expenses exported with both original currency/amount and USD equivalent at captured rate
- Audit trail (FEAT-007): exchange rate source URL and rate value stored immutably with record

---

## FEAT-010: Missing Receipt Affidavit

**Summary**: Allow submitters to submit a signed affidavit in place of a lost receipt for purchases meeting specific criteria, with the affidavit itself becoming the audit-eligible documentation.

**Persona**: PER-001 (Jordan), PER-002 (Maria)

**Decision this feature serves**: Jordan decides whether to submit without a receipt (knowing the report will be rejected) or use the affidavit process. Maria decides whether to accept the affidavit or require an actual receipt.

**Business Rule**: BR-006 (missing receipt affidavit process)

**User Stories**: US-EXPENSE-002

**Acceptance Criteria**:
- When submitter attempts to submit an expense ≥$75 without a receipt, system offers the affidavit option (not just a block)
- Affidavit is a structured form: expense date, vendor, amount, business purpose, reason receipt unavailable (dropdown: lost / never issued / vendor refused)
- Submitter digitally signs affidavit (typed name with timestamp is sufficient for v1)
- Affidavit stored with expense record as the receipt substitute
- Approver sees affidavit at approval time with a distinct visual indicator (not same display as a receipt)
- Approver can approve an affidavit-supported expense or reject with reason "receipt required"
- Finance can audit all affidavit-supported expenses as a filtered view (for policy compliance review)
- Affidavit usage tracked per submitter: 3+ in a rolling 30-day window triggers a flag to finance (BR-006 exception handling)

---

## FEAT-011: Admin Configuration

**Summary**: Provide a system administrator with a configuration console to manage users, roles, approval routing rules, and system integrations — with all changes logged and previewed before applying.

**Persona**: PER-004 (Priya, IT/Ops Administrator)

**Decision this feature serves**: Priya decides how to configure approval routing and whether to use automated HRIS sync. This feature provides a configuration surface where the consequences of rule changes are previewable before applying.

**Business Rules**: BR-001, BR-002 (threshold configuration), BR-014 (all admin actions logged), BR-015 (deactivate vs. delete)

**User Stories**: None (admin configuration does not generate user stories in the traditional sense — covered through Priya's workflow in workflows.md)

**Acceptance Criteria**:
- User management: add, modify, deactivate users; assign roles (Submitter / Approver / Finance / Admin); assign to approval teams
- Deactivate (not delete) terminates access; expense history preserved; pending expenses reassigned to a backup approver configured at deactivation time
- Role changes take effect immediately; logged in audit trail
- Approval routing: configure rules defining which team goes to which approver, with dollar-threshold overrides; preview shows "if this rule were applied right now, these N pending expenses would route differently"
- Dollar threshold configuration: update BR-001/BR-002 thresholds; system validates that configured thresholds are internally consistent (single approval < dual approval threshold) before saving
- SSO/SAML integration: configure identity provider, test connection, confirm attribute mapping before activation
- QuickBooks field mapping: configure expense category → GL code mapping used by FEAT-006 export
- HRIS sync (optional): configure HRIS connection; system polls for new/terminated employees and provisions/deactivates automatically with admin notification
- All configuration actions logged in audit trail (FEAT-007) with before/after state of the changed configuration

---

## FEAT-012: Mileage Reimbursement

**Summary**: Allow submitters to claim mileage reimbursement by entering trip legs with origin and destination, with automatic rate calculation at the IRS standard mileage rate.

**Persona**: PER-001 (Jordan, Field Sales Rep)

**Decision this feature serves**: Jordan decides whether to claim mileage at the IRS standard rate or submit actual fuel receipts. This feature provides the calculated IRS rate option, which Jordan currently doesn't use because manual calculation is too slow.

**Business Rule**: BR-004 (IRS standard mileage rate for current tax year)

**User Stories**: US-EXPENSE-001 (mileage variant)

**Acceptance Criteria**:
- Mileage entry: origin address, destination address, trip date, business purpose
- Multi-leg support: add multiple legs in a single claim (e.g., home → client office → second client → home)
- System calculates total miles using map distance API; submitter can adjust if calculated distance differs from actual
- Reimbursable amount calculated at current IRS standard mileage rate (updated annually; admin must confirm rate update each January)
- Rate displayed to submitter at entry time with IRS year citation
- No receipt required for mileage claims (mileage log serves as documentation per BR-004)
- Mileage claim stored as a distinct line item type (not a receipt-based expense); exports to QuickBooks with correct GL code for mileage

---

## Traceability Summary

| Story ID | Maps to Feature | Business Rules Referenced |
|----------|----------------|--------------------------|
| US-EXPENSE-001 | FEAT-001, FEAT-002, FEAT-012 | BR-003, BR-004, BR-005 |
| US-EXPENSE-002 | FEAT-002, FEAT-010 | BR-003, BR-006 |
| US-EXPENSE-003 | FEAT-002, FEAT-009 | BR-007, BR-013 |
| US-EXPENSE-004 | FEAT-003 | BR-001, BR-002, BR-010 |
| US-EXPENSE-005 | FEAT-003, FEAT-004 | BR-008 |
| US-EXPENSE-006 | FEAT-005, FEAT-006 | BR-013, BR-014 |
| US-EXPENSE-007 | FEAT-005, FEAT-007 | BR-014, BR-015 |
| US-EXPENSE-008 | FEAT-002, FEAT-003, FEAT-008 | BR-001, BR-010, BR-011 |

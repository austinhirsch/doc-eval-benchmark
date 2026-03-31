# Feature Specifications: Expense Reimbursement Tool

> **Purpose**: Define the product's feature set at a level sufficient to scope engineering effort, establish acceptance criteria, and provide a traceability anchor between business rules and user stories.

---

## Feature Registry

| ID | Name | Priority | Personas | Business Rules | User Stories |
|----|------|----------|---------|---------------|-------------|
| F-001 | Receipt Capture (Mobile) | P0 | Jordan | BR-002 | US-001, US-002 |
| F-002 | Expense Submission Workflow | P0 | Jordan | BR-002, BR-003, BR-004, BR-005, BR-006 | US-001, US-002, US-003 |
| F-003 | Approval Workflow (Single) | P0 | Maria, Jordan | BR-001, BR-006, BR-009 | US-001, US-004, US-008 |
| F-004 | Dual Approval Queue | P0 | Maria, David | BR-001, BR-009 | US-004, US-008 |
| F-005 | Company Card Expense Categorization | P0 | Jordan, David | BR-006 | US-001 |
| F-006 | International Expense Handling | P1 | Jordan, David | BR-005, BR-007 | US-003 |
| F-007 | Duplicate Detection | P0 | Maria, David | BR-008 | US-005 |
| F-008 | Mileage Claim | P1 | Jordan | BR-004 | US-001 |
| F-009 | Reimbursement Status & Notifications | P0 | Jordan, David | BR-010 | US-008 |
| F-010 | Finance Reconciliation & QuickBooks Export | P0 | David | BR-011 | US-006, US-007 |
| F-011 | Admin Configuration Console | P1 | Priya | BR-001, BR-009, BR-011 | — |
| F-012 | Missing Receipt Affidavit Flow | P1 | Jordan, Maria | BR-002 | US-002 |

---

## F-001: Receipt Capture (Mobile)

**Priority**: P0
**Personas**: Jordan (PER-001)
**Business Rules Enforced**: BR-002 (receipt requirement)

### Summary

Mobile-first receipt capture designed to be completed in under 60 seconds from home screen, without requiring the user to open a full expense form. The feature replaces the current "photo → email to self → lose it" workflow. OCR extracts merchant name, amount, date, and currency from the receipt image automatically. Receipts are stored securely and attached to expense line items either immediately or from the draft queue.

### Key Capabilities

- **Camera capture**: 1 tap from app home screen to camera view; 1 tap to capture; auto-crop and enhance
- **OCR auto-fill**: merchant name, date, amount, and currency extracted from image within 3 seconds; fields are editable
- **Receipt library**: captured receipts that haven't been attached to an expense go to a "Receipt Inbox" — not lost even if the user doesn't complete an expense form immediately
- **Upload from gallery**: for receipts already photographed outside the app

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-001 | Jordan — Happy Path Expense Submission | P0 |
| US-002 | Jordan — Missing Receipt / Affidavit | P1 |

### Acceptance Criteria (High Level)

1. Receipt captured and confirmed in under 60 seconds, 3 taps from app home screen
2. OCR correctly extracts amount, merchant name, date, and currency for 85%+ of legible receipts
3. Receipts that fail OCR are saved and the user is prompted to enter fields manually — no receipt is ever silently lost
4. Receipt images are stored at sufficient resolution that the original is legible on a desktop display for audit purposes (minimum 300 DPI or equivalent)
5. Offline capture: receipts can be captured without network connectivity and sync when connectivity is restored

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-002 | Receipt required for expenses ≥$75 | After OCR, if extracted amount ≥$75, the receipt is marked "Required" and the associated expense line item cannot be submitted without it |

---

## F-002: Expense Submission Workflow

**Priority**: P0
**Personas**: Jordan (PER-001)
**Business Rules Enforced**: BR-002, BR-003, BR-004, BR-005, BR-006

### Summary

The primary submission interface for all expense types: individual line items with receipts, mileage claims, per diem claims, and company card categorizations. The workflow guides Jordan from a draft expense to a submitted expense report, enforcing all policy rules inline before submission rather than returning errors after approval.

### Key Capabilities

- **Expense types**: Receipt-based (personal card), Receipt-based (company card), Mileage, Per diem, Cash
- **Smart date validation**: age check against BR-003; 31–60 day warning; 61+ day block
- **Payment method selection**: company card vs. personal card declared per line item (BR-006)
- **Category selection**: pre-configured list mapped to GL codes; "Other" requires a description
- **Business purpose field**: required for all expenses; minimum 10 characters
- **Multi-receipt support**: multiple receipts per line item (e.g., hotel folio + credit card slip)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-001 | Jordan — Happy Path Expense Submission | P0 |
| US-002 | Jordan — Missing Receipt / Affidavit | P1 |
| US-003 | Jordan — International Expense | P1 |

### Acceptance Criteria (High Level)

1. Submitter can create a complete expense report with 3 line items from scratch in under 8 minutes on mobile
2. All applicable policy rules are checked inline; no submission can be made that violates BR-002, BR-003
3. On submission, the system confirms with: "Expense report submitted. Your manager Maria has been notified and will review within 48 hours."
4. Draft reports are auto-saved every 30 seconds; no data is lost if the app is closed mid-entry
5. The submitter sees the exact reimbursement total (for personal card items) before confirming submission

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-002 | Receipt threshold | Block submission of ≥$75 line items without receipt or MRA |
| BR-003 | 30-day deadline | Warning at 31–60 days; block at 61+ days |
| BR-004 | Mileage rate | Auto-calculate at $0.70/mile; flag if submitted miles >15% over map estimate |
| BR-005 | Per diem rates | Warn if meal total exceeds GSA per diem for destination city on that date |
| BR-006 | Card type | Route differently; company card = no reimbursement; personal card = triggers payment |

---

## F-003: Approval Workflow (Single Approval)

**Priority**: P0
**Personas**: Maria (PER-002), Jordan (PER-001)
**Business Rules Enforced**: BR-001, BR-006, BR-009

### Summary

The single-approval path handles all expense reports under $500. The approver (direct manager) receives a notification with full expense context and can approve, reject, or request more information in under 3 taps on mobile. All approval actions are immutably logged.

### Key Capabilities

- **Approval queue**: sorted by submission date (oldest first by default); filterable by amount, category, employee
- **One-screen context**: receipt thumbnail, amount, category, business purpose, submission date, days since submission
- **One-tap approve**: single action to approve the full report
- **Reject with comment**: required text comment when rejecting; predefined rejection reasons + free text
- **Request more info**: puts report in "Awaiting Info" state; notifies submitter with the specific question
- **Conflict of interest check**: automatic routing correction if approver is the submitter (BR-009)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-001 | Jordan — Happy Path Expense Submission | P0 |
| US-004 | Maria — Batch Approval Mobile | P0 |
| US-008 | Cross-Persona End-to-End Handoff | P0 |

### Acceptance Criteria (High Level)

1. Maria can approve or reject any single expense in under 90 seconds on mobile
2. Approver sees receipt image, amount, category, business purpose, and submitter name without tapping into details
3. After approval, Jordan receives push notification within 60 seconds: "Your expense report [#] has been approved by Maria."
4. Rejection requires a comment; the comment is delivered to Jordan immediately via push notification
5. Conflict-of-interest detection fires at routing time, not at approval time — submitter is never left waiting in a broken queue

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-001 | Under $500 = single approval | System routes to direct manager only; no second approver required |
| BR-006 | Company card vs. personal card | Approver sees whether this generates a reimbursement; company card = categorization only |
| BR-009 | No self-approval | System blocks self-approval routing at submission; alternate approver auto-assigned |

---

## F-004: Dual Approval Queue

**Priority**: P0
**Personas**: Maria (PER-002), David (PER-003)
**Business Rules Enforced**: BR-001, BR-009

### Summary

Handles expense reports at or above $500. After the direct manager approves, the report automatically routes to Finance for the second approval. The Finance approver (David) can see the first approver's identity, approval timestamp, and any comments. Neither the manager nor Finance can skip to a final state without both approvals being recorded.

### Key Capabilities

- **Sequential routing**: Manager approval unlocks Finance approval; Finance cannot see the report until Manager has acted
- **Status transparency**: submitter can see "Approval 1 of 2 received from [Name] on [Date]"
- **Second-approver context**: Finance sees full history including first-approver comments
- **Escalation if stalled**: automatic reminder to second approver at T+24 hours if no action; escalation to Finance Director at T+48 hours

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-004 | Maria — Batch Approval Mobile | P0 |
| US-008 | Cross-Persona End-to-End Handoff | P0 |

### Acceptance Criteria (High Level)

1. Reports ≥$500 automatically route to Finance after manager approval — no manual routing step required
2. Finance approver sees: submitter name, report total, line items, receipts, first approver name and date, and any comments
3. Submitter is notified at each stage: manager approved, finance review in progress, finance approved
4. Stalled second approval (>24 hours) triggers automated reminder to Finance; Finance Director escalation at 48 hours
5. No expense ≥$500 can reach "Approved" status with only one approval recorded

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-001 | $500+ requires dual approval | Enforced at routing; cannot be bypassed by either approver |
| BR-009 | No conflict of interest | Applied to both approvers independently; Finance cannot approve if conflict exists |

---

## F-005: Company Card Expense Categorization

**Priority**: P0
**Personas**: Jordan (PER-001), David (PER-003)
**Business Rules Enforced**: BR-006

### Summary

Company card expenses need categorization and receipt attachment for accounting purposes but do not generate reimbursements. This feature provides a streamlined workflow for employees who pay with a company card: simpler than the personal card submission flow, with the same categorization requirements and the same 30-day deadline.

### Key Capabilities

- **No reimbursement total displayed**: company card submissions show $0.00 in the reimbursement column
- **Same receipt requirements**: BR-002 receipt threshold applies equally
- **Bulk categorization**: David can recategorize multiple company card expenses at month-end if employees miscategorized
- **Category-to-GL mapping**: Finance configures the mapping; employees select from category labels

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-001 | Jordan — Happy Path (company card path) | P0 |
| US-006 | David — Monthly QuickBooks Export | P0 |

### Acceptance Criteria (High Level)

1. Employee selecting "Company Card" sees no reimbursement total — just a category, receipt attachment, and business purpose
2. Company card expenses that haven't been categorized within 30 days trigger a reminder to the employee and manager
3. David can bulk-recategorize up to 25 line items at once from the Finance reconciliation view
4. Company card expenses appear in the QuickBooks export with the correct GL code, not as reimbursements

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-006 | Company card = no reimbursement | Company card line items excluded from reimbursement payment; included in GL categorization |

---

## F-006: International Expense Handling

**Priority**: P1
**Personas**: Jordan (PER-001), David (PER-003)
**Business Rules Enforced**: BR-005, BR-007

### Summary

Handles non-USD expense submission with automatic currency conversion, international per diem rates from the State Department DSSR, and Finance review of conversion variances. Reduces the friction of international travel reimbursements, which currently have a significantly higher rejection and rework rate.

### Key Capabilities

- **Currency selection**: dropdown of 50+ currencies; original amount and currency stored alongside USD equivalent
- **Auto-conversion**: Federal Reserve H.10 daily rate for the expense date; displayed to submitter
- **International per diem lookup**: destination country + city → State Department DSSR rate
- **Variance flagging**: if submitter-entered USD differs from auto-converted by >$2.00, flagged for Finance review

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-003 | Jordan — International Expense | P1 |

### Acceptance Criteria (High Level)

1. Submitter can select a foreign currency, enter the original amount, and see the system-calculated USD equivalent before confirming
2. The USD conversion rate and source (Federal Reserve H.10) are shown to the submitter and stored on the record for audit purposes
3. Variances >$2.00 between system conversion and submitter entry are flagged and routed to Finance before approval can proceed
4. International per diem rates for the destination are auto-populated and compared against actual meal expenses

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-005 | Per diem by destination | Auto-lookup of State Department DSSR rates for international destinations |
| BR-007 | Foreign currency conversion | Auto-convert at Federal Reserve H.10 rate; flag variances >$2.00 |

---

## F-007: Duplicate Detection

**Priority**: P0
**Personas**: Maria (PER-002), David (PER-003)
**Business Rules Enforced**: BR-008

### Summary

Automated detection of potential duplicate expense submissions to prevent double-payment. Detection runs at submission time (not at approval time) so that approvers never see a duplicate as a fresh item — they see it as a flagged item requiring resolution.

### Key Capabilities

- **Fuzzy vendor matching**: 80% similarity threshold using normalized vendor name comparison
- **Amount match**: within $0.01
- **Date tolerance**: ±1 calendar day
- **Side-by-side review UI**: both suspected duplicates shown with differences highlighted
- **Resolution actions**: submitter withdraws one; submitter confirms both are distinct (triggers manager override)
- **Override audit trail**: all duplicate overrides logged with actor and reason (BR-011)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-005 | Maria — Flagging a Duplicate Expense | P0 |

### Acceptance Criteria (High Level)

1. Duplicate detection runs within 5 seconds of submission and before the report enters the approval queue
2. Both suspected duplicates are placed in "Duplicate Review" status — neither proceeds to the approval queue until resolved
3. The notification to the submitter specifies both expense line items: amounts, dates, vendor names
4. Manager override of a confirmed duplicate requires a text reason (minimum 30 characters) that is permanently attached to both records

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-008 | Duplicate detection criteria | Fuzzy vendor match (80%), amount within $0.01, date within ±1 day triggers flag |

---

## F-008: Mileage Claim

**Priority**: P1
**Personas**: Jordan (PER-001)
**Business Rules Enforced**: BR-004

### Summary

Dedicated workflow for personal vehicle mileage reimbursement. Replaces the spreadsheet-and-memory approach Jordan currently uses. Auto-calculates reimbursable amount based on the IRS standard mileage rate, with map-based route estimation to catch gross errors.

### Key Capabilities

- **Origin/destination entry**: address autocomplete; map preview of route
- **Auto-calculate**: miles × $0.70/mile (configurable annually by Admin per BR-004 update)
- **Over-mileage flag**: if submitted miles >15% over map estimate, flag for manager attention
- **Recurring routes**: Jordan can save common routes (e.g., "Office → Airport") for one-tap entry

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-001 | Jordan — Happy Path (mileage line item) | P0 |

### Acceptance Criteria (High Level)

1. Mileage claim entry (origin, destination, miles, purpose) completes in under 90 seconds on mobile
2. Reimbursable amount is calculated automatically and displayed before submission
3. No receipt is required for mileage claims (per IRS Publication 463; mileage log or address entry serves as substantiation)
4. Mileage rate is configurable by Admin without a software deployment; change is logged in admin audit trail

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-004 | IRS standard mileage rate ($0.70/mile for 2025) | Auto-calculate; flag if submitted miles >15% over map estimate |

---

## F-009: Reimbursement Status and Notifications

**Priority**: P0
**Personas**: Jordan (PER-001), David (PER-003)
**Business Rules Enforced**: BR-010

### Summary

Real-time status visibility for submitters at every stage of the expense lifecycle. Replaces the current "submit and wait in silence" experience with proactive notifications and a status timeline. Also includes David's reimbursement marking workflow and the SLA tracking system.

### Key Capabilities

- **Status states**: Draft → Submitted → Pending Approval → Approved (or Rejected / Awaiting Info) → Reimbursement Scheduled → Reimbursed
- **Push notifications**: at each state transition, submitter receives a push notification
- **Expected reimbursement date**: displayed after final approval, calculated based on payroll schedule
- **SLA tracking**: system tracks time from final approval; T+4 business day reminder to Finance; T+5 escalation to Finance Director
- **David's marking workflow**: Finance marks expenses as reimbursed (linked to payroll run or ACH transaction ID)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-008 | Cross-Persona End-to-End Handoff | P0 |

### Acceptance Criteria (High Level)

1. Submitter sees current status of every expense report on the app home screen without tapping into the report
2. Notification is sent within 60 seconds of any status change (approval, rejection, comment, reimbursement)
3. After final approval, the submitter sees: "Expected reimbursement: [specific date] via [payroll/ACH]"
4. If the SLA is breached (T+5 business days without reimbursement marking), Finance Director receives an automated escalation

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-010 | 5-business-day reimbursement SLA | Automated tracking; T+4 reminder; T+5 escalation |

---

## F-010: Finance Reconciliation and QuickBooks Export

**Priority**: P0
**Personas**: David (PER-003)
**Business Rules Enforced**: BR-011

### Summary

Month-end export workflow that transforms approved expense data into a QuickBooks-compatible format (IIF or CSV with GL code mapping). Includes pre-export validation to surface errors before they enter QuickBooks, and a compliance report generator for audit use.

### Key Capabilities

- **Pre-export validation**: checks for unresolved duplicate flags, uncategorized expenses, missing GL mappings — errors listed before export fires
- **QuickBooks export format**: configurable as IIF (QuickBooks Desktop) or CSV (QuickBooks Online); GL account codes mapped by David via admin console
- **Date range filtering**: export by month, quarter, or custom date range
- **Prior-month handling**: expenses submitted in one month but approved in the next are attributed to approval date by default; configurable to submission date
- **Compliance report**: parameterized by employee, department, date range, category; generates PDF or CSV; includes full audit trail per expense
- **Export history**: every export is logged with timestamp, actor, line item count, and total amount

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-006 | David — Monthly QuickBooks Export | P0 |
| US-007 | David — Compliance Report / Audit Trail | P0 |

### Acceptance Criteria (High Level)

1. David can run the month-end export in under 10 minutes including pre-validation review
2. Pre-validation errors are presented as a numbered list with the expense ID, issue description, and a link to resolve
3. Export produces a file importable into QuickBooks Online without manual transformation
4. Compliance report for a single employee's full-year history generates in under 2 minutes
5. All exports are logged per BR-011; David can retrieve any prior export from the export history

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-011 | Audit trail and 7-year retention | All records immutably stored; export history retained; data cannot be deleted via UI |

---

## F-011: Admin Configuration Console

**Priority**: P1
**Personas**: Priya (PER-004)
**Business Rules Enforced**: BR-001, BR-009, BR-011

### Summary

Self-service admin interface for Priya to configure and maintain the system without vendor support. All configuration changes are immediately effective and logged in an admin audit trail. No software deployment required for policy updates (e.g., annual mileage rate update, approval threshold changes).

### Key Capabilities

- **User management**: create, deactivate, role assignment; CSV bulk import; SCIM 2.0 integration (optional)
- **Approval routing**: visual rule builder; rules based on submitter department, expense amount, expense category
- **Expense categories**: create/edit/deactivate; GL code mapping per category
- **Policy thresholds**: approval dollar thresholds (BR-001), mileage rate (BR-004), receipt threshold (BR-002); Finance Director approval required for threshold changes
- **Per diem configuration**: import or manually set per-diem rates by country/city
- **Admin audit log**: all config changes with actor, timestamp, before/after values; exportable as CSV

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| — | Priya — System configuration (no specific user story; covered via workflows.md) | P1 |

### Acceptance Criteria (High Level)

1. Priya can deprovision a terminated employee in under 5 actions from the admin console; access revoked within 60 seconds
2. Approval routing rule changes take effect immediately for new submissions; in-flight submissions (already submitted, not yet approved) are not retroactively re-routed
3. Annual mileage rate update (e.g., January 1) requires 1 field update and 1 confirmation click; no software deployment
4. Admin audit log captures every config change; Finance Director can export the log as CSV directly from the Reports section
5. Priya receives an error notification (not a silent failure) if a SCIM sync or CSV import partially fails; partial imports are rolled back

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-001 | Approval thresholds | Configurable by Admin with Finance Director approval; change logged |
| BR-009 | Conflict of interest routing | Alternate approver assignment for special cases (e.g., CEO) configurable by Admin |
| BR-011 | Audit trail | All admin actions logged immutably; Admin cannot delete own log entries |

---

## F-012: Missing Receipt Affidavit Flow

**Priority**: P1
**Personas**: Jordan (PER-001), Maria (PER-002)
**Business Rules Enforced**: BR-002

### Summary

When a receipt is lost or unavailable for an expense at or above $75, the submitter can complete a Missing Receipt Affidavit (MRA) as a documented substitute. The MRA is an in-app form that produces a structured record rather than an unstructured text note.

### Key Capabilities

- **MRA form fields**: vendor name, location, date, amount, business purpose, reason receipt is unavailable, statement of accuracy
- **MRA routing**: requires explicit manager sign-off at approval (separate checkbox from general approve)
- **Amounts $200+**: MRA routed to Finance for additional review before manager approval completes
- **MRA record**: permanently attached to the expense line item; visible in audit trail

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|---------|
| US-002 | Jordan — Missing Receipt / Affidavit | P1 |

### Acceptance Criteria (High Level)

1. MRA form is accessible from the expense line item when no receipt is attached; link appears only when amount ≥$75
2. MRA submission does not block the expense report from being submitted — it progresses into the approval queue with a clear "MRA submitted" indicator
3. Approver sees an explicit acknowledgment checkbox: "I confirm this Missing Receipt Affidavit is sufficient documentation for this expense."
4. MRA records are treated as audit-equivalent to receipts for the purposes of BR-011 data retention

### Business Rules Applied

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-002 | Receipt required ≥$75; MRA as exception | MRA form triggers when receipt absent for ≥$75 expense; manager explicit sign-off required |

---

## Traceability Summary

### Feature → Business Rule

| Feature | Business Rules |
|---------|---------------|
| F-001 | BR-002 |
| F-002 | BR-002, BR-003, BR-004, BR-005, BR-006 |
| F-003 | BR-001, BR-006, BR-009 |
| F-004 | BR-001, BR-009 |
| F-005 | BR-006 |
| F-006 | BR-005, BR-007 |
| F-007 | BR-008 |
| F-008 | BR-004 |
| F-009 | BR-010 |
| F-010 | BR-011 |
| F-011 | BR-001, BR-009, BR-011 |
| F-012 | BR-002 |

### Feature → Persona

| Feature | Personas |
|---------|---------|
| F-001 | Jordan |
| F-002 | Jordan |
| F-003 | Jordan, Maria |
| F-004 | Maria, David |
| F-005 | Jordan, David |
| F-006 | Jordan, David |
| F-007 | Maria, David |
| F-008 | Jordan |
| F-009 | Jordan, David |
| F-010 | David |
| F-011 | Priya |
| F-012 | Jordan, Maria |

---

## Related Documents

- [personas.md](personas.md) — Persona definitions
- [business_rules.md](business_rules.md) — Rules these features enforce
- [user_stories.md](user_stories.md) — Stories these features address
- [workflows.md](workflows.md) — Workflows these features participate in

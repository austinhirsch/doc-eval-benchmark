# User Personas: Expense Reimbursement Tool

> **Purpose**: Define the four primary users of the expense reimbursement system with enough specificity to drive design, engineering, and RBAC decisions.

---

## Persona Registry

| ID | Name | Role | System Role | Primary Device | RBAC Status |
|----|------|------|-------------|----------------|-------------|
| PER-001 | Jordan | Sales Rep / Field Employee | Submitter | Mobile | Complete |
| PER-002 | Maria | Department Manager | Approver | Mobile + Desktop | Complete |
| PER-003 | David | Finance Manager | Finance | Desktop | Complete |
| PER-004 | Priya | IT Administrator | Admin | Desktop | Complete |

---

## PER-001: Jordan

**ID**: PER-001
**Role**: Sales Representative / Field Employee
**System Role**: Submitter

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 26–40 |
| Tech Comfort | High — lives on iPhone, uses Slack/Salesforce daily |
| System Usage | 3–5 times per week (on travel weeks, daily) |
| Primary Device | Mobile (iPhone) — 80% of interactions; Desktop for monthly summaries |

### Goals

1. **Primary Goal**: Get reimbursed within 5 business days of submitting an expense report
2. **Secondary Goal**: Never lose a receipt or have a submission kicked back for missing documentation
3. **Hidden Goal**: Avoid the awkward follow-up email to his manager asking whether she's seen it yet

### Pain Points

1. Takes a photo of a receipt at dinner, emails it to himself, forgets about it for 3 days, then can't find it in email
2. Has to ask Maria whether she approved last month's report — always feels like begging
3. Had a $400 client dinner in Mexico City 8 weeks ago that still hasn't been reimbursed; he's stopped talking about it

### Quote

> "I'm basically giving the company an interest-free loan every time I go on a trip. I just want to know it's been received and when I'll see the money."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Capture receipt at point of purchase | 3–8x per trip | Critical | Email to self or paper |
| Submit expense report | 2–4x per month | Critical | Email + PDF form |
| Check reimbursement status | Weekly during active reports | High | Ask Maria directly |
| Submit mileage claim | 1–3x per week | Medium | Spreadsheet or memory |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create expense report | Yes | No | Own expenses only |
| Submit expense report | Yes | No | Triggers approval queue |
| Edit expense report (draft) | Yes | No | Cannot edit after submission |
| Edit expense report (submitted, not yet approved) | Yes | No | Resets to draft, notifies approver |
| Delete expense report (draft) | Yes | No | |
| Delete expense report (submitted) | No | — | Must request withdrawal |
| View own expense reports (all statuses) | Yes | No | |
| View other employees' expense reports | No | — | |
| Approve expense reports | No | — | Approver role only |
| Export to QuickBooks | No | — | Finance role only |
| Configure approval routing | No | — | Admin role only |
| View company-wide expense data | No | — | Finance/Admin only |
| Submit expense on behalf of another employee | No | — | Manager role only |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Submit now vs. wait and batch receipts | After each expense | Current total, trip end date, submission deadline (BR-003) | Missing 30-day window means personal loss; batching too long risks lost receipts | Judgment; often waits and loses receipts |
| Personal card vs. company card — did I grab the right one? | At point of purchase | Which card was used | Wrong categorization delays approval by 3–5 days while finance corrects | Checks wallet, sometimes guesses from memory |
| Is this amount within policy — will it get flagged? | Before submitting | Per-meal limits, per diem rates, approval thresholds | Amounts over $500 trigger dual approval chain — delays reimbursement by 5–7 additional days | Doesn't know — submits and hopes |
| Does this foreign transaction need a currency note? | On international trips | Exchange rate at time of purchase | Missing conversion documentation causes finance rejection, adds 1-week delay | Tries to remember exchange rate; often wrong |
| Should I submit a missing receipt affidavit? | When receipt is lost | Whether vendor can re-issue | Affidavit process adds 2–3 days; missing receipt above $75 blocks reimbursement entirely | Emails vendor hoping for re-issue |

### Triggers (what causes Jordan to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Standing outside a restaurant with receipt in hand, Uber arriving in 8 minutes | Immediate (sub-60 seconds) | After client dinner, phone in one hand, receipt in other, needs to capture before losing it | Receipt captured in <3 taps, confirmed, can pocket receipt or discard |
| Sitting at airport gate, 45-minute layover, reviewing week's expenses before flight | Medium (30 minutes) | Has time, wants to submit before trip closes, Wi-Fi available | Submit complete expense report for the week |
| Receives email: "Your reimbursement for $312.40 is pending — manager approval needed" | Medium (check status) | At desk or on phone, curious why it's taking long | See current status, see who has it, see if action needed from Jordan |
| It's the 28th of the month — payroll closes in 3 days | High (3-day window) | Realizes hasn't submitted expenses from last 3 weeks | Submit everything before payroll cutoff to catch current pay period |
| Maria sends a rejection or comment | Immediate | Push notification arrives | Read the comment, fix the issue, resubmit within 10 minutes |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Capture receipt at point of purchase | 60 seconds maximum | Leaving venue, Uber waiting, next meeting starting | 3 taps from home screen to confirmed capture; OCR auto-fills merchant, amount, date |
| Submit full expense report | 8 minutes | Between meetings, on airport Wi-Fi | One-screen summary with inline editing; no multi-page wizard |
| Check status of pending report | 30 seconds | Between calls, quick phone check | Status visible on home screen without tapping into report |
| Respond to approver rejection/comment | 10 minutes | Wants to fix before Maria forgets context | Inline comment + fix + resubmit in one flow |
| Submit mileage claim | 90 seconds | At car before entering next meeting | Map-based entry or start/end address — no manual calculation |

### Before & After the App

- **Before**: Jordan leaves a client dinner at Mastro's Steakhouse. He takes a photo of the $178.50 receipt with his phone's camera app. He emails it to himself with the subject "EXPENSE — Mastro's 3/14." Three days later, he searches his email for "EXPENSE," downloads the attachment, fills out the company's Excel expense form, calculates the total manually, attaches 4 receipt images as separate JPEGs, and emails it to Maria with the subject "Expense Report — week of 3/11." He has no confirmation it was received. 18 days later, a reimbursement of $312.40 appears in his paycheck with no explanation of what's included.
- **Uses app**: Captures receipt in real-time; submits report; receives status notifications at each stage.
- **After**: After approval, Jordan sees a push notification: "Your expense report #47 ($312.40) has been approved. Reimbursement expected by [date]." He doesn't email anyone. He doesn't check in with Maria.
- **Integration implication**: App must integrate with company payroll system to surface reimbursement timing. Push notifications required. Deep-link from notification directly to report status.

### How They Measure Their Own Success

- Jordan's manager (Maria) evaluates him on revenue attainment, pipeline coverage, and activity metrics — not expense compliance. But expense submission timeliness affects Jordan's personal cash flow and his relationship with Maria.
- Jordan measures himself on: days-to-reimbursement (target: ≤5 business days from submission to payment), zero rejected submissions per quarter, and zero out-of-pocket carry time over 14 days.
- His VP of Sales evaluates the team on T&E spend as a percentage of revenue; Jordan knows his expenses are visible and wants to stay within norms without thinking about it constantly.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Capturing receipt at point of purchase (standing outside venue) | 60 seconds total, 3 taps maximum | Takes photo with camera app instead, emails to himself — receipt enters the lost-receipt pipeline. Churn trigger: if this happens 3 times, Jordan reverts entirely to email-and-hope. |
| Submitting report between meetings (phone, 8 minutes) | App load: 2 seconds; form completion: 6 minutes; confirmation: <30 seconds | Closes app, tells himself "I'll do it later" — typically delays 4–7 days, misses payroll cutoff |
| Waiting for reimbursement with no status update | 7 calendar days without a status change notification | Sends awkward email to Maria; if no response within 2 business days, escalates to HR or payroll |

### Churn Triggers

- Receipt capture requires more than 3 taps → reverts to camera app + email
- Reimbursement takes more than 14 business days → stops trusting the tool, escalates to manager
- A submission gets rejected without an explanation → calls Maria instead of using the comment thread

---

## PER-002: Maria

**ID**: PER-002
**Role**: Department Manager (Sales Team)
**System Role**: Approver

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 32–50 |
| Tech Comfort | Medium — uses email, Salesforce, Slack; not a power user of financial tools |
| System Usage | 3–5x per week; spikes at month-end |
| Primary Device | Mobile (approvals on the go) + Desktop (detailed review) |

### Goals

1. **Primary Goal**: Keep her team members reimbursed on time without spending more than 20 minutes per week on expense approvals
2. **Secondary Goal**: Never approve a fraudulent or non-compliant expense that creates an audit finding
3. **Hidden Goal**: Not be the reason her direct reports are waiting 3 weeks to be paid — she hates the awkward follow-up conversations

### Pain Points

1. Receives 4–8 expense emails per week from direct reports with attachments in inconsistent formats
2. Has to respond to "did you get my expense report?" messages from Jordan roughly twice per month
3. Approved a $600 dinner expense last year that turned out to be a duplicate — the audit finding was attributed to her

### Quote

> "I don't need another inbox. I need a queue I can clear in 10 minutes while I'm waiting for a flight."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Review and approve expense reports | 10–15 approvals per week | High | Email + manual spreadsheet check |
| Flag suspicious or duplicate expenses | 1–3x per month | Critical | None — relies on memory |
| Approve expenses for direct reports | Daily on travel weeks | High | Email |
| Delegate approvals when OOO | 2–4x per year | High | Email to another manager |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View pending approvals queue | Yes | No | Own direct reports only |
| Approve single expense (under $500) | Yes | No | BR-001 |
| Approve dual-approval expense (first leg, $500+) | Yes | No | Triggers second approver |
| Reject expense with comment | Yes | No | Notifies submitter immediately |
| Request more information from submitter | Yes | No | Puts report in "Awaiting Info" state |
| Approve own expenses | No | — | BR-009: conflict of interest |
| View direct reports' expense history (all time) | Yes | No | |
| View expenses of non-direct-report employees | No | — | Cannot cross team boundaries |
| Override policy limit (e.g., approve $900 meal) | No | Finance Director approval | Exception process — BR-001 |
| Export to QuickBooks | No | — | Finance role only |
| Configure approval routing | No | — | Admin role only |
| Delegate approval authority (temp, OOO) | Yes | No | Must be same tier or above; logged in audit trail |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Approve, reject, or request more info | 10–15x per week | Receipt present, amount within policy, category correct, no duplicate | Approving fraud creates audit finding under SOX 302; rejecting valid expense damages team morale | Email review + memory check |
| Escalate to second approver (amount ≥$500) | 2–4x per month | Expense total, business purpose, receipts | Not escalating when required = policy violation; audit finding | Checks policy document (usually can't find it) |
| Flag as potential duplicate | 1–3x per month | Prior submissions from same person, similar amounts | Missing a duplicate = approving the same expense twice = audit finding | Memory only — no system support |
| Delegate during OOO | 4–8x per year | Who is available, what authority level is needed | Expenses pile up, employees miss payroll cutoff; wrong delegate = unauthorized approvals | Email to another manager |
| Override per-meal limit for special circumstances | 1–2x per quarter | Business reason, who attended, approval authority required | Override without proper documentation = audit finding; denying valid client dinner = damaged deal | Emails finance to ask |

### Triggers (what causes Maria to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Push notification: "3 expense reports pending your approval" | Medium — same day | Between meetings, phone in hand, 10 minutes available | Clear queue without reading email |
| Jordan asks in Slack: "Hey, did you get my expense report?" | Immediate social pressure | Maria is mid-task, feels bad | Find Jordan's report, approve or comment in under 2 minutes |
| Monthly manager reminder: "Month-end in 3 days — 5 reports pending" | High (deadline-driven) | End of month, Maria has backlog | Clear entire backlog in one 20-minute session |
| Notification: "Expense flagged as potential duplicate — review required" | High (compliance) | Any context | Review both submissions, decide within 24 hours |
| Finance team asks why Jordan's report from 3 weeks ago isn't approved | High (escalation) | Finance contacts Maria directly | Find and resolve the stalled item |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Single expense approval (mobile) | 90 seconds | Between meetings, in a hallway | All context on one screen: receipt thumbnail, amount, category, business purpose. One-tap approve. |
| Batch approval (5 pending reports, mobile) | 8 minutes | Airport gate, departure in 10 minutes | List view with swipe-to-approve; bulk action for reports under $200 with valid receipts |
| Investigating a flagged duplicate | 10 minutes | At desk, focused | Side-by-side view of both submissions with diffs highlighted |
| Rejection with comment | 3 minutes | Mobile or desktop | Inline comment with pre-built rejection reasons; submitter notified immediately |

### Before & After the App

- **Before**: Maria receives an email from Jordan with subject "Expense Report — week of 3/11" and 4 JPEG attachments. She opens each attachment, squints at the receipt photos, checks that totals match the Excel form, and does a mental check for duplicates. She replies "Approved" and forwards the email to finance@company.com. She has no record of what she approved. If finance has a question 2 weeks later, she searches her Sent folder.
- **Uses app**: Receives push notification, taps through approval queue, approves or rejects with one tap or a comment, done.
- **After**: Maria's approval triggers automatic notification to Jordan and routes the expense to David's reconciliation queue. Maria has a searchable audit trail of every approval she's made.
- **Integration implication**: Must integrate with Maria's existing notification channel (email and/or mobile push). Approval must create an immutable record with timestamp and approver identity for SOX audit trail.

### How They Measure Their Own Success

- Maria's VP measures her on team revenue attainment, sales team retention, and indirect metrics like "does her team complain to HR?" Expense approval speed is not a measured KPI, but team satisfaction surveys mention it.
- Maria measures herself on: zero audit findings attributable to her approvals, zero direct reports missing a payroll cycle due to her approval backlog, and time-in-queue for expense approvals under 48 hours.
- Secondary: she tracks how often she has to ask finance "what's the policy on this?" — her target is to need that answer less than once per month.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Mobile approval between meetings | App load: 3 seconds; approval action: 2 taps maximum | Closes app, plans to "do it later" — typically delays 1–2 business days, Jordan misses payroll |
| Investigating a flagged duplicate (at desk) | 5 minutes to get full context | Approves it anyway to clear queue — duplicate gets through; audit risk |
| Finding policy information during approval | 60 seconds to find the policy | Approves based on judgment — risk of non-compliant approval |

### Churn Triggers

- If approving an expense requires more than 3 taps on mobile → reverts to email approvals
- If the system sends more than 5 notifications per day → turns off notifications → misses urgent items
- If an approval she made is reversed by finance without explanation → stops trusting the tool

---

## PER-003: David

**ID**: PER-003
**Role**: Finance Manager
**System Role**: Finance

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 35–55 |
| Tech Comfort | High — expert in QuickBooks, Excel, financial reporting |
| System Usage | Daily for reconciliation; monthly spikes at close |
| Primary Device | Desktop — all meaningful work happens here |

### Goals

1. **Primary Goal**: Complete monthly expense reconciliation in under 2 hours (currently 6 hours manual)
2. **Secondary Goal**: Zero unexplained variances when expenses hit the general ledger
3. **Hidden Goal**: Never be surprised by an audit finding — he wants the documentation to be airtight before anyone asks

### Pain Points

1. Receives a folder of email forwards from Maria and other managers at month-end, each in a different format
2. Manually re-enters expense data into QuickBooks — typos cause reconciliation errors he has to hunt down
3. Has no way to run a compliance report on demand — if auditors ask, he builds a spreadsheet from scratch

### Quote

> "Every month-end I spend 6 hours reconciling expenses that should take 20 minutes if the data were clean coming in."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Monthly expense reconciliation | Monthly | Critical | Email + Excel + QuickBooks manual entry |
| QuickBooks export / import | Monthly | Critical | Manual CSV creation |
| Compliance audit report | Quarterly or on demand | High | Build from scratch each time |
| Duplicate detection and resolution | Monthly | High | Excel VLOOKUP across multiple sheets |
| Review and approve high-value expenses (second approver, $500+) | 2–4x per month | High | Email |
| Configure expense categories mapping to GL codes | Quarterly or as needed | Medium | Email to IT |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View all expense reports (all employees, all statuses) | Yes | No | Company-wide visibility |
| Export approved expenses to QuickBooks format | Yes | No | Triggered at month-end or on demand |
| Run compliance and audit reports | Yes | No | |
| Approve second-leg of dual-approval expenses ($500+) | Yes | No | BR-001 |
| Reject expense after manager approval (compliance issue) | Yes | No | Rare; creates audit log entry |
| Override duplicate flag (approve with explanation) | Yes | No | Creates permanent audit note |
| Configure GL account code mappings | Yes | No | |
| Adjust reimbursement amounts | Yes | Finance Director approval | Requires documented reason |
| Mark expenses as reimbursed (post-payroll) | Yes | No | Updates employee-visible status |
| View employee bank account / payment details | No | — | Payroll system access only |
| Configure approval routing rules | No | — | Admin (Priya) role only |
| Create or deactivate user accounts | No | — | Admin (Priya) role only |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Accept or reject month-end export (are the numbers clean?) | Monthly | All approved expenses, GL mapping, no unresolved flags | Exporting bad data to QuickBooks creates a reconciliation error that takes 4+ hours to trace and fix | Manual spot-check of 3–5 random line items |
| Approve second leg of dual-approval expenses ($500+) | 2–4x per month | Business purpose, receipt, first-approver identity, policy compliance | Approving non-compliant expense = audit finding; rejecting valid business expense = damaged manager relationship | Email review |
| Classify an ambiguous expense category | 3–8x per month | Expense description, vendor, amount | Wrong GL code classification = financial restatement risk | Judgment call; emails manager to ask |
| Confirm or override a duplicate flag | 1–3x per month | Both suspected duplicates, amounts, dates, vendors | Clearing a real duplicate = paying twice; falsely blocking a real expense = delaying a valid reimbursement | VLOOKUP comparison in Excel |
| Decide whether an international expense is compliant with per diem | 1–4x per month | Country, date, GSA per diem rate, receipts submitted | Non-compliant per diem = IRS accountable plan risk for the company | Looks up GSA table manually |

### Triggers (what causes David to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| It's the 1st of the month — time to close last month's expenses | High (deadline) | At desk, QuickBooks open in another window | Export clean data, import to QuickBooks, close books |
| Notification: "Expense $847.50 flagged for second approval — your action required" | Same-day | At desk or mobile | Review, approve or reject, done in under 5 minutes |
| Auditor requests 12-month expense history for specific employee | Urgent (external) | Auditor has emailed; David has 24 hours | Run report, export, send — without building from scratch |
| Duplicate flag triggered on a $400 submission | Same-day | Routine check | Review both submissions, resolve within 1 business day |
| Finance Director asks for T&E spend by department, last quarter | 24 hours | Planning cycle | Pull report without manual data assembly |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Month-end export to QuickBooks | 2 hours target (current: 6 hours) | Books must close by 5th of following month | One-click export with pre-validation; errors listed before export, not discovered after |
| Second-approval review (dual-approval expense) | 5 minutes | Not David's primary job; needs to keep moving | Single screen: receipt, amount, business purpose, first approver, policy check. Approve/reject in 2 clicks. |
| Compliance report generation | 15 minutes | Auditor is waiting; every hour of delay is friction | Parameterized report: employee, date range, category; auto-generated PDF |
| Resolving a duplicate flag | 10 minutes | Needs full context to make good decision | Side-by-side view: both submissions, highlighting differences in amount/date/vendor |

### Before & After the App

- **Before**: On the 2nd of each month, David opens his email and searches for all forwards from Maria and 3 other managers labeled "Expense Report." He finds 22–35 emails with attachments in various formats. He opens each one, manually types each line item into a QuickBooks import spreadsheet, checks categories against the GL mapping document (a Word file he maintains), and scans for obvious duplicates using VLOOKUP. This process takes approximately 6 hours. He finds errors in 10–15% of line items. He emails submitters to correct category mistakes. The corrected reports sometimes don't arrive until the 7th or 8th, pushing his close past the target.
- **Uses app**: Runs monthly export on the 2nd; pre-validation catches errors before export; reviews flagged items; exports clean CSV to QuickBooks.
- **After**: David imports the CSV into QuickBooks, maps 2–3 ambiguous categories manually, and closes expenses in under 90 minutes total. The system has already applied GL code mappings for all categories David configured.
- **Integration implication**: Must export a QuickBooks-compatible CSV or direct API push. GL account code mapping must be configurable by David. Export must be filterable by date range, status, department, and employee.

### How They Measure Their Own Success

- David's manager (Finance Director) evaluates him on: books-closed-by date (target: 5th of following month), audit findings attributable to expense management (target: zero), and variance between expense system totals and QuickBooks reconciled totals (target: $0 unresolved variance).
- David measures himself on: time-to-close for expenses (target: under 2 hours on month-end day), number of QuickBooks import errors per month (target: 0), and number of open duplicate flags at month-end (target: 0).

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Month-end export (at desk, deadline pressure) | Export must complete in under 5 minutes with a clean pre-validation pass | If validation errors are numerous (>10), David exports to Excel and manually fixes — re-introduces the problem the tool was meant to solve |
| Building a compliance report (auditor waiting) | Report must generate in under 2 minutes | If report takes longer or requires manual filtering, David pulls data directly from the database (if IT will help him) or builds an Excel pivot — tool is bypassed |
| Resolving a duplicate flag (5 items in queue) | 10 minutes maximum to resolve all 5 | Approves all flagged items with a note "reviewed — no duplicate found" to clear the queue — real duplicates may slip through |

### Churn Triggers

- If month-end export produces errors that require manual correction in QuickBooks → reverts to manual CSV process immediately
- If compliance reports require more than 3 parameter settings to generate → builds his own Excel template
- If GL code mapping cannot be maintained by David himself (requires IT ticket) → the tool becomes a dependency, not an asset

---

## PER-004: Priya

**ID**: PER-004
**Role**: IT Administrator / Operations
**System Role**: Admin

> **Framework note**: This persona is not named in the product brief. The brief describes three user groups. However, any deployed software tool requires an administrator to configure approval routing, manage user accounts, set expense categories, and maintain system health. Priya represents this role — discovered from first principles, not from the brief.

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 28–45 |
| Tech Comfort | Very High — manages SSO, provisioning, SaaS stack |
| System Usage | Setup: daily for first 2 weeks; ongoing: 1–2x per week |
| Primary Device | Desktop |

### Goals

1. **Primary Goal**: Deploy and configure the expense tool in under 2 weeks with zero escalations to the vendor
2. **Secondary Goal**: User provisioning, deprovisioning, and approval routing changes are self-service — no vendor tickets required
3. **Hidden Goal**: Be invisible after launch — if no one files a support ticket about the expense tool, Priya has done her job

### Pain Points

1. SaaS tools that require vendor support for every configuration change — she manages a 30-tool stack and can't wait 2–3 days for a ticket
2. No audit log for admin actions — if a routing rule is misconfigured, she can't tell when it changed or who changed it
3. Onboarding/offboarding an employee means updating 12+ tools manually — she needs the expense tool to support SCIM or at minimum CSV bulk import

### Quote

> "If I have to file a support ticket to change an approval threshold, this tool is already a problem."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Create and deactivate user accounts | Per hire/departure (weekly average) | Critical | Manual per-tool |
| Configure approval routing rules | Quarterly or when org changes | High | None currently |
| Set expense categories and GL mappings | At launch; quarterly updates | High | Finance emails IT |
| Review admin audit log | Monthly or after incidents | Medium | None currently |
| Configure company card feeds (if applicable) | At launch; when cards added | High | None currently |
| Set approval thresholds and per diem rates | At launch; annually | High | None currently |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create / deactivate user accounts | Yes | No | |
| Assign and change user roles | Yes | No | Cannot assign roles above own level |
| Configure approval routing rules | Yes | No | Changes are logged in admin audit trail |
| Set expense categories | Yes | No | |
| Map expense categories to GL codes | Yes | No | David typically drives these values |
| Set approval thresholds (single vs. dual) | Yes | Finance Director approval | Changes to dollar thresholds require Finance sign-off |
| Set per diem rates by country/city | Yes | Finance Director approval | |
| Configure company card feeds | Yes | No | |
| View all expense reports (read-only) | Yes | No | For troubleshooting only; should not be routine |
| Approve / reject expense reports | No | — | Not an approver role |
| Export to QuickBooks | No | — | Finance role only |
| Access employee payment details | No | — | Payroll system only |
| Bulk import users via CSV or SCIM | Yes | No | |
| Export admin audit log | Yes | No | |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which SSO provider to connect (if applicable) | Once at deployment | Current IdP (Okta/Azure AD/Google), SAML 2.0 support | Wrong config = all users locked out; rollback requires vendor support | IT documentation + vendor docs |
| Map approval routing: who approves for which department | At launch; when org changes | Org chart, approval policy from Finance Director | Wrong routing = expenses going to wrong approver; submissions stall | Email chain with Finance and HR |
| Set single vs. dual approval threshold | At launch | Finance policy document (BR-001) | Threshold too high = large expenses getting single approval = audit finding | Finance Director specifies |
| Deprovision user on last day of employment | Same day as termination | HR notification of termination | Active account after termination = SOX compliance issue | Checklist across all tools |
| Respond to "user can't log in" support request | 1–3x per week | SSO status, account status, role assignment | User blocked from submitting expenses = delayed reimbursement, escalation to IT | Helpdesk ticket |

### Triggers (what causes Priya to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| HR sends "new hire starting Monday" notification | 2 business days lead time | Setting up 12+ tools in parallel | Account created, role assigned, welcome email sent |
| HR sends "employee terminated today" notification | Same day | Security-sensitive; access must be revoked | Account deactivated within 4 business hours |
| Finance Director emails: "We need to change the $500 dual-approval threshold to $750" | Next business day | Policy change after budget review | Threshold updated, all pending reports in queue re-evaluated |
| Employee files helpdesk ticket: "I can't see my expense report" | Same day | Routine troubleshooting | Root cause identified and resolved in under 30 minutes |
| Monthly admin audit review | Monthly (self-scheduled) | Looking for anomalies | Review completed in under 20 minutes |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Deprovision terminated employee | 4 business hours from HR notification | Security and SOX compliance requirement | One-click deactivation; access revoked immediately, not on next login |
| Configure approval routing for new department | 30 minutes | Priya manages 30+ tools; she can't spend a full day on any one | Visual routing rule builder; no code required; test mode to validate before activating |
| Respond to "user can't log in" support ticket | 30 minutes end-to-end | SLA to employee and manager | User search, status view, reset/unlock in under 5 actions |
| Update approval threshold | 10 minutes | Policy change needs to take effect same day | Single field update with confirmation dialog; no restart or cache clear required |

### Before & After the App

- **Before**: Priya receives Finance Director's approval to deploy a new expense tool. She provisions it manually, creates accounts one by one, emails Finance and each manager to ask for their approval routing preferences, and builds a spreadsheet to track who approves for whom. When an employee leaves, she hopes her checklist reminds her to deactivate the expense account. There is no admin audit trail — if something breaks, she starts from zero.
- **Uses app**: Admin console for user management, routing configuration, and system health monitoring. SCIM sync (if available) or bulk CSV import for initial provisioning.
- **After**: Priya reviews the admin audit log monthly. When Finance asks her to change a threshold, she does it in 10 minutes. When an employee is terminated, she deprovisions in under 4 hours. She has not filed a vendor support ticket in 6 months.
- **Integration implication**: Must support SCIM 2.0 or SAML 2.0 SSO for user provisioning. Must have an admin-accessible audit log exportable to CSV. All configuration changes must be reversible with a single action.

### How They Measure Their Own Success

- Priya's manager (VP of Engineering / IT Director) measures her on: mean time to provision new employees across the tool stack (target: under 1 business day), mean time to deprovision terminated employees (target: under 4 business hours), and number of security incidents attributable to provisioning delays (target: zero).
- Priya measures herself on: zero helpdesk tickets that require vendor escalation (she wants to solve everything herself), zero user-reported access issues lasting more than 30 minutes, and zero admin configuration changes that required rollback.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Configuring approval routing rules (new deployment) | Must be completable in under 30 minutes with no code | Schedules a vendor call — tool is now consuming time she doesn't have; may recommend a simpler tool to Finance Director |
| Deprovisioning a terminated employee | Must complete in under 5 actions in the admin console | Creates a manual process checklist (paper or spreadsheet) that bypasses the tool — the tool is now a liability |
| Troubleshooting a user access issue | 30 minutes to find root cause and resolve | Escalates to vendor support — every escalation is a mark against the tool in her mental SLA tracking |

### Churn Triggers

- Any configuration change requires a vendor support ticket → Priya flags the tool to her manager as operationally expensive
- Admin audit log does not capture config changes → Priya loses trust in the tool's compliance story
- No bulk user import (SCIM or CSV) → manual provisioning for 200+ employees is not acceptable; Priya recommends a different tool

---

## Persona Priority Matrix

| ID | Persona | Priority | Reason |
|----|---------|----------|--------|
| PER-001 | Jordan (Submitter) | Critical | Primary volume user; churn = tool fails |
| PER-002 | Maria (Approver) | Critical | Approval bottleneck; churn = entire pipeline stalls |
| PER-003 | David (Finance) | High | Month-end close and QuickBooks integration; unhappy David = no clean books |
| PER-004 | Priya (IT Admin) | High | Deployment and compliance; poor admin UX = tool never gets adopted |

---

## Related Documents

- [business_rules.md](business_rules.md) — Rules that constrain persona decisions
- [user_stories.md](user_stories.md) — Stories reference these personas by name
- [features.md](features.md) — Features scoped per persona
- [workflows.md](workflows.md) — Workflows show persona interactions

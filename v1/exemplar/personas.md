# User Personas: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 1 (Persona Specificity). Every section is present and populated. Every time threshold is a specific number. Every decision has explicit stakes and a current method. Compare generated personas against this document when scoring.

---

## Persona Registry

| ID | Name | Role | System Role | Priority | RBAC Status |
|----|------|------|-------------|----------|-------------|
| PER-001 | Jordan | Field Sales Rep (Submitter) | Submitter | Critical | Complete |
| PER-002 | Maria | Regional Sales Manager (Approver) | Approver | Critical | Complete |
| PER-003 | David | Controller / Head of Finance | Finance Reviewer | High | Complete |
| PER-004 | Priya | IT/Ops Administrator | System Admin | Medium | Complete |

---

## PER-001: Jordan

**ID**: PER-001
**Role**: Field Sales Representative
**System Role**: Submitter

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 26–35 |
| Tech Comfort | High — uses phone for everything |
| System Usage | Daily during travel weeks; 3 times/week during home weeks |
| Primary Device | iPhone (90% of interactions). Laptop used only at month-end for reviewing status. |

### Goals

1. **Primary Goal**: Get reimbursed for out-of-pocket business expenses within the same pay cycle they occurred — target 5 business days after submission.
2. **Secondary Goal**: Never lose a receipt or have a submission kicked back because documentation is incomplete.
3. **Hidden Goal**: Spend zero mental overhead on expense management. Capture receipt immediately, submit immediately, forget about it until the money arrives.

### Pain Points

1. Currently waits 3–4 weeks for reimbursement on a trip that cost $800–$1,200 out of pocket. Has carried a $1,100 balance on a personal credit card accruing interest while waiting for company to reimburse.
2. Takes 45–60 minutes at the end of each travel week to compile expense report from crumpled receipts and email them to manager. Frequently can't find receipts for meals under $20.
3. No visibility after submitting — does not know if manager has seen the report, if it's been approved, or when payment is coming. Finds out by asking, which feels awkward.
4. Has had two expense reports sent back by finance for missing receipts or wrong category codes, restarting a 3–4 week clock.

### Quote

> "I've got $900 sitting in my company's account that should be in mine. Every week I don't hear anything I think about whether to send a follow-up email — and I hate that I even have to think about it."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Capture receipt after purchase | 8–12×/week during travel | Critical | Photo to camera roll, paper receipt in wallet |
| Compile and submit expense report | 1–2×/week | Critical | Email with attachments + paper form |
| Check reimbursement status | 3–5×/week | High | Email inbox, awkward ask to manager |
| Submit mileage reimbursement | 4–6×/month | Medium | Manual calculation + email |
| Submit international expenses | 2–3 trips/year | Medium | Same email process, currency conversion by hand |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create expense report | Yes | No | |
| Submit expense report | Yes | No | Triggers approver notification |
| Attach receipt to line item | Yes | No | |
| Submit missing receipt affidavit | Yes | No | References BR-006 |
| View own expense report status | Yes | No | Real-time status tracking |
| View other employees' expenses | No | — | Finance and Admin only |
| Approve any expense | No | — | Approver role required |
| Export to accounting software | No | — | Finance role required |
| Modify submitted expense after approval | No | — | Must resubmit; finance can unlock |
| Change approval routing | No | — | Admin only |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which expense category to use for a purchase | Every submission | Category list and descriptions | Finance sends report back, 2–4 week delay restarts | Best guess from memory or asks manager |
| Whether to submit now (mobile) or wait for desktop | Per receipt | How urgently they want reimbursement | Waiting risks losing receipt | Waits, then can't find receipt |
| Whether a meal was business-only or includes personal guests | Per receipt | Company policy on personal meal add-ons | Overpaying company or underreporting taxable income | Best guess |
| Whether to use mileage rate or submit actual fuel receipt | Per trip | IRS rate vs. cost comparison | Under-reimbursement by 15–30% on long trips | Does not compare, always uses fuel receipts |
| Whether to submit an expense incurred 35 days ago | Per event | Submission deadline policy | Submission rejected, out of pocket permanently | Does not know there is a deadline |

### Triggers (What Causes Jordan to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Just paid for a business lunch — standing outside restaurant | High — receipt in hand, 10 minutes before Uber arrives | On phone, outdoors, distracted | Capture receipt photo, log amount and category in under 90 seconds, put phone away |
| Friday afternoon, about to leave for the weekend | Medium — mental close of work week | At hotel or airport, laptop available | Submit all receipts from the week in a batch; confirm submission |
| Got a push notification: "Your expense report was rejected" | Urgent — needs to fix before end of week | Could be anywhere | Understand what was rejected and why, resolve issue in under 5 minutes |
| Checking credit card statement, notices a large charge has not been reimbursed | High — financial anxiety | At home, evening | Check status of that specific expense report; see where it is in approval chain |
| Manager sends a Slack message asking if Jordan resubmitted the missing receipt | Urgent — manager is waiting | Mid-meeting, on mobile | Find the expense, attach the affidavit or receipt, resubmit, confirm to manager |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Capture receipt immediately after purchase | 60–90 seconds | Standing outside restaurant or shop, Uber waiting, meeting starting | Receipt capture must be: open app, photo, done. Maximum 3 taps to submit a receipt. Auto-fill merchant name from OCR. |
| Submit expense report from hotel room | 10–15 minutes | End of day, tired, wants to stop working | Batch submission of weekly receipts. Should show what's captured but not yet submitted. |
| Respond to rejection notification | 5 minutes | Mid-travel day, between meetings | Rejection reason must be visible without navigating. Single action to resolve (attach file or fill affidavit). |
| Check reimbursement status | 30 seconds | Between meetings, idle moment | Single glance shows: pending / approved / paid. Must not require navigating to a detail screen. |
| Submit mileage claim for a multi-stop day | 4–5 minutes | End of the day with trip details still fresh | Must support multi-leg entry. Auto-calculate total at IRS rate. No manual math. |

### Before & After the App

- **Before**: Jordan finishes a business meal, stuffs the receipt in a jacket pocket. At the end of the week, pulls out 6–8 crumpled receipts, smooths them on a hotel desk, photographs them with iPhone camera, uploads photos to an email draft, types a summary table in the body of the email (date, vendor, amount, category), sends to manager. Manager may or may not respond. Jordan follows up by Slack or in person.
- **Uses app**: Opens app at the restaurant, takes receipt photo, confirms OCR-filled amount, selects category, marks as submitted. Receipt is immediately captured and tracked.
- **After**: Receives push notification when approved. Sees estimated payment date. Receives confirmation when payment is processed.
- **Integration implication**: App must integrate with mobile camera. Push notifications required (not email-only). Payment date visibility requires payroll system or manual finance update. Export/import from payroll or ACH system needed.

### How They Measure Their Own Success

Jordan's manager evaluates them on sales quota attainment, new pipeline created, and customer meetings held per week. Expense management is invisible when it works. It becomes visible — and damaging to Jordan's perceived professionalism — when:
- Jordan asks a manager for money status, which manager perceives as distraction from sales
- Finance sends a report back with errors, which manager sees as Jordan's carelessness
- Jordan runs out of personal cash to front business expenses, which limits their ability to entertain customers

Jordan measures personal success on expense management by: zero reports sent back (100% first-pass acceptance rate), reimbursement within 5 business days of trip end, and less than 5 minutes per week of overhead managing expense documentation.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Capturing a receipt immediately after purchase (standing outside, Uber waiting) | 3 taps maximum, 60-second total time | Puts phone in pocket, receipt goes in wallet, 40% chance it is never found again |
| Submitting a weekly expense batch from hotel at night | 10 minutes total, no more than 5 distinct screens | Leaves half the receipts unsubmitted, submits the rest by email the old way |
| Responding to a rejection notification | Must understand the problem within 15 seconds of opening the notification | Calls manager to ask what's wrong, which they hate doing |
| Checking reimbursement status on a home screen glance | 3 seconds — status must be visible on notification or home screen widget | Opens Gmail to search for old expense emails, anxiety spirals |

### Churn Triggers

- If capturing a receipt requires more than 3 taps from app open, Jordan will use the camera roll and email instead within 2 weeks of adoption
- If the app does not send a push notification when a report is approved, Jordan has no reason to check the app — defaults to asking manager by Slack
- If a report is rejected and the rejection reason is buried in a detail screen (not visible in the notification), Jordan will revert to email for all submissions within a month

---

## PER-002: Maria

**ID**: PER-002
**Role**: Regional Sales Manager
**System Role**: Approver

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 37–48 |
| Tech Comfort | Medium — proficient with email and Salesforce, resistant to new tools that add friction |
| System Usage | 3–5 times per day in brief bursts (2–5 minutes each). Never at a desktop. |
| Primary Device | iPhone. Approves from email while walking between meetings. |

### Goals

1. **Primary Goal**: Clear the approval queue daily without getting behind or making bad approvals. Does not want to be a bottleneck.
2. **Secondary Goal**: Never approve a fraudulent or duplicate expense. Has been held accountable for two fraudulent approvals in the past 18 months.
3. **Hidden Goal**: Spend as little time as possible on approvals without increasing personal risk. The approval queue is an administrative burden on top of a full sales management job.

### Pain Points

1. Receives 40–60 approval requests per week across email, Slack, and direct messages. Has no unified queue. Misses items that arrive via DM instead of email.
2. Cannot see an expense's history or prior submissions when approving — cannot tell if it is a duplicate of something already approved 2 weeks ago.
3. Has approved fraudulent expenses twice. Both times the amount was under $200 and appeared routine. Both times it was a duplicate of a previously approved submission submitted under a slightly different vendor name.
4. Back-to-back meetings from 9am–4pm on most days. Approves from email on her phone between meetings or during transitions. Has 90–120 seconds per approval on average.
5. When she goes on vacation for a week, the queue backs up and employees are angry when they return. Has no way to delegate approvals to a backup.

### Quote

> "I approve things as fast as I can so nobody's waiting, but going fast is exactly when I make mistakes. I approved a $195 'client dinner' twice from the same rep because I didn't know I'd already seen it."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Review and approve pending expense reports | 3–5×/day, 40–60 items/week | Critical | Email, forwarded forms |
| Flag suspicious or duplicate expenses | As needed (~2–3 per month) | High | Memory, asking finance |
| Delegate approvals during PTO | 1–2×/month | High | Email chain to HR/finance |
| Review expense trends for direct reports | Monthly | Medium | Finance-provided spreadsheet |
| Handle escalated expense disputes | 1–2×/month | Medium | Email + phone |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View own direct reports' pending expenses | Yes | No | Filtered to her team only |
| Approve expense ≤ $500 | Yes | No | BR-001 |
| Approve expense $500–$2,000 | Yes | No | Requires dual approval; Maria is first approver |
| Approve expense > $2,000 | No | Controller approval required | BR-002 |
| Reject expense with reason | Yes | No | Triggers submitter notification |
| Flag expense as suspected duplicate | Yes | No | Escalates to finance review; does not reject |
| Delegate approval authority to another manager | No | Admin configuration required | BR-009 — admin sets delegation rules |
| View expenses outside her team | No | — | Finance and Admin only |
| Modify expense amounts or categories | No | — | Submitter must resubmit |
| Export expense data | No | — | Finance role only |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Approve, reject, or escalate an expense | 40–60 times/week | Amount, category, receipt, submitter's history, prior submissions | Approving fraud creates audit finding; rejecting legitimate expense damages team morale | Scans email, approves if it "looks right" |
| Decide if an expense is a likely duplicate | 2–3×/month | Prior submissions by same person, same vendor, similar amount within 30 days | Missing a duplicate = approving fraud; flagging a false positive = friction with a direct report | Memory; sometimes asks finance |
| Approve or reject an expense missing a receipt but under the threshold | 3–5×/month | Company policy on receipt threshold, submitter's explanation | Approving creates policy violation; rejecting creates friction | Case by case, usually approves if amount is small |
| Decide whether an expense requires escalation to David (controller) | Rare (~1–2/quarter) | Dollar threshold rule, expense category | Bypassing required escalation is a compliance violation | Does not know the escalation threshold |

### Triggers (What Causes Maria to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Email/push notification: "X items pending your approval" | Medium — can batch | Walking between meetings, 2 minutes available | See all pending items, batch-approve the routine ones, flag anything suspicious |
| Direct report sends Slack: "Hey, did you get my expense report?" | High — someone is waiting | Mid-meeting, 30 seconds available | Check if item exists in queue, confirm it will be processed today |
| End-of-day queue review | Low — routine | At end of day, 5–10 minutes | Clear all pending items before next day |
| Finance sends alert: "Approval overdue — [submitter] submitted 7 days ago" | High — looks bad to be the bottleneck | Any context | Immediately find and process the item |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Review single expense for approval | 90–120 seconds | Between meetings, phone in hand, walking | Single screen must show: amount, category, receipt thumbnail, submitter name, date, duplicate risk indicator. One-tap approve. One-tap reject with reason selector. |
| Batch-approve 10–15 routine items | 5–8 minutes | Transition time between back-to-back meetings | Bulk action: select multiple, approve all. Must not require opening each item individually for routine approvals. |
| Investigate a suspected duplicate | 4–5 minutes | Usually done sitting down, when she has time | Must show: this submission side-by-side with potential duplicate. Clear differences highlighted. |
| Delegate approval authority before PTO | 10 minutes, done once | Planning ahead before vacation | Admin-assisted configuration, not a daily flow. One-time setup. |

### Before & After the App

- **Before**: Maria opens Gmail on her phone, searches "expense" to find forwarded forms, opens each attachment (often a Word document or scanned PDF), reads it, replies "approved" in the email, then tries to remember which ones she's already approved. Finance eventually emails her asking why a report hasn't been approved yet — she searches through email, realizes she missed it.
- **Uses app**: Opens to a queue view showing all pending items sorted by submission date. Each item shows: submitter name, date, amount, category, receipt thumbnail, and a "possible duplicate" flag if triggered. Taps Approve or Reject. Done.
- **After**: Submitter immediately receives notification. Finance receives updated status. Maria's queue count drops.
- **Integration implication**: Push notifications to Maria's iPhone are non-negotiable. Email-only approval (clicking a link in an email) is acceptable as secondary channel but the primary channel must be the app queue. App must surface duplicate detection at approval time — Maria cannot be expected to remember prior submissions.

### How They Measure Their Own Success

Maria's VP measures her on: team quota attainment, rep retention, and pipeline quality. Administrative tasks like expense approval are invisible to her VP when done correctly. They become visible and damaging when:
- A compliance issue is raised because Maria approved something she shouldn't have (direct accountability)
- A rep complains to HR that their expenses went 4 weeks without approval (indirect accountability, reflects on Maria's management)
- Finance flags that Maria's team has the highest rate of policy violations (category: reflects on Maria's enforcement)

Maria measures her success on expense management by: approval queue cleared same day (zero items older than 24 hours by end of business), zero compliance findings attributable to her approvals, zero direct reports complaining about approval delays.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Reviewing a single expense on her phone between meetings | 2-screen maximum to reach approve/reject action; total interaction 90 seconds | Closes app, lets item sit in queue, submitter eventually Slacks her |
| Looking for a specific pending item a direct report asked about | Must find it in 20 seconds using submitter name search | Tells direct report "I'll check later" — which they interpret as "your money is lost" |
| Batch-approving 12 routine items | Must complete all approvals in under 7 minutes | Stops after 5–6, rest sit pending until the next day |
| Investigating a duplicate flag | Must see both submissions side-by-side in under 10 seconds | Approves the second one without investigating ("probably fine") |

### Churn Triggers

- If approving a single expense requires opening more than 2 screens, Maria will route approvals back to email within the first week
- If the app does not show a duplicate flag at approval time (requiring Maria to investigate independently), she has no behavioral reason to change her current process
- If the app sends more than 3 notifications per day about pending approvals, she will disable notifications, eliminating the primary engagement mechanism

---

## PER-003: David

**ID**: PER-003
**Role**: Controller / Head of Finance
**System Role**: Finance Reviewer and Exporter

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 42–55 |
| Tech Comfort | High for financial software (QuickBooks, Excel). Medium for web apps. Skeptical of new tools that disrupt his audit trail. |
| System Usage | Daily for status monitoring (10–15 minutes). Monthly intensive for reconciliation (6 hours/month currently, target <2 hours). |
| Primary Device | Desktop (Windows). Mac laptop for remote work. |

### Goals

1. **Primary Goal**: Complete the monthly expense reconciliation with zero manual data entry errors and produce a clean export that posts to QuickBooks without correction.
2. **Secondary Goal**: Maintain a SOX-compliant audit trail for every expense — who submitted, who approved, when, any amendments. Audit-ready at any time.
3. **Hidden Goal**: Never be surprised by the auditors. Any expense in the system should be explainable within 5 minutes of being asked about it.

### Pain Points

1. Currently spends 6 hours per month (typically the last 2 business days of each month) reconciling expense data from email threads, Excel spreadsheets maintained by three different admins, and paper forms submitted by field teams. Frequently discovers discrepancies on the last day of month-end close.
2. Cannot tell at any point in the month what the total pending and approved but unreimbursed liability is. Has been surprised by large expense batches submitted on the last day of the month that affect cash flow.
3. QuickBooks import requires manual field mapping every month because the source spreadsheet changes format depending on who compiled it.
4. Has been audited twice in 3 years. Both times found gaps in the expense documentation that required reconstructing approval chains from email threads. Spent 14 hours per audit reconstructing documentation.
5. Has no way to flag expenses that appear to violate policy before they are reimbursed — only catches violations during the monthly reconciliation, at which point reimbursement has often already happened.

### Quote

> "The last two days of every month I'm not doing finance — I'm doing data archaeology. I'm reconstructing who approved what from email timestamps. That's not a finance function. That's a systems failure."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Monitor outstanding expense liability | Daily (5 min) | High | Email inbox + spreadsheet |
| Review and flag policy violations | As detected (~5–10/month) | Critical | Manual review of spreadsheet |
| Dual-approve high-value expenses (>$2,000) | 3–5×/month | Critical | Email request from manager |
| Run monthly reconciliation | Monthly (6 hours) | Critical | Excel + email + QuickBooks |
| Export to QuickBooks | Monthly | Critical | Manual CSV mapping |
| Generate audit trail report | Quarterly / on demand | Critical | Email thread reconstruction |
| Review mileage and per diem compliance | Monthly | High | Manual spreadsheet check |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View all expense reports (all employees, all teams) | Yes | No | Full visibility across org |
| Dual-approve expenses > $2,000 | Yes | No | BR-002; second approver in chain |
| Reject any expense at finance review stage | Yes | No | Even post-manager-approval |
| Mark expense as policy violation | Yes | No | Triggers HR notification if configured |
| Unlock approved expense for resubmission | Yes | No | Needed for corrections |
| Export all expense data to CSV | Yes | No | BR-013 |
| Configure QuickBooks field mapping | Yes | No | One-time setup |
| View complete audit trail for any expense | Yes | No | Immutable log required by BR-014 |
| Modify expense category after approval | Yes | No | Must be logged in audit trail |
| Configure approval thresholds | No | Admin (Priya) required | BR-001, BR-002 |
| Create or modify user accounts | No | Admin (Priya) required | |
| Delete any expense record | No | Cannot delete, only archive; BR-015 |  |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Whether to approve or reject an escalated high-value expense (>$2,000) | 3–5×/month | Full expense detail, receipt, submitter's history, budget availability | Approving out-of-budget spend; rejecting legitimate spend creates team friction | Reviews email + asks manager by Slack |
| Whether to flag an expense as a policy violation before reimbursement | 5–10×/month | Expense amount, category, policy thresholds, submitter's prior violations | Missing a violation = company liability; false positive = employee friction | Manual review of spreadsheet during reconciliation — too late |
| How to classify an ambiguous expense category for the QuickBooks export | 3–5×/month | Category definitions, prior classifications, IRS guidance | Wrong classification affects tax deductibility | Best guess based on experience |
| Whether to process end-of-month export with known exceptions outstanding | Monthly | How many exceptions, their amounts, whether they are in dispute | Posting incorrect liability to QuickBooks; delaying close | Usually processes with a manual note |
| Whether a submitted receipt is sufficient for audit purposes | As needed (~8–12/month) | IRS receipt requirements, SOX documentation standards | Insufficient receipt creates audit finding | Judgment call based on experience |

### Triggers (What Causes David to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Last 3 business days of the month | High — deadline-driven | At desktop, dedicated focus block | Run reconciliation, generate export file, post to QuickBooks, close the month |
| Receives alert: "Expense >$2,000 awaiting your approval" | High — someone is waiting | Any context | Review, approve or reject within 2 hours |
| Audit notification from external auditors | Critical — legal/compliance | Could be any time | Pull complete audit trail report within 30 minutes |
| Receives alert: "Possible duplicate approved by manager" | Medium | At desktop | Investigate, confirm or clear flag, notify manager if confirmed |
| Weekly cash flow planning (Monday morning) | Low — routine | At desktop | Review total outstanding liability: approved-but-not-yet-reimbursed + pending approval |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Monthly QuickBooks export | 90 minutes (target; currently 6 hours) | Month-end close has a hard deadline; CFO review scheduled for day 3 | Export must be one-click with zero manual field mapping. System must pre-validate data before export (no surprises). |
| Dual-approve a high-value expense | 20–30 minutes | Someone is waiting; Maria already approved; David is the bottleneck | Must show full context on one screen: receipt, category, submitter history, Maria's approval timestamp, budget code. |
| Generate audit trail for a specific expense | 5 minutes | Auditor is waiting on the phone | Search by expense ID or employee name. Result: immutable log of every action with timestamps and actors. Export to PDF. |
| Daily liability check | 5 minutes | Part of morning routine | Dashboard showing: pending (total $), approved-not-reimbursed (total $), this month's approved total vs. prior month. No navigation required. |

### Before & After the App

- **Before**: David opens three email folders (one per admin who maintains the spreadsheet), opens the most recent spreadsheet, pastes new rows into his master file, runs a VLOOKUP to check for duplicates, identifies category discrepancies, manually corrects fields, exports a CSV from Excel, opens QuickBooks, imports CSV, fixes field mapping errors, posts journal entry, closes month. Takes 6 hours across 2 days. Often finds a data error on hour 5.
- **Uses app**: Opens dashboard, sees current period total by status (pending / approved / reimbursed). On last day of month, runs "Export for QuickBooks" — system validates completeness, flags any open items, generates a correctly-mapped CSV that imports cleanly. Takes 90 minutes.
- **After**: Closes month with confidence that QuickBooks reflects approved expenses. Audit trail stored in system, never in email.
- **Integration implication**: QuickBooks Online integration required (OAuth or CSV with fixed field mapping). Export must use David's predefined account codes. System must maintain an immutable, timestamped log of every state change on every expense — not just the final state.

### How They Measure Their Own Success

David's CFO evaluates him on: accuracy of financial reporting, clean audits, and time to close books each month. His bonus is partially tied to reducing the days-to-close from the current 4 business days to 2 business days by end of year. Expense processing is currently the largest single contributor to the 4-day close.

David measures his success on expense management by: monthly reconciliation completed in under 2 hours (currently 6), zero audit findings attributable to expense documentation gaps, zero reimbursement errors (wrong amount or wrong employee), outstanding expense liability visible at any time without compiling a spreadsheet.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Monthly QuickBooks export taking longer than 2 hours | Will tolerate 2 hours; anything over 3 hours is a failure | Escalates to IT, considers reverting to spreadsheet process |
| Pulling an audit trail for a specific expense | Must retrieve complete audit trail in 5 minutes | Reconstructs from email for the auditor, then requests new system be replaced |
| Daily liability dashboard loading | 3 seconds on desktop; must show total without clicking into reports | Opens Excel instead, asks admin to update the spreadsheet |
| Finding a specific expense by employee name or date | Must find it in under 30 seconds | Emails the employee directly, bypassing the system |

### Churn Triggers

- If the QuickBooks export requires manual field remapping each month, David will switch back to the spreadsheet process within 3 months
- If the system cannot produce an immutable audit trail exportable to PDF within 5 minutes, David will not trust it for SOX compliance — will require parallel email system
- If the dashboard does not show total outstanding liability without requiring David to navigate to a separate report, he will stop checking the app daily

---

## PER-004: Priya

**ID**: PER-004
**Role**: IT/Operations Administrator
**System Role**: System Administrator

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 29–42 |
| Tech Comfort | High — manages SaaS tools for the company (HRIS, SSO, device management) |
| System Usage | Weekly during initial setup (first 4 weeks). Monthly thereafter for maintenance. |
| Primary Device | MacBook. Accesses from admin console, not mobile. |

### Goals

1. **Primary Goal**: Configure the tool correctly during onboarding so that it runs without intervention. Priya's success is measured by how little she hears from it after launch.
2. **Secondary Goal**: Ensure the tool integrates with existing systems (HRIS for employee roster, SSO for authentication) without creating a parallel identity management problem.
3. **Hidden Goal**: Not own this tool's problems. If something breaks, she needs clear error messages and logs that let her diagnose without escalating to the vendor.

### Pain Points

1. Every SaaS tool she configures requires a manual user sync when employees are hired or terminated. Has had terminated employees retain access to financial tools for 30–60 days after leaving because the sync was not done.
2. Current expense tool (email + spreadsheet) has no configuration surface — any change to policy (new approval threshold, new employee, new category) requires updating multiple spreadsheets maintained by different people.
3. When something breaks in a financial tool, she is the first call — even if the problem is user error. Has no self-service documentation for common issues to route users to.

### Quote

> "If I set it up right in week one, I should never hear about it again except for the monthly 'please add this new hire.' That's the bar."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Configure approval thresholds and routing rules | Once at setup; modified quarterly | Critical | N/A — currently no configuration |
| Add/remove users and assign roles | Monthly (new hires, terminations) | Critical | Manual email to finance + HR |
| Connect to QuickBooks (OAuth setup) | Once at setup | High | N/A |
| Configure SSO / SAML integration | Once at setup | High | Okta admin console |
| Audit user access list | Quarterly | High | Manual review |
| Troubleshoot errors escalated by employees or finance | As needed (~1–2/month post-launch) | Medium | Vendor support ticket |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create, modify, deactivate user accounts | Yes | No | |
| Assign and change user roles | Yes | No | Changes logged in audit trail |
| Configure approval routing rules | Yes | No | Changes logged in audit trail |
| Set approval dollar thresholds | Yes | No | Must notify David when changed |
| Configure QuickBooks integration | Yes | No | |
| Configure SSO / SAML | Yes | No | |
| View all expense data | No | — | Not a finance function; read access to system config only |
| Approve or reject expenses | No | — | |
| Export financial data | No | — | Finance role only |
| Modify expense records | No | — | Finance role only |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which approval routing rule applies to a new expense category | At setup; when categories change | List of all expense types, company policy on approval levels | Wrong routing means expenses skip required approvals or get stuck | Asks David |
| Whether to use HRIS sync (automated) or manual user provisioning | At setup | HRIS API availability, IT budget for integration | Manual = ongoing maintenance risk; automated = setup complexity | Usually chooses manual due to time constraints |
| How to configure the dollar thresholds for dual approval | At setup | David's specified thresholds from BR-001 and BR-002 | Incorrect thresholds = policy violations or over-approval friction | Gets threshold list from David in writing |
| Whether to deactivate vs. delete a terminated user | At offboarding | Data retention policy, audit trail requirements | Deleting = compliance risk if records are needed for audit | Does not know the difference; usually deactivates |

### Triggers (What Causes Priya to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| New hire onboarded — HR sends list | Medium — has 1–2 business day SLA for access provisioning | At desk, admin console open | Add user, assign role, confirm access |
| Employee terminated — HR sends notice | High — same day access removal required | Could be any context | Deactivate account within 4 hours of notice |
| Finance (David) requests threshold change | Low — planned | At desk | Update approval routing rule, confirm to David |
| Employee reports: "I can't submit an expense" | Medium | Could be any context | Diagnose: wrong role assigned, SSO misconfiguration, or user error |
| Quarterly access audit | Low — scheduled | At desk, dedicated 30 minutes | Export user list, compare to HRIS active employees, deactivate stale accounts |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Add a new user | 5 minutes | Part of onboarding checklist with multiple other tasks | Single page: name, email, role dropdown, team assignment, save. Auto-provision from HRIS preferred. |
| Deactivate terminated user | 15 minutes from receiving HR notice | Security requirement: limit access window | Must be one action: deactivate account. Expense records preserved. Pending expenses reassigned to backup approver. |
| Configure approval routing rule | 30–45 minutes (first time); 10 minutes (modifications) | Scheduled, not urgent | Must show current state of all routing rules before modification. Preview what would happen with new rule applied. |
| Quarterly access audit | 30 minutes | Scheduled quarterly; competing with other tasks | Export user list to CSV. One-click comparison against HRIS roster if integrated. |

### Before & After the App

- **Before**: New hire joins → Priya emails David with name and role → David adds a row to the expense spreadsheet → new hire learns they can submit expenses by asking a colleague. Termination → Priya emails David asking him to remove from spreadsheet → David eventually does. There is no configuration layer — policy changes happen in spreadsheet column headers.
- **Uses app**: Admin console with explicit configuration surfaces for users, roles, approval thresholds, and routing rules. Changes are logged with timestamp and actor.
- **After**: User changes take effect immediately. Approval routing updates are reflected in the next submitted expense. Audit log captures all configuration changes.
- **Integration implication**: SSO (SAML/Okta) required for employee authentication — Priya will not manage a separate password system. HRIS sync preferred to eliminate manual user provisioning. All admin actions must be logged in the same audit trail as expense actions (BR-014).

### How They Measure Their Own Success

Priya's manager (VP Operations) measures her on: system uptime across managed tools, mean time to provision new users, and zero post-termination access incidents. Expense tool specifically: she is measured on zero security incidents (terminated employees retaining access), correct configuration (no expenses routing to wrong approver due to misconfiguration), and time-to-onboard a new tool (target: fully operational within 5 business days of contract signing).

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Initial configuration taking longer than 5 business days | Will escalate at day 3 if blocked | Escalates to vendor, considers abandoning the tool |
| Error messages during configuration | Must include what went wrong and what to do next (not just an error code) | Files vendor support ticket and stops configuration until resolved |
| Admin console loading speed | 3 seconds at desktop | Opens a support ticket if slower than 5 seconds; does not tolerate tools that "feel slow" in admin contexts |
| Monthly user maintenance taking longer than 15 minutes | Acceptable up to 20 minutes; over 30 minutes is a problem | Requests HRIS auto-sync be prioritized, or proposes reverting to manual spreadsheet |

### Churn Triggers

- If SSO/SAML integration is not supported, Priya will not adopt the tool for companies with Okta or Azure AD — managing a second identity system is a non-starter
- If deactivating a terminated user requires more than 2 steps, she will build a Zapier automation to do it automatically — and that automation will break when the app's API changes
- If admin configuration changes are not logged with timestamps and actor (for SOX), David will not accept the tool

---

## Persona Priority Matrix

| ID | Persona | Priority | Reason |
|----|---------|----------|--------|
| PER-001 | Jordan (Submitter) | Critical | Highest volume user. Adoption depends on mobile friction being low enough to replace camera roll + email. |
| PER-002 | Maria (Approver) | Critical | Bottleneck persona. If Maria's approval flow is not faster than email, the system produces no improvement. |
| PER-003 | David (Finance) | High | Integration quality determines whether the tool survives month-end close. |
| PER-004 | Priya (IT Admin) | Medium | Configuration quality determines whether the tool can be deployed without ongoing IT support. |

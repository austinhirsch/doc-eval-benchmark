# User Stories: Expense Reimbursement Tool

> **Purpose**: Document user requirements from the perspective of specific named personas. Each story maps to a persona decision with real stakes — not a feature description in story format.

---

## Overview

**Primary Personas**: Jordan (Submitter, PER-001), Maria (Approver, PER-002), David (Finance, PER-003)
**Related Workflows**: workflows.md — Expense Submission and Reimbursement; Monthly Finance Reconciliation

---

## US-001: Jordan — Happy Path Expense Submission with Receipt

**As** Jordan Chen (Sales Rep, PER-001, Submitter role)
**I want to** capture a receipt at point of purchase and submit an expense report that reaches Maria's approval queue without coming back to me for corrections
**So that** I'm reimbursed within 5 business days of her approval, without chasing anyone

**Real Why**:
> Right now Jordan takes a photo of a receipt at a restaurant, emails it to himself, and then hunts for it 3 days later when he finally gets around to filling out the Excel expense form. About 1 in 5 receipts gets lost in this process. When he emails the form to Maria, he never gets a confirmation it was received. He finds out whether it was approved when the money shows up in his paycheck — which could be 3 weeks later. He has had a $400 client dinner outstanding for 6 weeks. He is essentially financing the company and it makes him feel undervalued.

**Current Workaround**:
> Jordan photographs receipts with his iPhone camera app. He emails them to himself (subject: "EXPENSE — [Vendor] [Date]"). He maintains a personal spreadsheet for mileage. At the end of a trip, he downloads all JPEG attachments from his email, fills out the company Excel form, attaches the JPEGs, and emails it to Maria. He has no confirmation of receipt, no status tracking, and no visibility into when he'll be paid.

**Success Metric**:
> Jordan can complete receipt capture in under 60 seconds at point of purchase (traced to persona Time Constraints section: "60 seconds maximum, 3 taps"). Full expense report submission completes in under 8 minutes. Reimbursement arrives within 5 business days of approval (traced to persona's "How They Measure Their Own Success": target ≤5 business days from approval to payment).

**Priority**: P0

**Business Rules Applied**: BR-001, BR-002, BR-003, BR-006

**Acceptance Criteria**:

```gherkin
# Happy path — receipt capture at venue
GIVEN Jordan is standing outside Mastro's Steakhouse at 9:47 PM after a client dinner
AND his Uber is arriving in 8 minutes
WHEN he opens the app and taps the camera icon (tap 1) and photographs the $178.50 receipt (tap 2) and taps Confirm (tap 3)
THEN the receipt is saved to his Receipt Inbox within 3 seconds
AND the OCR fills in: Vendor = "Mastro's Steakhouse", Amount = $178.50, Date = today, Category = "Meals & Entertainment"
AND Jordan sees "Receipt saved. Add to an expense report?" with a Dismiss option

# Happy path — submitting the expense report
GIVEN Jordan has 3 receipts in his Receipt Inbox from a 3-day trip: Mastro's ($178.50 personal card), Holiday Inn ($247.00 personal card), Uber LAX to hotel ($34.75 personal card)
AND all expenses were incurred within the last 7 days (within BR-003 30-day window)
WHEN Jordan opens New Expense Report, adds all 3 receipts, enters business purpose for each, and taps Submit
THEN the system confirms: "Expense report #47 submitted. Total: $460.25. Maria Rodriguez has been notified and will review within 48 hours."
AND Jordan receives a push notification with the same information
AND the report appears in Jordan's expense list with status "Pending Approval — Maria R."

# Receipt below $75 threshold — warning but not blocked (BR-002)
GIVEN Jordan is submitting a $34.75 Uber receipt with no receipt attached
WHEN he attempts to add the line item without an attachment
THEN the system shows a warning: "No receipt attached. Attaching a receipt reduces the chance of rejection." but does not block submission

# Receipt at or above $75 threshold — blocked without receipt (BR-002)
GIVEN Jordan is submitting the $178.50 Mastro's line item with no receipt
WHEN he attempts to submit the expense report
THEN the system blocks submission with: "Receipt required for expenses of $75 or more. Attach a receipt or submit a Missing Receipt Affidavit to proceed."
AND the Submit button remains disabled until the receipt is attached or an MRA is filed

# Company card selection — no reimbursement generated (BR-006)
GIVEN Jordan selects "Company Card" for the payment method on the Holiday Inn charge
WHEN he reviews the report total before submission
THEN the Holiday Inn amount ($247.00) is shown with label "Company Card — categorization only, no reimbursement"
AND the reimbursement total shows only $213.25 (the two personal card items)
```

**Feature**: F-001 (Receipt Capture), F-002 (Expense Submission), F-003 (Approval Workflow)

**PV Walkthrough**:

```
PV-001: Jordan submits expense report within 8 minutes between meetings
Context: Jordan is sitting at the airport gate at LAX. His flight boards in 35 minutes.
He has 3 receipts from this week's trip still in his Receipt Inbox. He wants to submit
before landing because he knows Maria processes approvals on Friday mornings
and his flight is Thursday evening.

Step 1: Jordan opens the app. Can he answer:
  - How many receipts are in his Receipt Inbox waiting to be added? (Should be visible on home screen)
  - Does he have any expense reports already in draft? (Should be visible on home screen)
  - Are any of his receipts missing required fields from OCR? (Should be indicated without tapping)

Step 2: Jordan creates a new expense report and adds the 3 receipts.
  Can he:
  - Add all 3 receipts in under 3 minutes, including editing OCR mistakes?
  - Select payment method (personal vs. company card) per item without confusion?
  - Enter a business purpose that satisfies the minimum field requirement?

Step 3: Jordan reviews the total before submitting.
  Does the review screen show:
  - Total reimbursable amount (personal card only)?
  - Company card items listed separately?
  - Any policy warnings he should address before submitting?

Step 4: Jordan taps Submit and gets on the plane.
  Does he receive:
  - A confirmation with a report number before he loses Wi-Fi?
  - A notification when Maria approves (even if he's mid-flight and gets it after landing)?

Step 5 (error path): One of the OCR reads was wrong — the system shows the Mastro's amount as $18.50 instead of $178.50.
  - Does Jordan see the discrepancy before submitting (comparison to the image)?
  - If he submits with the wrong amount, can he edit after submission while it's still "Pending Approval"?

Success metric: Jordan can go from opening the app to a submitted expense report
in under 8 minutes, starting from the airport gate with receipts already in his Receipt Inbox,
without requiring Wi-Fi for the final step.
(Time constraint traced to PER-001 Time Constraints: "Submit full expense report: 8 minutes")

RBAC verification:
  - Jordan CAN submit his own expense report — verify submission succeeds
  - Jordan CANNOT view Maria's approval queue — verify that navigating to /approvals shows "Access denied"
  - Jordan CANNOT approve his own report — verify there is no Approve button on his own submissions
```

---

## US-002: Jordan — Expense with Missing Receipt (Affidavit Flow)

**As** Jordan Chen (Sales Rep, PER-001, Submitter role)
**I want to** submit a Missing Receipt Affidavit for a $124.00 dinner receipt I lost so that I can still receive reimbursement without the expense being permanently blocked
**So that** I'm not forced to absorb a $124 personal loss because a paper receipt got wet and became illegible

**Real Why**:
> Jordan had a $124 team dinner at The Capital Grille in Dallas. The paper receipt got damaged in the rain walking back to the hotel. The vendor was closed the next day (Sunday) and didn't respond to his re-issue request by email. Under the current system, Jordan has no path forward — he either absorbs the loss or files a confusing email chain with Maria explaining why he doesn't have a receipt. Maria sometimes accepts this explanation; sometimes she doesn't, depending on how busy she is.

**Current Workaround**:
> Jordan emails Maria directly: "Hey, lost the receipt for the Dallas dinner — the receipt got wet. Can I still submit?" Maria replies when she has time (1–5 days). If she says yes, Jordan types a description into the "notes" field of the Excel form and submits without documentation. Finance sometimes rejects it; sometimes it goes through. No consistent policy applied.

**Success Metric**:
> Jordan can submit an MRA-documented expense in under 5 minutes with no back-and-forth email, and the expense is approved at the same rate as a receipt-backed expense of the same type (traced to persona's frustration threshold: "Affidavit process adds 2–3 days" → target: MRA approval adds no more than 1 additional business day vs. standard path).

**Priority**: P1

**Business Rules Applied**: BR-002, BR-003

**Acceptance Criteria**:

```gherkin
# Happy path — MRA submission
GIVEN Jordan has a $124.00 expense for "The Capital Grille, Dallas" on 3/15/2026
AND the receipt is unavailable (damaged)
AND the expense is 8 days old (within BR-003 30-day window)
WHEN Jordan opens a new expense line item, enters the amount $124.00, and taps "No Receipt"
THEN the system shows: "Receipt required for expenses of $75 or more. Attach a receipt or complete a Missing Receipt Affidavit."
AND Jordan taps "Complete Affidavit"

# MRA form completion
GIVEN Jordan is on the Missing Receipt Affidavit form
WHEN he fills in: Vendor = "The Capital Grille", City = "Dallas, TX", Date = "3/15/2026", Amount = "$124.00", Business Purpose = "Team dinner — Q1 planning, 4 attendees", Reason = "Receipt damaged by rain after leaving venue. Contacted vendor for re-issue; no response as of 3/18."
AND he checks "I certify this information is accurate and this expense was a legitimate business expense"
AND taps Submit Affidavit
THEN the MRA is attached to the expense line item
AND the line item shows "MRA Filed" badge instead of a receipt thumbnail
AND Jordan can proceed to submit the full expense report

# MRA in approver view
GIVEN Jordan's expense report containing the MRA-backed $124.00 item reaches Maria's queue
WHEN Maria reviews the report
THEN she sees the MRA details (vendor, amount, reason, Jordan's certification)
AND a separate acknowledgment checkbox: "I confirm this Missing Receipt Affidavit is sufficient documentation for this expense."
AND she must check this box before the Approve button activates

# Blocked path — no MRA, no receipt, ≥$75
GIVEN Jordan tries to submit a $124.00 expense with no receipt and no MRA
WHEN he taps Submit on the expense report
THEN the system shows: "Receipt required for expenses of $75 or more. Attach a receipt or submit a Missing Receipt Affidavit to proceed."
AND the Submit button remains disabled
```

**Feature**: F-002 (Expense Submission), F-012 (Missing Receipt Affidavit)

**PV Walkthrough**:

```
PV-002: Jordan completes a Missing Receipt Affidavit in under 5 minutes on mobile
Context: Jordan is back at his hotel at 10:30 PM after the Capital Grille dinner. He realizes
the receipt is ruined. He has a flight at 7 AM and wants to handle this now before he forgets.

Step 1: Jordan opens the app and starts a new expense line item for $124.00.
  Can he:
  - Find the "No receipt" path without confusion? (Not buried in help docs)
  - Understand that an MRA is a legitimate option, not a workaround?

Step 2: Jordan fills out the MRA form.
  Can he:
  - Complete all required fields in under 3 minutes on a phone keyboard?
  - See what the MRA will look like before submitting?

Step 3: Jordan submits the expense report containing the MRA item.
  Does the report:
  - Submit successfully without being blocked?
  - Show "MRA Filed" clearly so Maria doesn't miss it?

Error path: Jordan tries to submit without completing the affidavit.
  - Does he see the error message before tapping Submit (inline warning) or only after (blocking error)?
  - Is the error message specific enough to tell him what to do?

Success metric: Jordan can go from "I have a damaged receipt" to "expense report submitted with MRA"
in under 5 minutes on his phone, without sending a single email to Maria.
(Time constraint traced to PER-001 Time Constraints: "respond to approver rejection/comment: 10 minutes";
MRA filing is comparable in cognitive load)
```

---

## US-003: Jordan — International Expense with Currency Conversion

**As** Jordan Chen (Sales Rep, PER-001, Submitter role)
**I want to** submit a ¥18,400 business dinner from Tokyo and have the system handle the currency conversion without me having to look up exchange rates or do math
**So that** my reimbursement is accurate and Finance doesn't reject the submission because of a conversion discrepancy

**Real Why**:
> Jordan traveled to Tokyo for a partner meeting. He paid ¥18,400 (~$122 USD at the time) for a team dinner using his personal card. The credit card statement will eventually show the USD charge, but Jordan doesn't have it yet and needs to submit within 30 days (BR-003). He doesn't know the exact exchange rate to use. Last time he submitted an international expense, he used a Google currency conversion and Finance rejected it because it didn't match their approved rate source.

**Current Workaround**:
> Jordan googles "JPY to USD" and uses whatever rate appears. He types the USD equivalent into the Excel form with a note "approx. conversion." Finance occasionally accepts this; occasionally rejects it with a comment like "please use the proper rate source" without specifying what that source is.

**Success Metric**:
> Jordan can submit an international expense with correct currency conversion in under 8 minutes without looking up an exchange rate manually. Finance acceptance rate for Jordan's international submissions reaches 100% (zero rejections for conversion discrepancy), traced to persona "Before & After: missing conversion documentation causes finance rejection, adds 1-week delay" — goal is 0 conversion-related rejections.

**Priority**: P1

**Business Rules Applied**: BR-005, BR-006, BR-007

**Acceptance Criteria**:

```gherkin
# Happy path — foreign currency auto-conversion
GIVEN Jordan is submitting a ¥18,400 dinner expense from Tokyo, Japan on 3/20/2026
WHEN he creates a new expense line item and selects "JPY — Japanese Yen" from the currency dropdown
AND enters ¥18,400 in the original amount field
THEN the system displays: "Amount converted: ¥18,400 JPY = $122.41 USD at rate 0.006653 on 3/20/2026. Source: U.S. Federal Reserve H.10."
AND the USD amount ($122.41) is auto-populated in the reimbursable amount field
AND Jordan can accept the conversion or enter a different USD amount with a note

# International per diem comparison
GIVEN the Tokyo dinner ($122.41 USD) is a meal expense for one person on 3/20/2026
WHEN the system evaluates the expense against BR-005 and BR-007
THEN the system notes: "State Department DSSR per diem for Tokyo, Japan: $143.00/day M&IE. This expense is within per diem limits." (no warning shown)

# International expense exceeding per diem — warning
GIVEN Jordan submits a ¥28,000 dinner expense from Tokyo (~$186 USD at $0.006653/JPY)
WHEN the system evaluates against the $143/day Tokyo per diem
THEN the system warns: "Meals for 3/20/2026 in Tokyo total $185.88, which exceeds the State Department per diem rate of $143.00. Attach receipts and provide a business justification."
AND Jordan can still submit with the warning visible; Maria sees the same warning in the approval queue

# Currency conversion variance — Finance flag
GIVEN Jordan's credit card charged him $119.50 USD for the ¥18,400 dinner (different from the H.10 rate of $122.41)
WHEN Jordan enters $119.50 as the override amount
THEN the system detects a $2.91 variance (above the $2.00 tolerance in BR-007)
AND shows: "Currency conversion variance of $2.91 exceeds $2.00 tolerance. Finance review required before approval."
AND the expense is flagged for David's review before Maria's approval can proceed

# Error — unsupported currency
GIVEN Jordan enters an amount in a currency not in the system's supported list
WHEN he selects the currency and enters the amount
THEN the system shows: "Currency not supported for auto-conversion. Please enter the USD equivalent and attach documentation showing the exchange rate used."
```

**Feature**: F-002 (Expense Submission), F-006 (International Expense Handling)

**PV Walkthrough**:

```
PV-003: Jordan submits a Tokyo trip expense from the hotel lobby before checkout
Context: Jordan is checking out of his Tokyo hotel at 7:30 AM. He has 15 minutes before
his cab arrives. He has 4 expenses from the 3-day trip, all in JPY. He has never
submitted an international expense with this app before.

Step 1: Jordan creates a new expense report and adds the first JPY expense.
  Can he:
  - Find the currency selection without reading documentation?
  - Understand that the system will convert the amount for him?
  - Confirm the conversion rate looks reasonable (not obviously wrong)?

Step 2: Jordan sees the converted amounts for all 4 JPY expenses.
  Can he:
  - See all 4 converted amounts at a glance before submitting?
  - Identify if any of them exceed the Tokyo per diem?
  - Attach all receipts (some are Japanese-language receipts)?

Step 3: Jordan submits the report from the hotel lobby before his cab.
  - Does submission complete before Wi-Fi drops in the lobby?
  - Does he receive confirmation with the total USD reimbursable amount?

Error path: Jordan's conversion rate differs from the system by $3.50 because his card charged
a different rate.
  - Is the flag clearly explained? Does Jordan know what to do (attach card statement)?
  - Does the flag hold his report or just note it for Finance?

Success metric: Jordan can go from "hotel lobby, 15 minutes to spare" to "expense report submitted
with correct JPY→USD conversion for 4 line items" in under 8 minutes, with no manual exchange rate
lookup required.
(Time constraint from PER-001 Time Constraints: "Submit full expense report: 8 minutes")
```

---

## US-004: Maria — Batch Approval While Mobile

**As** Maria Rodriguez (Department Manager, PER-002, Approver role)
**I want to** clear my full approval queue of 7 pending expense reports in a single 10-minute session on my phone while I'm at the airport
**So that** my direct reports aren't waiting on me and I don't carry a backlog into the month-end close

**Real Why**:
> Maria currently processes expense approvals out of her email inbox, and she can't efficiently do it on mobile because she has to open each PDF attachment separately. This means she only does expense approvals when she's at her desk, which introduces 2–5 day delays. Jordan has started texting her directly when he's waiting on a reimbursement, which Maria finds uncomfortable — she's aware she's the bottleneck but doesn't have a better tool.

**Current Workaround**:
> Maria scans expense emails on her phone, tells herself "I'll approve this at my desk," and then processes them in a batch 2–4 days later. She has a recurring Sunday night task to clear her email expense queue before Monday morning. She estimates 45 minutes per week on expense approval administration.

**Success Metric**:
> Maria can clear 7 expense reports in under 10 minutes on mobile (traced to persona Time Constraints: "Batch approval: 8 minutes. Airport gate."). Average days-in-queue for expenses waiting on Maria drops from 3.2 days to under 1 business day (traced to persona's "How They Measure Their Own Success": "time-in-queue under 48 hours").

**Priority**: P0

**Business Rules Applied**: BR-001, BR-005, BR-009

**Acceptance Criteria**:

```gherkin
# Happy path — batch approval mobile
GIVEN Maria has 7 expense reports in her queue: 5 under $500 (single approval needed) and 2 at or above $500 (dual approval, first leg)
WHEN she opens the app at the airport with 10 minutes until boarding
THEN she sees all 7 reports in a list sorted by submission date (oldest first)
AND each item shows: submitter name, amount, top category, days in queue, receipt count
AND she can swipe right to approve or swipe left to reject a report without tapping into the detail view

# Quick approval — under $500 with clean receipts
GIVEN a report from Jordan: total $214.50, 3 line items, all have receipts, no policy flags
WHEN Maria taps the report to review and verifies the receipt thumbnails are legible
THEN she can approve with one tap: "Approve"
AND the system records: "Approved by Maria Rodriguez at 2026-03-20 14:32 UTC" (immutable, BR-011)
AND Jordan receives a push notification within 60 seconds

# Dual approval routing — $500+ (BR-001)
GIVEN a report from Alex: total $847.50 with a client entertainment receipt
WHEN Maria approves the first leg
THEN she sees: "Approval 1 of 2 submitted. This report will be reviewed by Finance before final approval."
AND the report routes to David's queue automatically
AND Alex receives: "Your expense report has been approved by Maria Rodriguez. Finance review in progress."

# Per diem warning requiring Maria's attention (BR-005)
GIVEN a report from Jordan containing a $186 meal in Tokyo (exceeds $143/day State Dept per diem)
WHEN Maria reviews the report
THEN she sees: "⚠ Meals for 3/20/2026 in Tokyo total $185.88, exceeding the State Department per diem rate of $143.00."
AND she must either approve with acknowledgment or request more info from Jordan

# Self-approval blocked (BR-009)
GIVEN Maria inadvertently submits her own expense report
WHEN the system evaluates routing at submission time
THEN Maria's report is NOT in her own approval queue
AND she sees: "Your expense report has been routed to your manager, [Name], per company conflict of interest policy."

# Error — attempt to approve without viewing receipt on high-value item
GIVEN a report totaling $342.00 with a meal expense of $228.00 (above $75 threshold, BR-002)
AND the receipt thumbnail is marked "blurry — review recommended"
WHEN Maria attempts to approve without tapping the receipt to view full size
THEN the system shows a soft warning: "Receipt for $228.00 meal is flagged as potentially unclear. Consider reviewing before approving."
AND Maria can still approve — the warning is informational, not a block
```

**Feature**: F-003 (Approval Workflow), F-004 (Dual Approval Queue)

**PV Walkthrough**:

```
PV-004: Maria clears her full approval queue in 10 minutes at the airport gate
Context: Maria is at Gate 22 at O'Hare. Her flight to Seattle boards in 12 minutes.
She has 7 expense reports pending in her queue. She knows she won't have Wi-Fi on the
flight and won't be back at her desk until tomorrow afternoon. If she doesn't clear the
queue now, Jordan and 3 others will miss the payroll cutoff.

Step 1: Maria opens the app. Can she immediately see:
  - How many reports are pending?
  - Which ones have been waiting the longest?
  - Which ones are clean (no flags) vs. which need attention?

Step 2: Maria approves the 5 clean reports under $500 in under 6 minutes.
  - Can she approve each in under 75 seconds including a visual receipt check?
  - Can she do this without tapping into the full detail view for clean reports?

Step 3: Maria handles the 2 larger reports ($500+) with more scrutiny.
  - Can she see first-approver context if she's the second approver?
  - Does she understand what routing happens after her approval?

Step 4 (error): One report has a per diem warning she needs to respond to.
  - Can she find the business justification field without leaving the report?
  - If she taps "Request More Info," does Jordan get a specific notification within 60 seconds?

Success metric: Maria can go from "app opens at airport gate" to "all 7 reports processed"
in under 10 minutes, starting from the notification that told her she had pending items.
(Time constraint from PER-002 Frustration Threshold: "Batch approval (5 reports, mobile): 8 minutes.
Airport gate, departure in 10 minutes.")

RBAC verification:
  - Maria CAN approve direct reports' expenses — verify approval action succeeds
  - Maria CANNOT approve her own expense — verify her own submission does not appear in her queue
  - Maria CANNOT view expenses from teams outside her reporting chain — verify those reports are not visible
```

---

## US-005: Maria — Flagging a Suspicious or Duplicate Expense

**As** Maria Rodriguez (Department Manager, PER-002, Approver role)
**I want to** identify and resolve a potential duplicate expense submission from Jordan before I approve either one
**So that** I don't accidentally approve the same $178.50 dinner twice and create an audit finding under SOX

**Real Why**:
> Last year Maria approved a $600 dinner that turned out to be a duplicate — the same receipt submitted in two separate expense reports from the same employee (different report IDs). The audit finding was attributed to Maria as the approver. She didn't notice because both reports looked normal and she was processing 12 approval emails in a single sitting. The current system has zero duplicate detection. Maria has to catch duplicates from memory, which she estimates she gets right maybe 60% of the time.

**Current Workaround**:
> Maria tries to remember if she's seen a similar receipt recently. If something feels familiar she emails the employee to ask. Most of the time she approves without question. After the audit finding, she started keeping a mental note of large dinner receipts — not a reliable system.

**Success Metric**:
> Duplicate detection catches 100% of exact-match duplicates before they reach Maria's queue (traced to persona's "How They Measure Their Own Success": "zero audit findings attributable to her approvals"). Maria's duplicate review time drops to under 10 minutes per incident (traced to persona Time Constraints: "Investigating flagged duplicate: 10 minutes at desk").

**Priority**: P0

**Business Rules Applied**: BR-008, BR-009

**Acceptance Criteria**:

```gherkin
# Duplicate detected — both reports held
GIVEN Jordan submitted Report #47 on 3/14 containing a $178.50 Mastro's Steakhouse dinner
AND Jordan submitted Report #51 on 3/17 containing a $178.50 Mastro's Steakhouse dinner (same date, same amount)
WHEN the system processes Report #51 at submission time
THEN both Report #47 and Report #51 are placed in "Duplicate Review" status immediately
AND neither report appears in Maria's approval queue as actionable items
AND Jordan receives: "Potential duplicate detected: Your expense for $178.50 at Mastro's Steakhouse (3/14) appears in two reports (#47 and #51). Please confirm these are distinct expenses or withdraw one."
AND Maria receives: "Expense report #51 from Jordan Chen is on hold pending duplicate review. Jordan has been notified."

# Jordan confirms both are distinct
GIVEN Jordan receives the duplicate notification
WHEN Jordan responds: "These are two different visits. 3/14 was a client dinner (4 attendees). 3/15 was a team dinner (8 attendees)." (minimum 30 characters, meets BR-008 requirement)
AND Jordan confirms the clarification
THEN both reports are released from "Duplicate Review" to Maria's approval queue
AND Maria sees a banner on both reports: "⚠ Duplicate flag overridden by submitter. Reason: [Jordan's explanation]. Your confirmation required."
AND Maria must check: "I confirm these are not duplicate submissions" before the Approve button activates

# Jordan withdraws the duplicate
GIVEN Jordan receives the duplicate notification
WHEN Jordan taps "Withdraw Report #51 — this is a duplicate"
THEN Report #51 is cancelled and removed from the duplicate review queue
AND Report #47 returns to normal status and appears in Maria's approval queue
AND Jordan sees: "Report #51 cancelled. Report #47 is now in your manager's approval queue."

# Finance notification on all overrides
GIVEN Maria overrides a duplicate flag with Jordan's explanation
WHEN she approves both reports
THEN David receives an automated notification: "Duplicate flag overridden for Jordan Chen: Report #47 ($178.50 Mastro's 3/14) and Report #51 ($178.50 Mastro's 3/15). Approver: Maria Rodriguez. Reason logged."

# Error — duplicate of already-reimbursed expense
GIVEN an expense matching an already-reimbursed record (from a prior period) is submitted
WHEN the system detects the match
THEN the system shows a stricter flag: "This expense matches a previously reimbursed expense from [Date]. This cannot be approved without Finance review."
AND the report is routed to David's queue, not Maria's
```

**Feature**: F-007 (Duplicate Detection), F-003 (Approval Workflow)

**PV Walkthrough**:

```
PV-005: Maria investigates a flagged duplicate in under 10 minutes at her desk
Context: Maria is at her desk on a Monday morning. She received a push notification:
"Expense report #51 from Jordan Chen flagged as potential duplicate." She has 20 minutes
before her first meeting.

Step 1: Maria taps the notification. Can she immediately see:
  - Both suspected duplicate line items side by side?
  - The key differences (if any) between them: date, amount, vendor, business purpose?
  - Jordan's current response (if he's already replied)?

Step 2: Maria decides whether this is a real duplicate or two distinct expenses.
  Decision questions:
  - Are the vendors actually the same (not just similar names)?
  - Are the business purposes different enough to suggest two events?
  - Has Jordan provided a sufficient explanation?

Step 3: Maria makes a decision — override or reject.
  - If she overrides: is her confirmation text sufficient for the audit trail?
  - If she rejects one: does Jordan get a specific notification with her reason?

Error path: Maria sees that Jordan has not responded to the duplicate notification after 24 hours.
  - Does the system escalate to Maria automatically at T+24 hours?
  - Can Maria take action on behalf of resolving it without Jordan's input?

Success metric: Maria can go from "notification received" to "duplicate resolved with full audit trail"
in under 10 minutes, with enough context to make a defensible approval decision.
(Time constraint from PER-002 Time Constraints: "Investigating flagged duplicate: 10 minutes at desk")
```

---

## US-006: David — Monthly QuickBooks Export

**As** David Kim (Finance Manager, PER-003, Finance role)
**I want to** run the month-end expense export on the 2nd of each month and import clean data into QuickBooks Online in under 2 hours total
**So that** the books close by the 5th of the month with zero reconciliation errors attributable to the expense system

**Real Why**:
> David currently spends 6 hours on the 2nd of each month manually compiling expense reports from his email inbox, re-entering data into a QuickBooks import spreadsheet, and hunting for categorization errors. He finds errors in 10–15% of line items, requiring back-and-forth with submitters and managers. The books frequently don't close until the 7th or 8th because of this. His Finance Director has noted the late close on David's last two performance reviews.

**Current Workaround**:
> David searches email for "expense report" forwarded from all managers. He opens each attachment (22–35 per month), manually transcribes each line item into his QuickBooks import CSV, checks categories against a Word document GL mapping guide he maintains, runs VLOOKUP to catch obvious duplicates, and imports the CSV. He emails managers to fix categorization errors. The process takes 6 hours on average. Some months it takes 8 hours when volume is high.

**Success Metric**:
> Month-end expense close completes in under 2 hours (from David's "How They Measure Their Own Success": "time-to-close target: under 2 hours on month-end day"). Zero QuickBooks import errors per month (from persona's self-metric: "target: 0 import errors"). Books closed by the 5th.

**Priority**: P0

**Business Rules Applied**: BR-006, BR-011

**Acceptance Criteria**:

```gherkin
# Happy path — month-end export
GIVEN it is April 2, 2026 and all March expenses have been approved
WHEN David navigates to Finance > Month-End Export and selects date range "March 1–31, 2026"
THEN the system shows a pre-export summary: "47 approved expense line items totaling $12,847.30. 0 unresolved flags. Ready to export."
AND David taps "Export to QuickBooks" and the file downloads as QuickBooks_Expenses_March_2026.csv within 10 seconds

# Pre-validation catches errors before export
GIVEN 3 expense line items have uncategorized categories (mapped to "Other" without a GL code)
WHEN David runs the pre-export validation
THEN the system shows: "3 items cannot be exported: line items #112 ($47.00), #118 ($203.50), #124 ($89.00) have no GL code mapping. Resolve before export or exclude from this export."
AND David can either fix the GL mapping or exclude those items from the current export

# QuickBooks Online import compatibility
GIVEN the exported CSV file
WHEN David imports it into QuickBooks Online using the standard import tool
THEN all 47 line items import without errors
AND each line item maps to the correct GL account based on the expense category configured by David

# Prior-month expense handling
GIVEN an expense submitted by Jordan on March 28, 2026 and approved by Maria on April 3, 2026
WHEN David runs the March export (March 1–31, 2026)
THEN this expense does NOT appear in the March export (approval date was April 3)
AND it appears in David's April export with a note: "Expense incurred 3/28/2026, approved 4/3/2026"

# Export history and audit trail (BR-011)
GIVEN David has run the March export successfully
WHEN another team member later checks the export history
THEN they see: "March 2026 export: run by David Kim on 4/2/2026 at 09:14 UTC. 47 line items, $12,847.30. File: QuickBooks_Expenses_March_2026.csv"
AND this export record cannot be deleted

# Error — export file fails to generate
GIVEN the export is initiated
WHEN a system error prevents file generation
THEN David sees: "Export failed. Please try again or contact support. Error ID: EXP-20260402-447. Your data has not been modified."
AND no partial file is created
AND the attempt is logged in the export history with status "Failed"
```

**Feature**: F-010 (Finance Reconciliation & QuickBooks Export)

**PV Walkthrough**:

```
PV-006: David closes March expenses in under 2 hours on April 2
Context: David is at his desk at 9:00 AM on April 2. QuickBooks Online is open in another tab.
He has his GL mapping spreadsheet closed because he expects the system to handle mappings.
He wants to be done by 11:00 AM so he can close the books before his 11:30 AM call with
the Finance Director.

Step 1: David opens the Finance dashboard. Can he immediately see:
  - Total approved expenses for March awaiting export?
  - Any unresolved flags or categorization issues that need fixing before export?
  - Whether all manager approvals are complete (no reports stuck in pending)?

Step 2: David runs pre-export validation.
  Can he:
  - See all validation errors in a numbered list with enough detail to fix them?
  - Fix categorization errors directly from the validation screen without navigating away?
  - Exclude specific line items from this export and defer them to April?

Step 3: David exports and imports into QuickBooks Online.
  - Does the CSV import into QuickBooks without manual column remapping?
  - Does the GL account code mapping match what David configured in the admin settings?

Error path: The export file produces 12 categorization warnings (not errors — these won't block import).
  - Can David see a summary of warnings without them being buried in the errors?
  - Can he accept warnings and proceed, or is he forced to fix each one?

Success metric: David can go from "opening Finance dashboard at 9:00 AM" to
"QuickBooks import complete" in under 2 hours, with zero manual re-entry of expense data.
(From PER-003 Time Constraints: "Month-end export: 2 hours target, current 6 hours")
```

---

## US-007: David — Compliance Report and Audit Trail

**As** David Kim (Finance Manager, PER-003, Finance role)
**I want to** generate a complete expense history and audit trail for any employee over any date range in under 2 minutes
**So that** I can respond to an auditor's request for documentation within the same business day, without building a spreadsheet from scratch

**Real Why**:
> Last quarter an external auditor requested 12 months of expense documentation for two employees as part of a SOX 404 review. David spent 4 hours assembling the data from email folders, Excel files, and forwarded approval chains. Some records were incomplete. The auditor noted the manual process as a control weakness. David's Finance Director asked him to have a better system ready for the next audit cycle.

**Current Workaround**:
> David searches email by sender for expense emails, downloads all attachments, manually assembles a timeline in Excel, cross-references with payroll records to confirm reimbursement dates, and exports to PDF. Approximately 4 hours per employee per audit. For the most recent SOX review, this took 3 days for 4 employees.

**Success Metric**:
> David can generate a complete audit-ready expense report for any employee, any date range, in under 2 minutes from the finance dashboard (traced to persona Time Constraints: "Compliance report generation: 15 minutes" — noting that the 2-minute generation time plus 13 minutes of review still fits in the 15-minute window). Zero control weaknesses attributable to expense records in the next SOX audit.

**Priority**: P0

**Business Rules Applied**: BR-011

**Acceptance Criteria**:

```gherkin
# Happy path — single employee audit report
GIVEN an auditor has requested 12 months of expense history for Jordan Chen (employee ID: EMP-0147)
WHEN David navigates to Finance > Compliance Reports, enters Employee = "Jordan Chen", Date Range = "April 1, 2025 – March 31, 2026", and taps Generate
THEN the report generates within 2 minutes
AND the output includes: every expense submitted (report ID, date, amount, category, payment method), every approval action (approver name, date, timestamp), every rejection with reason, every reimbursement (date, amount, method), and the full audit log for each record
AND the report is downloadable as PDF or CSV

# Report format — audit trail fields
GIVEN a generated compliance report for Jordan Chen
WHEN the auditor reviews it
THEN each expense line item shows: Expense ID, Submission date, Expense date, Vendor, Amount, Currency (if not USD, original amount shown), Category, GL Code, Payment Method, Receipt attached (Y/N) or MRA filed (Y/N), Approval chain with names/dates, Reimbursement date and amount, Any flags (duplicate, per diem over, late submission), and the timestamp of every status change

# 7-year data retention (BR-011)
GIVEN an auditor requests records from 7 years ago (March 2019)
WHEN David searches for records from that period
THEN records from that period are available and the report generates successfully
AND a note appears: "Records from this period are stored in long-term archive. Report generation may take up to 5 minutes."

# Export fails — graceful error
GIVEN David requests a compliance report for an employee with 3 years of data
WHEN a system timeout occurs during generation
THEN the system shows: "Report generation is taking longer than expected. You will receive an email at david@company.com when it's ready. Error ID: RPT-20260402-881."
AND no partial report is downloaded

# Immutability of audit log (BR-011)
GIVEN David attempts to export the admin audit log
WHEN he navigates to Settings > Admin Audit Log and taps Export
THEN the log exports as a CSV including all expense actions, approval actions, and admin configuration changes
AND any attempt to delete a log entry via API returns: "Audit log entries cannot be modified or deleted. Contact compliance@company.com if you believe a log entry is in error."
```

**Feature**: F-010 (Finance Reconciliation & QuickBooks Export)

**PV Walkthrough**:

```
PV-007: David generates an audit report in under 15 minutes while an auditor waits
Context: It is 2:15 PM. An external auditor is on the phone with David requesting
documentation for Jordan Chen's last 12 months of expenses. The auditor says they need
the report before the end of business (5 PM). David has never used the compliance
report feature before today.

Step 1: David navigates to Finance > Compliance Reports. Can he:
  - Find the feature without a help search?
  - Understand the parameter options (employee, date range, format) without reading documentation?

Step 2: David generates the report for Jordan Chen, April 2025 – March 2026.
  - Does the report generate in under 2 minutes?
  - Does the output include approval chain details with timestamps?
  - Is the format legible to an auditor who has never used this system?

Step 3: David exports the report as PDF and sends to the auditor.
  - Can he export in PDF and CSV from the same screen?
  - Is the report self-explanatory — will the auditor need David to explain what they're looking at?

Error path: The report takes over 2 minutes to generate.
  - Does the system communicate an ETA rather than showing a spinning loader indefinitely?
  - Does David receive an email when it's ready, so he doesn't have to stay on the screen?

Success metric: David can go from "auditor request received" to "PDF report emailed to auditor"
in under 15 minutes, without assembling any data manually.
(From PER-003 Time Constraints: "Compliance report generation: 15 minutes; auditor is waiting")
```

---

## US-008: Cross-Persona Handoff — End-to-End Expense Lifecycle

**As** Jordan Chen (Submitter) → Maria Rodriguez (Approver) → David Kim (Finance)
**I want** the system to move an expense report from Jordan's submission through Maria's approval to David's reimbursement processing without any actor having to ask another actor "did you see my thing?"
**So that** Jordan is reimbursed within 5 business days of final approval, Maria never has a stale queue, and David always has clean approved data ready for month-end close

**Real Why**:
> The current process is a broken telephone: Jordan emails Maria, Maria forwards to finance@, David manually processes. Each handoff is a potential point of failure — an email missed, a forward going to the wrong person, a payroll deadline not communicated. A report that Jordan submitted in February still hasn't been reimbursed in late March because it got stuck at the handoff between Maria and David, and nobody knew.

**Current Workaround**:
> None — there is no cross-persona visibility. Each actor works in isolation. The only feedback loop is Jordan asking Maria "did you get my expense report?" and Maria asking David "did you see the one I forwarded?"

**Success Metric**:
> End-to-end time from Jordan's submission to reimbursement reaches ≤7 business days for reports under $500 and ≤10 business days for reports at or above $500 (traced to Jordan's "How They Measure Their Own Success": "days-to-reimbursement target ≤5 business days after approval" + BR-010's 5-business-day reimbursement SLA after final approval, plus up to 2 days for approval itself).

**Priority**: P0

**Business Rules Applied**: BR-001, BR-010, BR-011

**Acceptance Criteria**:

```gherkin
# End-to-end happy path — personal card expense under $500
GIVEN Jordan submits Expense Report #47 on Monday March 23 at 9:00 AM: $214.50 personal card, 2 receipts attached, both under $75 threshold met
WHEN the system processes the submission
THEN Maria receives a push notification at 9:01 AM: "Jordan Chen has submitted Expense Report #47 ($214.50) for your approval."
AND Maria approves the report at 2:30 PM Monday
AND Jordan receives a push notification at 2:31 PM: "Expense Report #47 approved by Maria Rodriguez. Reimbursement of $214.50 expected by Friday March 28 (5 business days)."
AND David sees the expense in his Finance queue as "Approved — pending reimbursement"
AND David marks the expense as reimbursed on Thursday March 27 (payroll run)
AND Jordan receives: "Expense Report #47 has been reimbursed: $214.50 to your payroll on March 27."

# End-to-end — dual approval ($500+)
GIVEN Jordan submits Report #51: $847.50 personal card, client entertainment, all receipts attached
WHEN Maria approves on Day 1 (first leg, BR-001)
THEN David receives: "Expense Report #51 from Jordan Chen ($847.50) requires your approval (Approval 2 of 2). Maria Rodriguez approved on [date]."
AND David approves on Day 2
AND Jordan receives: "Expense Report #51 has received both required approvals. Reimbursement of $847.50 expected by [date] (5 business days)."

# SLA breach notification — David hasn't marked reimbursement (BR-010)
GIVEN Report #47 was approved on Monday March 23
AND it is now Friday March 28 at 5:00 PM (T+5 business days) and the expense has not been marked as reimbursed
WHEN the SLA timer fires
THEN David receives: "SLA breach: Reimbursement for Jordan Chen Report #47 ($214.50) is overdue. Required by March 28. Last action: Approved by Maria Rodriguez on 3/23."
AND the Finance Director receives the same escalation: "Finance SLA breach: [Report details]. Please follow up with David Kim."

# Status visibility — Jordan checks in without asking Maria
GIVEN Report #47 was submitted 3 days ago and is still showing "Pending Approval — Maria R."
WHEN Jordan opens the app and taps Report #47
THEN he sees a timeline: Submitted 3/23 9:00 AM → Pending Approval (Maria Rodriguez) → [approval date pending]
AND he does NOT see an "Ask Maria" button or any mechanism that would cause him to contact Maria directly
AND the expected approval timeline shows: "Most expense reports are approved within 2 business days."

# Complete audit trail — all three actors visible (BR-011)
GIVEN Report #47 has been submitted, approved, and reimbursed
WHEN David exports the audit trail for this report
THEN the trail shows: Jordan submitted 3/23 9:00 AM, Maria approved 3/23 2:30 PM, David marked reimbursed 3/27 4:15 PM, payroll reference REF-2026-0327-447
AND all timestamps are in UTC
AND no actor can modify these records
```

**Feature**: F-003 (Approval Workflow), F-004 (Dual Approval), F-009 (Status & Notifications), F-010 (Finance Reconciliation)

**PV Walkthrough**:

```
PV-008: Full lifecycle test — submission to reimbursement notification
Context: Jordan submits Report #47 on Monday morning. We follow the report through
all three actors' experiences to verify that no actor ever has to ask another actor
for status information.

Step 1 (Jordan): Jordan submits Report #47 at 9:00 AM on Monday.
  After submission, can he answer WITHOUT contacting anyone:
  - Who has the report right now?
  - What is the expected approval timeline?
  - What will happen next and when will he be notified?

Step 2 (Maria): Maria receives the notification at 9:01 AM.
  Can she, without any additional context from Jordan:
  - See everything she needs to make an approval decision?
  - Approve the report in under 90 seconds on mobile?
  - Confirm that Jordan will be notified of her action?

Step 3 (Jordan): Jordan receives the approval notification at 2:31 PM.
  Can he answer:
  - When exactly will he be reimbursed?
  - Does he need to take any action, or is it automatic?
  - Who to contact if the reimbursement doesn't arrive on time?

Step 4 (David): David sees Report #47 in his Finance queue.
  Can he:
  - Mark it as reimbursed in under 2 clicks when payroll runs?
  - See the expected SLA date clearly?
  - Confirm that Jordan will receive a notification when he marks it?

Step 5 (Jordan): Jordan receives reimbursement notification.
  Cross-persona handoff verification:
  - Did Jordan have to contact Maria or David at any point?
  - Did Jordan know at all times where his report was and what happened next?
  - Was the reimbursement within the stated 5-business-day window?

Success metric: Zero actor-to-actor direct contacts required. Jordan goes from
"expense submitted" to "reimbursement confirmed" in ≤7 business days for a
$214.50 single-approval report, without sending a single Slack message or email
about this report.
(Traces to BR-010: 5-business-day SLA from final approval; Jordan's persona success metric:
≤5 business days from submission to payment, assuming same-day approval.)
```

---

## Story Coverage Matrix

| Story | Persona | Scenario | Features | Business Rules |
|-------|---------|----------|---------|---------------|
| US-001 | Jordan | Happy path with receipt | F-001, F-002, F-003 | BR-001, BR-002, BR-003, BR-006 |
| US-002 | Jordan | Missing receipt / affidavit | F-002, F-012 | BR-002, BR-003 |
| US-003 | Jordan | International expense | F-002, F-006 | BR-005, BR-006, BR-007 |
| US-004 | Maria | Batch approval mobile | F-003, F-004 | BR-001, BR-005, BR-009 |
| US-005 | Maria | Flagging/duplicate | F-007, F-003 | BR-008, BR-009 |
| US-006 | David | Monthly QuickBooks export | F-010 | BR-006, BR-011 |
| US-007 | David | Compliance report / audit trail | F-010 | BR-011 |
| US-008 | Jordan + Maria + David | End-to-end handoff | F-003, F-004, F-009, F-010 | BR-001, BR-010, BR-011 |

---

## Related Documents

- [personas.md](personas.md) — Persona definitions referenced by each story
- [business_rules.md](business_rules.md) — Rules referenced in acceptance criteria
- [features.md](features.md) — Features each story maps to
- [workflows.md](workflows.md) — Workflows these stories exercise

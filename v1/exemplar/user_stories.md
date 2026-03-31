# User Stories: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 3 (User Story Quality). Every story maps to a persona decision (not a feature), uses GIVEN/WHEN/THEN with concrete data, has at least one error path with specific error message text, and references business rule IDs. Success metrics are numeric and traceable to the persona's "how they measure success" section in personas.md. Compare generated stories against this document when scoring.

---

## Overview

These stories cover the full expense lifecycle — from Jordan capturing a receipt outside a restaurant to David closing the books at month-end. Each story represents a decision a persona must make, not a feature they will use.

**Primary Personas**: PER-001 (Jordan, Submitter), PER-002 (Maria, Approver), PER-003 (David, Finance)

**Related Workflows**: workflows.md#expense-submission-and-reimbursement, workflows.md#monthly-finance-reconciliation

---

## Epic: Expense Submission

### US-EXPENSE-001: Submit a Standard Expense with Receipt

**As a** Jordan Chen (Field Sales Rep, PER-001)
**Role/Permissions**: Submitter — can create and submit expense reports; cannot approve, export, or view other employees' expenses
**I want to** capture a receipt immediately after a business purchase and submit it for reimbursement before I leave the parking lot
**So that** the reimbursement clock starts today, not when I eventually get around to sorting through crumpled receipts on Friday night

**Real Why**:
> Right now I photograph receipts to my camera roll and compile them into a report once a week. By the time I submit, I've spent 45 minutes sorting, I've lost at least one receipt, and I've submitted something outdated. The reimbursement then takes another 3–4 weeks. I've had $900 sitting unreimbursed for 6 weeks while carrying a balance on my personal credit card. If I could submit the moment I have the receipt, reimbursement would start that day.

**Current Workaround**:
> Photo to camera roll → pull out paper receipt and put in jacket pocket → at week's end, find crumpled receipts, photograph them individually, compile summary in email body, send to manager. ~1 in 5 receipts is missing by the time I compile.

**Success Metric**:
> Jordan can capture a receipt and submit a single-line expense in under 90 seconds (currently 45 minutes/week for a batch of 8–12 receipts). First-pass acceptance rate (no rejections) reaches 95%+ (currently estimated 75% due to missing receipts and wrong categories). Traceable to PER-001 "How They Measure Their Own Success": zero reports sent back, 5 days to reimbursement.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — meal with receipt, personal card
GIVEN I am logged in as Jordan on my iPhone
  AND I just paid $47.50 for a solo business lunch at Chipotle
WHEN I tap the "+" button, tap "Take Photo," photograph the receipt
  AND the system OCR-reads the amount as $47.50 and merchant as "Chipotle"
  AND I confirm the amount, select category "Meals - Solo Business," select payment method "Personal Card"
  AND I enter the business purpose "Client call prep, working lunch"
  AND I tap "Submit"
THEN the expense is submitted with status "Pending Approval"
  AND I see a confirmation: "Expense submitted — awaiting Maria Rodriguez's approval"
  AND Maria receives a push notification: "Jordan Chen submitted a $47.50 expense for approval"
  AND I can see the expense in "My Expenses" with status "Pending Approval" and submission timestamp

# OCR auto-fill — verifying pre-fill reduces entry time
GIVEN I photograph a receipt showing $127.00 at "The Capital Grille"
WHEN the OCR processes the image
THEN the amount field is pre-filled with "127.00"
  AND the merchant field is pre-filled with "The Capital Grille"
  AND I only need to confirm or correct the pre-filled values

# Category limit warning — meal over $75/person solo
GIVEN I submit a solo business meal for $95.00
WHEN I tap Submit
THEN I see a warning (not a block): "This meal exceeds the $75/person guideline for solo business meals. An explanation may be required by your approver. Continue?"
  AND if I tap "Continue," the expense is submitted with a BR-016 flag visible to the approver

# Wrong category — submitter tries to submit electronics
GIVEN I try to submit a $150 charge from "Best Buy" under category "Office Supplies"
WHEN I tap Submit
THEN I see: "Electronics and equipment must be purchased through the procurement process. Contact Priya (IT Admin) to initiate a purchase request. This expense cannot be submitted for reimbursement."
  AND the Submit button remains disabled for this line item

# Company card — no reimbursement generated
GIVEN I select "Company Card" as the payment method for a $83.00 hotel charge
WHEN I tap Submit
THEN the expense is submitted with status "Pending Categorization Review"
  AND no reimbursement amount is shown
  AND the expense is flagged as "Company Card — No Reimbursement" in Maria's approval queue
```

**Business Rules Applied**:
- BR-001: Single-approval threshold applies (≤$500) → routes to Jordan's direct manager (Maria)
- BR-003: Receipt attached for $47.50 ≥ $25.00 threshold → submission allowed; if receipt missing, submission blocked with message "Receipt required for expenses of $25.00 or more. Attach a receipt or submit a missing receipt affidavit."
- BR-008: Personal card → full reimbursement workflow; Company card → categorization-only workflow
- BR-016: Solo meal category limit $75/person → warning at $95.00

**How It Looks**:
- **Layout**: Home screen shows "+ New Expense" as a large tappable button (accessible in 1 tap). Camera opens immediately. After photo, a card appears with pre-filled fields from OCR, editable by tap.
- **Components**: Full-screen camera → post-capture card with: amount (large, editable), merchant (pre-filled, editable), category (searchable dropdown), payment method (Personal Card / Company Card / Cash segmented control), business purpose (free text), date (pre-filled with today, editable).
- **Content**: Receipt thumbnail shown at top of card. Amount shown in large font. "Submit" button at bottom, full-width.
- **Interaction**: Tapping the receipt thumbnail opens full-screen receipt view. Category field opens a searchable list with descriptions. Auto-saves draft if Jordan leaves the app mid-entry.
- **States**: Draft (auto-saved), Submitted (immutable), Pending Approval (status badge), Approved (status badge with date), Paid (status badge with payment date and amount).

**PV Walkthrough**:

```
PV-001: Jordan submits a receipt before Uber arrives
Context: Jordan is standing outside a restaurant at 12:48pm. Lunch was $47.50, paid with personal card.
Uber arrives in 8 minutes. Receipt is in hand. Phone is in the other hand. Jordan is trying to capture
this before it gets lost in the jacket pocket.

Step 1: Jordan opens the app (from lock screen widget or recent apps — must not require full unlock + navigation).
  - Can Jordan reach the "New Expense" button in 2 taps or fewer?
  - Does the camera open immediately, or is there an intermediate screen?

Step 2: Jordan photographs the receipt.
  - Does OCR fill the amount ($47.50) and merchant ("Chipotle") automatically?
  - If OCR fails, is manual entry possible in under 30 seconds?

Step 3: Jordan selects category and submits.
  - Is "Meals - Solo Business" findable in under 5 seconds in the category list?
  - Is the Submit button reachable without scrolling?

Step 4: Jordan puts phone away.
  - Did Jordan receive a confirmation that the expense is submitted (not just saved)?
  - Is the confirmation visible without unlocking the phone again?

Success metric: Jordan can go from standing outside restaurant to "expense submitted" confirmation
in under 90 seconds, without removing attention from physical surroundings.
Timing constraint from PER-001 frustration threshold: 3 taps maximum, 60-second total tolerance;
exceeded threshold = receipt goes in pocket, 40% chance never submitted.

RBAC verification:
  - Jordan CAN submit expense → verify it appears in Maria's queue
  - Jordan CANNOT see other employees' expenses → verify search/list view shows only Jordan's records
  - Jordan CANNOT modify an expense after submission → verify submitted expense is read-only
```

**Technical Notes**:
- OCR service must process receipt photo in under 3 seconds on a 4G connection
- Auto-save draft every 10 seconds to prevent data loss if app is backgrounded
- Push notification to approver must fire within 30 seconds of submission

**Out of Scope**:
- Splitting a single receipt across multiple expense categories (separate story US-EXPENSE-SPLIT-001)
- Attaching a receipt to an existing report that was started on desktop

**Dependencies**: Approver notification flow (FEAT-APPROVAL-001)

**Related Stories**: US-EXPENSE-002 (missing receipt), US-EXPENSE-003 (international), US-EXPENSE-004 (Maria approves)

---

### US-EXPENSE-002: Submit an Expense with a Missing Receipt

**As a** Jordan Chen (Field Sales Rep, PER-001)
**Role/Permissions**: Submitter
**I want to** submit an expense I genuinely cannot find a receipt for, using a missing receipt affidavit, so that I can still get reimbursed without being forced to eat the cost
**So that** a lost receipt doesn't mean a lost reimbursement

**Real Why**:
> I lose receipts. It happens — I stuff them in a pocket after a rushed meal, the coat goes to the dry cleaner, and the receipt disappears. Under the current process, a missing receipt usually means the expense gets kicked back from finance weeks later and I have to decide whether to fight it or give up. I need a way to attest that the expense was real and legitimate without needing a piece of paper.

**Current Workaround**:
> Either skip the expense entirely (out of pocket permanently) or email finance with a written explanation and hope they accept it. Acceptance rate is inconsistent — depends on who reviews it. No official process exists.

**Success Metric**:
> Jordan can submit a missing receipt affidavit in under 3 minutes. Affidavit-backed expenses are processed through the normal approval flow with zero additional steps for Jordan. Approval rate for affidavit expenses is tracked (target: 80%+ approved first pass). Traceable to PER-001 "How They Measure Their Own Success": zero reports sent back, first-pass acceptance rate ≥ 95%.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — missing receipt affidavit within limit
GIVEN I have a $55.00 expense from "Airport Taxi" with no receipt
  AND I have submitted 4 affidavits this calendar year (under the 10-affidavit limit per BR-006)
WHEN I tap "New Expense," enter the amount $55.00, category "Transportation"
  AND I tap "I don't have a receipt"
  AND the system shows the Missing Receipt Affidavit form
  AND I fill in: Date: March 15 2026, Vendor: Airport Taxi, Amount: $55.00, Business Purpose: "Transport to SFO for customer meeting with Acme Inc."
  AND I check the certification checkbox: "I certify this expense was incurred for legitimate business purposes and the receipt is unavailable"
  AND I tap "Submit with Affidavit"
THEN the expense is submitted with a "Missing Receipt - Affidavit" indicator
  AND Maria's approval queue shows a yellow "Affidavit" badge on this expense
  AND I see: "Expense submitted — your manager will see that a receipt was not available"

# Affidavit annual limit reached
GIVEN I have submitted 10 affidavits in the current calendar year
WHEN I try to use "I don't have a receipt" for a new $35.00 expense
THEN I see: "You have reached the maximum number of missing receipt affidavits for this year (10). Contact your manager or Finance to proceed."
  AND the Submit button is disabled
  AND a "Contact Finance" link is shown pointing to David's contact info

# Expense under $25 threshold — no affidavit needed
GIVEN I have a $18.00 parking expense with no receipt
WHEN I submit the expense without attaching a receipt
THEN the system accepts the submission without requiring a receipt or affidavit (BR-003 threshold not met)

# Late submission combined with affidavit — 35 days after purchase
GIVEN the expense date is 35 days ago (March 15; today is April 19)
  AND I am submitting a $55.00 affidavit-backed expense
WHEN I tap Submit
THEN I see a warning: "This expense is 35 days old. Late submissions may require Controller approval and could affect reimbursement timing."
  AND the expense is submitted with both a Late Submission flag (BR-004) and Affidavit flag (BR-006)
  AND Maria's queue shows both flags on the item

# Approver rejects affidavit — insufficient business purpose
GIVEN Maria is reviewing Jordan's $55.00 affidavit-backed expense
  AND the business purpose is "taxi" (insufficient detail)
WHEN Maria taps "Reject" and selects reason "Insufficient business purpose explanation"
THEN Jordan receives a push notification: "Expense rejected — your approver needs more detail about the business purpose"
  AND Jordan can edit the business purpose and resubmit without starting a new affidavit
```

**Business Rules Applied**:
- BR-003: Receipt required for ≥ $25.00; affidavit (BR-006) is the exception mechanism
- BR-006: Affidavit must include 5 required fields; limit of 10/year; 3 per report
- BR-004: Late submission flag applied for expenses >30 days old
- BR-017: Approver rejection triggers BR-017 POL-001 (Receipt missing or insufficient) flow

**How It Looks**:
- **Layout**: "I don't have a receipt" text link appears below the receipt upload area when a receipt hasn't been attached and the amount is ≥ $25.00.
- **Components**: Tapping the link opens an inline form (not a modal) with the 5 required fields and a certification checkbox. "Submit with Affidavit" button replaces the standard Submit button.
- **States**: Affidavit form has a "Submitted" state (read-only after submission), visible in the expense detail view.

**PV Walkthrough**:

```
PV-002: Jordan submits a missing receipt from a business trip 3 weeks ago
Context: Jordan is reviewing last month's bank statement at home on a Sunday evening.
Spots a $55 charge from an airport taxi that was never reimbursed.
Pulls up the email from March 15 confirming the Acme Inc. customer visit to verify the date.
No receipt exists. Jordan needs to decide: fight for $55 or give up.

Step 1: Jordan opens the app and finds the "New Expense" flow.
  - Is the "I don't have a receipt" option clearly visible without Jordan having to know it exists?
  - Does the option appear only when a receipt hasn't been attached?

Step 2: Jordan fills in the affidavit form.
  - Are the 5 required fields clearly labeled?
  - Is the certification checkbox explained in plain language, not legal jargon?

Step 3: Jordan submits and sees the outcome.
  - Is it clear to Jordan that the expense is submitted for Maria's review (not rejected by the system)?
  - Does Jordan see that Maria will see the "Affidavit" indicator?

Success metric: Jordan can find and use the affidavit flow in under 3 minutes without
any prior training or help documentation.
Timing constraint from PER-001 time constraints: 10–15 minutes for a weekly batch session;
affidavit must not require a separate session.

RBAC verification:
  - Jordan CAN submit affidavit → verify affidavit appears in Maria's queue with correct badge
  - Jordan CANNOT bypass the certification checkbox → verify Submit is disabled until checkbox is checked
  - Jordan CANNOT submit more than 10 affidavits/year → verify block at limit
```

**Out of Scope**:
- Admin configuration of the affidavit limit (separate admin story)
- Affidavit approval workflow requiring Finance dual-review for >$100 (separate configuration)

---

### US-EXPENSE-003: Submit an International Expense in Foreign Currency

**As a** Jordan Chen (Field Sales Rep, PER-001)
**Role/Permissions**: Submitter
**I want to** submit an expense I paid in Euros during a business trip to Germany without doing currency conversion math manually
**So that** I get reimbursed the correct USD amount and the accounting records show both the foreign currency amount and the exchange rate used

**Real Why**:
> International trips are a nightmare for expenses. I'm looking at a €142 receipt and I need to figure out today's exchange rate, calculate the USD amount, and document which rate I used. I've gotten this wrong twice — once I used the wrong date's rate and finance had to correct it. Once I forgot to document the source of the rate at all and the report came back. It's manual work that's easy to get wrong and creates downstream accounting problems.

**Current Workaround**:
> Google the exchange rate for the purchase date, multiply manually, type the USD amount in the email report, note the exchange rate source in the email body. Finance has to verify the math. If the rate is wrong, the whole report bounces back.

**Success Metric**:
> International expense submission takes the same time as domestic (under 90 seconds). Zero reports sent back due to missing or incorrect exchange rate documentation. USD equivalent calculated by the system, not the submitter. Traceable to PER-001 success metric: zero reports sent back.

**Priority**: P2 (High)

**Acceptance Criteria**:

```gherkin
# Happy path — Euro expense with card statement rate
GIVEN I am submitting a €142.00 restaurant receipt from Berlin, Germany
  AND the purchase date was March 18, 2026
WHEN I tap "New Expense," toggle the "Foreign Currency" option
  AND I select currency "EUR — Euro" from the dropdown
  AND I enter the foreign amount: 142.00
  AND I select exchange rate source: "Credit Card Statement"
  AND I enter the exchange rate: 1.0856 (as shown on my card statement)
  AND I enter category "Business Meals - With Clients" and business purpose "Team dinner with Bosch procurement team"
THEN the system displays the USD equivalent: $154.16 (142.00 × 1.0856)
  AND I see: "Reimbursement will be issued in USD: $154.16"
  AND the receipt threshold check applies to the USD equivalent ($154.16 > $25.00 threshold → receipt required)
  AND I can submit with the receipt attached

# Per diem election for international travel
GIVEN I traveled to Tokyo, Japan from March 18–22, 2026 (5 days)
  AND the State Department per diem rate for Tokyo is $250/day (per BR-011)
WHEN I tap "Add Per Diem" and enter the destination "Tokyo, Japan" and travel dates
THEN the system displays: "Per diem rate: $250.00/day × 5 days = $1,250.00 (first/last day at 75%: $1,125.00)"
  AND I confirm the claim
  AND no individual meal receipts are required for this trip

# Missing exchange rate source — system blocks submission
GIVEN I enter a foreign currency expense but leave the "Exchange Rate Source" field blank
WHEN I tap Submit
THEN submission is blocked with message: "Exchange rate source is required for foreign currency expenses. Select: Credit Card Statement, Federal Reserve H.10 rate, or IRS Yearly Average Rate."
  AND the Exchange Rate Source field is highlighted in red

# Exchange rate seems incorrect — system warns
GIVEN I enter a EUR amount of €142.00 and exchange rate of 0.92
  AND the Federal Reserve H.10 rate for EUR on March 18, 2026 was 1.0845
WHEN I tap Submit
THEN I see a warning (not a block): "The entered exchange rate (0.92) differs significantly from the Federal Reserve rate on March 18, 2026 (1.0845). Please verify your rate is correct."
  AND I can proceed after confirming or correcting the rate
```

**Business Rules Applied**:
- BR-011: Foreign currency required fields (foreign currency, amount, exchange rate source, exchange rate value)
- BR-011a: Three valid exchange rate sources; source must be documented
- BR-011b: International per diem uses State Department rates, not GSA
- BR-011c: Receipt threshold applies to USD equivalent
- BR-003: Receipt required if USD equivalent ≥ $25.00
- BR-007: Per diem (if domestic — GSA rates) vs. BR-011b (international — State Department rates)

**PV Walkthrough**:

```
PV-003: Jordan submits international expenses from a 3-day Germany trip
Context: Jordan just returned from Berlin, 7 days ago. Has 4 receipts: one in Euros (restaurant),
one in Euros (taxi), one in USD (hotel billed in USD via corporate card), and mileage for driving
a rental car. Jordan is at home, laptop open, trying to close out the trip expenses before the
30-day deadline. This is the first international trip submission in the new app.

Step 1: Jordan opens the app and starts a new expense report.
  - Is the "foreign currency" option discoverable without reading documentation?
  - Is the currency dropdown searchable by country name as well as currency code?

Step 2: Jordan enters the Euro restaurant receipt.
  - Does the system explain what "Exchange Rate Source" means in plain English?
  - Is the USD equivalent calculated and shown before Jordan submits?

Step 3: Jordan enters the hotel (USD, company card) and confirms no reimbursement for that line.
  - Does the company card path work correctly for an international hotel charge?

Step 4: Jordan elects per diem for the other meal days.
  - Does the system automatically look up the State Department rate for Berlin?
  - Is the first/last-day 75% proration calculated automatically?

Success metric: Jordan can close out all expenses from a 3-day international trip in under
15 minutes (currently 45–60 minutes with manual currency conversion and email compilation).
Timing constraint: 10–15 minute session window from PER-001 time constraints.

RBAC verification:
  - Jordan CAN submit foreign currency expenses → verify system accepts the submission
  - Jordan CANNOT manually override the USD equivalent calculation → verify amount field is read-only after rate entry
```

---

## Epic: Approval

### US-EXPENSE-004: Approve a Batch of Pending Expenses While Between Meetings

**As a** Maria Rodriguez (Regional Sales Manager, PER-002)
**Role/Permissions**: Approver — can view and approve/reject expenses from her direct reports; cannot see other teams' expenses; cannot approve her own expenses (BR-009)
**I want to** review and approve 10–15 routine pending expense reports in a single 5-minute session on my phone
**So that** my team is never waiting more than 24 hours for my approval and I never become the bottleneck that delays their reimbursements

**Real Why**:
> Right now approving expenses means opening Gmail, finding email threads with Word attachments, opening each one, reading it, replying "approved," and trying to track which ones I've already done. If I have 12 pending items across email and DMs, it takes me 20+ minutes to clear them. I can't do 20 minutes between meetings. So I let them pile up, which means reps wait longer, which means I get Slack messages asking about their money.

**Current Workaround**:
> Email search for "expense" → open each attachment → reply "approved" → try to remember which ones were done. High cognitive load per item, no batch action available. Average time to clear 12 items: 22 minutes.

**Success Metric**:
> Maria can approve 12 routine expenses in under 7 minutes on mobile (currently 22 minutes). Approval queue is cleared to zero by end of each business day. Zero expenses older than 24 hours in queue at end of day (currently 3–5 items typically age 3–7 days). Traceable to PER-002 "How They Measure Their Own Success": zero approval delays, zero compliance findings.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — batch approve routine expenses
GIVEN I am Maria, logged into the app on my iPhone
  AND I have 14 pending expenses in my approval queue
  AND 11 of them are routine (no flags, amounts under $100, receipts attached)
WHEN I open the Approvals screen
THEN I see a list of 14 items sorted by submission date (oldest first)
  AND each item shows: submitter name, amount, category, submission date, and any flags
  AND 3 items show warning badges (1 "Affidavit," 1 "Possible Duplicate," 1 "Late Submission")
  AND I can long-press or tap a multi-select checkbox to select multiple items
WHEN I select the 11 clean items and tap "Approve Selected (11)"
THEN a confirmation modal shows: "You are about to approve 11 expenses totaling $847.22. Continue?"
WHEN I tap "Confirm"
THEN all 11 expenses are approved simultaneously
  AND each submitter receives a push notification: "[Expense title] has been approved"
  AND my queue now shows 3 remaining items (the flagged ones)
  AND I see: "11 expenses approved. 3 items require individual review."

# Single approve with review — affidavit-backed expense
GIVEN one of my pending items is Jordan's $55.00 taxi with a Missing Receipt Affidavit
WHEN I tap that item to open it
THEN I see the full expense detail on one screen:
  - Jordan's name, submission date and time
  - Amount: $55.00, Category: Transportation, Payment Method: Personal Card
  - Business Purpose: "Transport to SFO for customer meeting with Acme Inc."
  - Affidavit: "Receipt unavailable — employee certified expense as legitimate"
  - Receipt thumbnail: [Affidavit icon]
  AND I have two primary actions: "Approve" and "Reject" both visible without scrolling

# Reject with reason — insufficient documentation
GIVEN I tap Reject on an expense with an insufficient business purpose ("taxi")
WHEN I select reject reason "Insufficient business purpose" and add note "Please describe the client meeting or business activity"
  AND I tap "Send Rejection"
THEN Jordan receives a push notification: "Expense rejected: Insufficient business purpose. Tap to view feedback."
  AND the expense returns to Jordan's queue in "Rejected — Action Required" state
  AND the expense is removed from my queue

# Dual approval item — routed to David after my approval
GIVEN Jordan has submitted a $1,200 expense report (triggers BR-002 dual approval)
WHEN I approve the report
THEN the status changes from "Pending Manager Approval" to "Pending Finance Approval"
  AND David receives a notification: "Expense report from Jordan Chen ($1,200.00) requires your approval"
  AND I see the item in my queue as "Approved by you — awaiting Finance"
  AND the item is no longer actionable for me

# Conflict of interest — cannot approve own expense (BR-009)
GIVEN I am Maria, and I submitted my own $340 expense report
WHEN I open the Approvals screen
THEN my own expense is NOT visible in my queue
  AND the expense has been automatically routed to my manager (VP Sales) per BR-009
  AND I can see my own submitted expense in "My Expenses" with status "Pending [VP Sales Name]'s Approval"
```

**Business Rules Applied**:
- BR-001: Single approval applies for amounts ≤ $500; Maria's approval completes the chain
- BR-002: Dual approval required for >$500; Maria's approval moves to Finance queue
- BR-009: Maria cannot approve her own expenses → auto-rerouted to her manager
- BR-006: Affidavit flag visible in approval queue
- BR-010: Duplicate flag shown as warning badge; Maria must investigate before approving flagged item

**How It Looks**:
- **Layout**: Approvals screen opens to a list view (not cards) for efficient scanning on mobile. Each row: submitter avatar + name (left), amount (right, large), category + date (below name), flag badges (below amount).
- **Components**: Multi-select checkbox appears on long-press. "Approve Selected" button appears at bottom of screen when 1+ items selected. Badge colors: yellow = affidavit; orange = late submission; red = duplicate flag.
- **Interaction**: Tapping a row opens the full detail view. Approve and Reject are large, full-width buttons at the bottom of the detail view, always visible without scrolling. Swipe-right to approve (optional shortcut), swipe-left to reject.
- **States**: Empty queue: "You're all caught up. No pending approvals." Loading: skeleton list. Refreshing: pull to refresh.

**PV Walkthrough**:

```
PV-004: Maria clears her approval queue during a 5-minute break between client calls
Context: Maria's 10am call ended at 10:55. Her next call starts at 11:00. She has 5 minutes.
She knows she has a backlog because three reps Slacked her about expenses. She opens the app
standing in the hallway, phone in one hand.

Step 1: Maria opens the Approvals screen.
  - Is her queue immediately visible (no loading > 1 second)?
  - Can she see at a glance which items are routine (no flags) vs. need attention?
  - Is the total count of pending items visible without counting rows?

Step 2: Maria multi-selects the routine items.
  - Is multi-select discoverable (long-press or a clear "Select" button)?
  - Can she select 10 items in under 20 seconds?

Step 3: Maria approves the batch.
  - Does the confirmation show the total dollar amount so she can sanity-check?
  - Does the approval complete in under 3 seconds?
  - Is her queue count updated immediately?

Step 4: Maria handles the 3 flagged items.
  - Can she open the flagged item and understand the issue in under 10 seconds?
  - Are Approve and Reject both visible without scrolling?

Success metric: Maria can clear a 12-item queue (9 clean, 3 flagged) in under 7 minutes,
with the 3 flagged items requiring individual review.
Timing constraint from PER-002 frustration threshold: 90–120 seconds per individual item;
batch action must complete all clean items in under 3 minutes.

RBAC verification:
  - Maria CAN approve her direct reports' expenses → verify approvals succeed
  - Maria CANNOT see expenses outside her team → verify filtered view is enforced
  - Maria CANNOT approve her own expenses → verify self-submitted expense is absent from her queue
  - Maria CANNOT approve amounts >$2,000 as sole approver → verify route to Finance after her approval
```

---

### US-EXPENSE-005: Flag a Suspected Duplicate Expense

**As a** Maria Rodriguez (Regional Sales Manager, PER-002)
**Role/Permissions**: Approver
**I want to** be shown a side-by-side comparison when the system detects a probable duplicate, so that I can make an informed decision without having to remember what I approved 2 weeks ago
**So that** I stop accidentally approving the same expense twice and protect the company from a pattern of fraud I can't currently detect

**Real Why**:
> I approved a $195 "client dinner" twice from the same rep in a 3-week period. Both submissions had slightly different vendor names (the rep may have typed it differently, or the place has two names). The amounts were exactly the same. I had no idea I'd already approved it. Finance caught it at month-end and it became an HR issue. I should not have to remember every expense I've approved in the past month to avoid this.

**Current Workaround**:
> None. Maria has no way to check for duplicates. She approves based on whether the expense "looks right." Finance catches duplicates at month-end reconciliation, after reimbursement has already been issued.

**Success Metric**:
> Duplicate detection rate of ≥ 90% of true duplicates flagged before approval. False positive rate ≤ 15% (legitimate similar expenses incorrectly flagged). Time to resolve a duplicate flag: under 4 minutes for Maria. Zero duplicate reimbursements in monthly Finance reconciliation (target; currently 2–3 per quarter). Traceable to PER-002 "How They Measure Their Own Success": zero compliance findings attributable to Maria's approvals.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — high confidence duplicate detected and blocked
GIVEN Jordan submitted $195.00 at "The Capital Grille" on March 10
  AND Jordan is now submitting $195.00 at "Capital Grille" (no "The") on March 21
  AND the first submission was already approved
WHEN Jordan submits the second expense
THEN the system detects a High Confidence Duplicate (same amount, same fuzzy-matched vendor within 11 days)
  AND the expense is flagged before entering Maria's queue
  AND Maria's queue shows the item with a red "High Confidence Duplicate" badge
WHEN Maria opens the item
THEN she sees a side-by-side comparison:
  | Field | March 10 Submission | March 21 Submission |
  |-------|--------------------|--------------------|
  | Date | March 10, 2026 | March 21, 2026 |
  | Vendor | The Capital Grille | Capital Grille |
  | Amount | $195.00 | $195.00 |
  | Status | APPROVED | Pending Review |
  AND Maria sees two actions: "Reject as Duplicate" and "Approve (Override — requires written justification)"
WHEN Maria taps "Reject as Duplicate"
THEN the expense is rejected with reason "Duplicate of approved submission [March 10 ID]"
  AND Jordan receives: "Expense rejected: Possible duplicate of your approved submission from March 10. Review and contact your manager if you believe this is an error."
  AND the rejection is logged in the audit trail

# Approver override — legitimate similar expense
GIVEN Jordan had a business dinner at The Capital Grille on March 10 ($195.00) and a separate client dinner there on March 21 ($195.00) — two real events
WHEN Maria reviews the duplicate flag and the two receipts show different dates and different guests on the attendee list
  AND Maria taps "Approve (Override)"
  AND the system requires a written justification: Maria writes "Confirmed two separate events — see attendee lists on both receipts"
THEN both expenses are approved
  AND the override and justification are logged in the audit trail (BR-014)
  AND Finance can see the override flag in the monthly export

# Probable duplicate warning — approver can proceed without override
GIVEN Jordan submitted $48.00 at "Starbucks" on March 8 and $46.50 at "Starbucks" on March 11
  AND the fuzzy match confidence is 85% but amounts differ by 3.2%
WHEN Maria opens the item
THEN she sees a yellow warning badge: "Possible duplicate — similar expense approved March 8 ($48.00)"
  AND she can approve without an override justification
  AND her approval is logged as "Approved with duplicate warning present"
```

**Business Rules Applied**:
- BR-010: Duplicate detection logic — High Confidence (exact amount + fuzzy vendor + ≤7 days) blocks and requires Finance review; Probable Duplicate (any 2 of 3) shows warning
- BR-014: All duplicate flags, overrides, and override justifications logged immutably
- BR-017: Confirmed duplicate escalates per POL-004

---

## Epic: Finance Operations

### US-EXPENSE-006: Run Monthly Export to QuickBooks

**As a** David Chen (Controller, PER-003)
**Role/Permissions**: Finance Reviewer — can view all expenses, approve/reject at Finance level, export data; cannot configure approval thresholds or manage users
**I want to** generate a QuickBooks-ready export of all approved expenses for the month in one action, with pre-validated data and zero manual field mapping
**So that** the monthly close takes 90 minutes instead of 6 hours and I never discover a data error after posting to QuickBooks

**Real Why**:
> The last two days of every month I'm not doing finance — I'm doing data archaeology. Three admins maintain three spreadsheets in three different formats. I spend 4 hours combining them into a single file, then 2 more hours fixing errors before I can import to QuickBooks. Last month I discovered a formula error in column G at hour 5, which invalidated 6 weeks of expense data and required me to re-export from scratch. This is a systems failure, not a finance function.

**Current Workaround**:
> Collect 3 spreadsheets from admins → copy/paste into master Excel file → run VLOOKUP for duplicates → fix formatting and category codes → export CSV → import to QuickBooks → fix field mapping errors → post journal entry. Total: 6 hours across 2 days.

**Success Metric**:
> Monthly QuickBooks export completed in under 90 minutes (from "start reconciliation" to "export posted to QuickBooks"). Zero manual field remapping required in any given month. Zero data errors discovered post-export. Contribution to days-to-close reduction from 4 days to 2 days (David's manager's stated goal). Traceable to PER-003 "How They Measure Their Own Success": monthly reconciliation under 2 hours, zero audit findings.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — clean month-end export
GIVEN it is March 31, 2026, end of month
  AND 87 expense reports have been fully approved this month
  AND 4 expense reports are still pending approval (not included in export)
  AND all 87 approved reports have receipts or affidavits attached
WHEN I open Finance > Export > Monthly Export
  AND I select date range: March 1 – March 31, 2026
  AND I select export type: "Reimbursements (Personal Card + Cash)"
THEN I see a pre-export summary:
  - 87 approved reports, total $14,847.33
  - 0 validation errors
  - 4 reports pending (not included, listed with submitter names)
  AND I click "Generate Export"
THEN a CSV file is generated in QuickBooks Online import format with correct column headers:
  "Date, Description, Account, Debit, Credit, Memo, Name" mapped to QuickBooks fields
  AND I can download the file
  AND upon import to QuickBooks, all 87 transactions post without error

# Pre-export validation catches unmapped category
GIVEN 3 of the 87 approved expenses have category "Team Event" which has no QuickBooks mapping configured
WHEN I run the pre-export validation
THEN I see: "3 expenses have unmapped categories and will be excluded from the export until mapped:
  - Category 'Team Event' has no QuickBooks account code. Configure mapping before exporting, or proceed with manual classification."
  AND I can either: (a) configure the mapping (Settings > Category Mapping) and re-run, or (b) proceed and the 3 items are flagged as UNMAPPED in the export file

# Company card export — separate file
GIVEN I select export type: "Company Card Categorization"
WHEN I generate the export
THEN a separate CSV is generated for the 23 company card expenses this month
  AND this CSV maps to the corporate card liability account in QuickBooks, not the employee payables account
  AND the two exports (reimbursements and company card) have different QuickBooks account targets

# Export run mid-month
GIVEN I run an export on March 15 for cash-flow planning purposes
WHEN I select date range March 1 – March 15 and all statuses including "Pending Approval"
THEN I can generate a planning export (clearly marked "PLANNING — NOT FOR POSTING") showing total liability by status
  AND the system prevents me from importing this file to QuickBooks (file header contains "PLANNING ONLY — DO NOT IMPORT")
```

**Business Rules Applied**:
- BR-013: Export format, required fields, QuickBooks mapping
- BR-008: Separate export flows for personal card (reimbursement) vs. company card (categorization)
- BR-014: Export action logged in audit trail with David's user ID, timestamp, and records included

---

### US-EXPENSE-007: Generate Compliance Report for External Audit

**As a** David Chen (Controller, PER-003)
**Role/Permissions**: Finance Reviewer
**I want to** pull a complete, immutable audit trail for any expense in the system — showing every action taken, by whom, and when — and export it to PDF in under 5 minutes
**So that** I never again spend 14 hours reconstructing approval chains from email threads when auditors arrive

**Real Why**:
> We've been through two audits. Both times, the auditors asked to see the approval trail for 12–15 specific expenses. I spent 14 hours on audit 1 reconstructing it from email timestamps. On audit 2 it was 11 hours. The answer should be: look it up in the system, print, done. Instead it's: find the email thread, find the reply chain, screenshot the timestamps, compile into a document. It's embarrassing and it's a liability.

**Current Workaround**:
> Search Gmail for submitter name + expense keyword → find relevant email thread → reconstruct approval chain from Reply-All timestamps → screenshot and compile into Word doc → send to auditors. Time per expense: 1–1.5 hours. Time for audit of 12 expenses: 14 hours.

**Success Metric**:
> Complete audit trail for any expense pulled and exported to PDF in under 5 minutes (currently 1–1.5 hours per expense). Zero audit findings attributable to missing or incomplete audit trail documentation. SOX Section 404 control evidence available on demand. Traceable to PER-003 "How They Measure Their Own Success": zero audit findings attributable to expense documentation gaps.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — pull audit trail for a specific expense
GIVEN an auditor has asked about expense report ID EXP-2026-0312-0047
WHEN I navigate to Finance > Audit > Search and enter "EXP-2026-0312-0047"
THEN I see the expense detail and a chronological audit timeline showing:
  - 2026-03-12 14:22:07 UTC — Jordan Chen submitted expense report (IP: 172.16.0.4)
  - 2026-03-12 14:22:07 UTC — System: Duplicate check passed (no matches found)
  - 2026-03-12 16:45:33 UTC — Maria Rodriguez approved expense (IP: 10.0.1.88)
  - 2026-03-12 16:45:34 UTC — System: Reimbursement record created, SLA due 2026-03-19
  - 2026-03-17 11:03:22 UTC — David Chen included in monthly export (export ID: EXP-EXPORT-2026-03-002)
  - 2026-03-18 09:14:55 UTC — Reimbursement processed (ACH confirmation: ACH-2026-0318-7734)
  AND every event shows: action, actor (name + user ID), timestamp (UTC and Pacific Time), and IP address

WHEN I tap "Export to PDF"
THEN a PDF is generated containing: expense detail, receipt attachment(s), complete audit timeline, and a system-generated certification statement
  AND the PDF filename is: "AuditTrail_EXP-2026-0312-0047_exported-2026-03-31.pdf"
  AND the export itself is logged in the audit trail

# Search by employee and date range
GIVEN an auditor asks for all expenses submitted by Jordan Chen in Q1 2026
WHEN I search by employee "Jordan Chen" and date range "Jan 1 – Mar 31, 2026"
THEN I see a list of all 47 expense reports submitted by Jordan in that period
  AND I can select all and batch-export audit trails to a ZIP file
  AND the batch export completes in under 60 seconds

# Attempt to modify audit trail — blocked
GIVEN I am David (Finance Reviewer role) looking at an audit trail entry
WHEN I try to edit or delete any audit trail entry
THEN there is no edit or delete option — the audit trail is read-only with no modification controls
  AND if I attempt to modify via API, I receive HTTP 403 with message "Audit trail is immutable. Modification of audit records is prohibited."

# Missing audit entry — system alert
GIVEN an expense exists with a gap in the audit trail (no approval event between submission and reimbursement)
WHEN the system's daily integrity check runs
THEN an alert is sent to David and Priya: "Audit trail integrity error — expense EXP-2026-XXXX-XXXX is missing required approval event. Investigation required."
```

**Business Rules Applied**:
- BR-014: Immutable audit trail required; every state change logged
- BR-015: Data retention 7 years; no deletion
- BR-013: Export action itself is logged per BR-014

---

## Epic: End-to-End Handoff

### US-EXPENSE-008: Complete End-to-End Expense Lifecycle — Submit to Reimbursement Confirmation

**As a** Jordan Chen (Field Sales Rep, PER-001), with handoffs to Maria Rodriguez (PER-002) and David Chen (PER-003)
**Role/Permissions**: Submitter (Jordan), Approver (Maria), Finance Reviewer (David)
**I want to** submit an expense and receive a confirmation with a specific payment date within 24 hours of submission
**So that** I never have to wonder where my money is or whether anyone has seen my expense report

**Real Why**:
> The emotional core of this problem is: I spent my own money on a business trip, and I have to wait 3–4 weeks in silence to find out if or when I'm getting it back. That silence creates anxiety. I Slack my manager asking about it, which she perceives as an interruption. She feels pressured. I feel like I'm begging. The whole dynamic is broken. What I need is confirmation that the process is moving, with a date I can plan my finances around.

**Current Workaround**:
> Submit expense by email → silence for 1–3 weeks → send Slack to manager ("hey, did you see my expense report?") → manager replies "yes I'll look at it" → more silence → money shows up in paycheck with no corresponding notification. Jordan learns the reimbursement happened retroactively.

**Success Metric**:
> Jordan receives a push notification within 24 hours of submission confirming the expense has been approved (or explaining why it hasn't been). Jordan receives a second notification with a specific payment date within 5 business days of approval. Zero "when will I be paid?" Slacks to managers. Traceable to PER-001 goal: reimbursement within 5 business days of trip end; PER-002 goal: zero "did you see my expense?" messages; PER-003 goal: SLA compliance rate ≥ 95%.

**Priority**: P1 (Critical)

**Acceptance Criteria**:

```gherkin
# Full lifecycle — single approval path
GIVEN Jordan submits a $245.00 expense report on Monday March 10 at 9:00am
  AND the report contains 3 line items with receipts attached
  AND all line items are under $500 total (single approval applies per BR-001)

# Step 1 — Submission confirmation (immediate)
WHEN Jordan submits
THEN Jordan immediately sees: "Submitted — awaiting Maria Rodriguez's approval"
  AND Jordan receives a push notification: "Expense submitted ✓ — Maria Rodriguez will receive a notification"

# Step 2 — Approver notification (within 30 seconds)
THEN Maria receives a push notification: "New expense for approval: Jordan Chen — $245.00 (3 items)"
  AND the expense appears at the top of Maria's approval queue

# Step 3 — Approval (Maria approves the same day, 2:30pm)
WHEN Maria taps Approve in her queue
THEN the expense status changes to "Approved"
  AND Jordan receives a push notification: "Your $245.00 expense has been approved by Maria Rodriguez. Reimbursement expected by March 17 (5 business days)."
  AND the notification includes the specific payment date: March 17, 2026

# Step 4 — Reimbursement processing (within 5 business days)
WHEN Finance processes the reimbursement on March 15 (within the 5-day SLA)
THEN Jordan receives a push notification: "Reimbursement of $245.00 has been processed. Expected in your bank account within 1–2 business days via direct deposit."
  AND the expense status in Jordan's "My Expenses" view shows: "Paid — March 15, 2026"

# SLA breach — notification to David
GIVEN Maria approves an expense on March 10
  AND the SLA due date is March 17 (5 business days)
  AND by March 16 (1 business day before due), Finance has not processed the reimbursement
THEN David receives an alert: "SLA at risk: 1 expense approaching 5-day reimbursement deadline by tomorrow. Jordan Chen — $245.00."
  AND if March 17 passes without processing, David receives: "SLA breached: Jordan Chen — $245.00 was not processed within 5 business days of approval."
  AND Jordan does NOT receive a failure notification until 3 business days past SLA (giving Finance a cure window)
```

**Business Rules Applied**:
- BR-001: Single approval — routes to Maria, reimbursement after Maria's approval
- BR-012: 5-business-day SLA from final approval to payment
- BR-014: All lifecycle events logged with timestamps

---

### US-EXPENSE-009: Deploy and Configure the Expense Tool for 50 Employees

**As a** Priya Kapoor (IT Admin — PER-004)
**Role/Permissions**: Admin — can create departments, configure approval routing, provision/deprovision users, set policy thresholds, manage integrations, and view all audit logs. Cannot submit or approve expenses.
**I want to** deploy the expense tool, configure all approval routing rules, connect QuickBooks and the SSO provider, and provision all 50 employees
**So that** the tool is live within 2 weeks of kickoff with zero employee lockouts and David can close month-end without a manual spreadsheet step

**Real Why**:
> I've deployed 4 tools in the last 18 months. The failure mode is always the same: I spend the first two weeks reading documentation and the third week undoing misconfigured integrations. The last payroll tool took 6 weeks to stabilize because the SSO integration required manual group mapping that nobody warned me about. I need a deployment path where I know what's going to break before I hit it, not after.

**Current Workaround**:
> No expense management tool exists. David manually exports 3 spreadsheets from department admins, reconciles them in Excel, and imports to QuickBooks. This takes 6 hours at month-end and has already produced one import error that required a re-export.

**Success Metric**:
> The tool is live within 14 calendar days of kickoff. Zero employees are locked out at go-live. David runs his first month-end export from the tool within 30 days of go-live. No "I can't log in" support tickets filed in the first 30 days.

**Priority**: P1 (Critical — nothing works until this is done)

**Acceptance Criteria**:

```gherkin
# Happy path — SSO provisioning
GIVEN Priya has connected the company's SAML 2.0 identity provider (Okta) via the Admin Integration panel
WHEN she runs "Sync Users from IdP"
THEN all 50 employees are provisioned with their correct department, manager assignment, and role
  AND Priya receives a summary: "50 users synced. 2 users have no manager assigned — manual routing required."

# Approval routing configuration
GIVEN Priya opens the Approval Routing configuration panel
WHEN she sets rule: Department = "Sales", threshold = $500, primary approver = "Maria Chen", secondary approver = "David Kim"
THEN a simulation confirms: $499 → routes to Maria only; $501 → routes to Maria then David

# QuickBooks integration
GIVEN Priya connects via OAuth using the company QuickBooks Online account
WHEN the connection is verified
THEN the system shows: "Connected to QuickBooks Online — [Company Name]. Ready to export."
  AND Priya can run a test CSV export for a sample expense without posting to the live ledger

# Deprovisioning SLA (BR-005)
GIVEN Marcus Webb is terminated and Priya deactivates his account in the IdP
WHEN the IdP sync runs
THEN within 4 hours, Marcus's access is revoked across all expense tool functions
  AND any pending reports with Marcus as submitter are frozen: "Account deactivated — Finance review required"
  AND Marcus's manager receives notification of frozen reports

# Edge case — circular approval routing
GIVEN Priya configures a routing rule where Manager A approves Manager B's expenses
  AND Manager B approves Manager A's expenses
WHEN she saves the routing configuration
THEN the system flags: "Circular approval detected: [Manager A] ↔ [Manager B]. Configure an independent approver to comply with SOX Section 302 (BR-009)."
  AND the save is blocked until the circular dependency is resolved
```

**Business Rules Applied**:
- [[business_rules#BR-009]] — SOX 302 conflict-of-interest → circular routing blocked
- [[business_rules#BR-005]] — 4-hour deprovisioning SLA from IdP sync
- [[business_rules#BR-011]] — 7-year audit log retention, preserved even after deprovisioning

**PV Walkthrough**:

```
PV-PRI-001: Deploy and configure — first day of go-live window
Context: Monday morning, 2 weeks before agreed go-live. Priya is at her desk with admin credentials,
an Okta admin session open, and David's email with the QuickBooks account credentials. She needs
to complete SSO connection, user sync, routing configuration, and QuickBooks integration today
so she has 9 days of testing before go-live.

Step 1: Connect Okta (SAML 2.0). Can Priya:
  - Complete the SAML 2.0 handshake without contacting support?
  - Confirm the connection succeeded before proceeding?

Step 2: Sync users. Can Priya:
  - Confirm all 50 users were provisioned with correct department and manager?
  - Identify the 2 users with no manager assigned and manually set their routing?

Step 3: Configure routing rules. Can Priya:
  - Set the Sales routing rule in under 30 minutes?
  - Run a simulation to confirm correct routing without submitting a real expense?

Step 4: Connect QuickBooks. Can Priya:
  - Complete OAuth and confirm the connection in under 10 minutes?
  - Run a test export she can inspect before go-live?

Success metric: Priya completes all 4 steps — SSO, user sync, routing rules, QuickBooks — within
3 hours. Tool is ready for employee testing by 11am on day 1.

RBAC verification:
  - Priya CAN access Admin panel, provision users, configure routing, connect integrations.
  - Priya CANNOT submit, approve, or access the Finance export view.
  - If Priya attempts the Finance export: "Admin access only — this function is not available to your account."
```

**Out of Scope**: Multi-company QuickBooks support; custom RBAC role creation beyond 3 predefined roles.

**Related Stories**: US-EXPENSE-006 (QuickBooks export — what Priya's integration enables for David)

---

## Story Status Summary

| ID | Title | Priority | Persona | Status |
|----|-------|----------|---------|--------|
| US-EXPENSE-001 | Submit standard expense with receipt | P1 | Jordan (PER-001) | Exemplar |
| US-EXPENSE-002 | Submit with missing receipt affidavit | P1 | Jordan (PER-001) | Exemplar |
| US-EXPENSE-003 | Submit international expense | P2 | Jordan (PER-001) | Exemplar |
| US-EXPENSE-004 | Batch approve while mobile | P1 | Maria (PER-002) | Exemplar |
| US-EXPENSE-005 | Flag suspected duplicate | P1 | Maria (PER-002) | Exemplar |
| US-EXPENSE-006 | Monthly QuickBooks export | P1 | David (PER-003) | Exemplar |
| US-EXPENSE-007 | Compliance audit trail report | P1 | David (PER-003) | Exemplar |
| US-EXPENSE-009 | Deploy and configure tool for 50 employees | P1 | Priya (PER-004) | Exemplar |
| US-EXPENSE-008 | End-to-end lifecycle handoff | P1 | Jordan → Maria → David | Exemplar |

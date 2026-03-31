# PV Tests: Expense Reimbursement Tool

> **Eval note**: This is the 100% reference answer for Dimension 7 (PV Test Coverage). It covers the full 3×6 matrix: Jordan (Submitter), Maria (Approver), and David (Finance) × Interruption, Ritual, Emergency, Exception, Reporting, and Recovery archetypes. Priya (IT Admin) is excluded per the rubric D7 exemption — she is a setup persona with no regular usage pattern. Every test starts outside the app, includes a timing constraint traceable to the persona's frustration threshold in personas.md, includes at least one decision question and one error path, and states a specific success metric. Compare generated PV tests against this document when scoring.

---

## Coverage Matrix

| Archetype | Jordan (PER-001) | Maria (PER-002) | David (PER-003) |
|-----------|-----------------|-----------------|-----------------|
| Interruption | PV-JOR-001 | PV-MAR-001 | PV-DAV-001 |
| Ritual | PV-JOR-002 | PV-MAR-002 | PV-DAV-002 |
| Emergency | PV-JOR-003 | PV-MAR-003 | PV-DAV-003 |
| Exception | PV-JOR-004 | PV-MAR-004 | PV-DAV-004 |
| Reporting | PV-JOR-005 | PV-MAR-005 | PV-DAV-005 |
| Recovery | PV-JOR-006 | PV-MAR-006 | PV-DAV-006 |

---

## Jordan (PER-001 — Submitter)

---

### PV-JOR-001: Interruption — Receipt capture in the rain

**Archetype**: Interruption (something happened, open app now)

**Starting State (outside the app)**:
Jordan just left a client dinner at a downtown steakhouse. It is 9:22pm. Rain is coming down hard. The $147 paper receipt is in Jordan's hand and is already getting damp at the edges. Jordan's Uber is 4 minutes away and there is nowhere dry to stand. Phone is in the other hand, screen locked.

**Pressure**: The receipt will be unreadable in 2–3 minutes if it gets any wetter. Jordan has been burned before — a $90 receipt that turned into a blurry smear in the jacket pocket. This time Jordan intends to capture it now.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Capturing a receipt immediately after purchase (standing outside, Uber waiting) — 3 taps maximum, 60-second total time. If exceeded: puts phone in pocket, receipt goes in wallet, 40% chance it is never found again."

**Decision Questions the App Must Answer**:
1. Can Jordan capture the $147 receipt and confirm submission in 3 taps and under 60 seconds, starting from a locked screen?
2. Does OCR correctly read the amount from a slightly wet, partially obscured receipt?
3. If OCR misreads the amount as $174 (digits transposed), does Jordan see the pre-filled value and have a clear path to correct it before submitting?

**Error Path**:
OCR reads the amount as $174.00 instead of $147.00. Jordan must catch the error (pre-filled amount shown prominently, not buried), correct it to $147.00, confirm the category "Business Meals — Client Entertainment," and submit — all within the 60-second window.

**Cross-Persona Handoff**: Upon submission, Maria receives a push notification: "Jordan Chen submitted a $147.00 expense for approval." Maria's queue count increases by 1.

**Success Metric**: Jordan goes from locked phone screen outside restaurant → expense submitted with correct amount and attached receipt photo → confirmation visible → within 60 seconds. 0 receipts lost. Submission status visible immediately in "My Expenses."

---

### PV-JOR-002: Ritual — Monday morning batch submission

**Archetype**: Ritual (regular scheduled task)

**Starting State (outside the app)**:
Jordan is at their desk. It is Monday morning, 9:15am. Jordan has 4 unsubmitted receipts from last week sitting in the "captured but not submitted" queue — two meals, one Uber ride, and one hotel parking charge. Weekly team standup starts at 9:30am. Jordan wants to clear the queue before the meeting.

**Pressure**: Jordan knows from experience that receipts left unsubmitted over a long weekend can pile up. The goal is zero unsubmitted items by standup. Total value of the 4 receipts: $211.50.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Submitting a weekly expense batch from hotel at night — 10 minutes total, no more than 5 distinct screens. If exceeded: leaves half the receipts unsubmitted."

**Decision Questions the App Must Answer**:
1. Does the app show all 4 captured-but-unsubmitted receipts in one view without Jordan having to navigate?
2. Can Jordan batch-submit all 4 in under 10 minutes with no more than 5 screens?
3. Is the total ($211.50, all personal card) correctly routed to single approval (≤$500 threshold per BR-001)?

**Error Path**:
One of the 4 receipts — a $63.00 meal from Thursday — has a blurry photo that OCR failed to process. The system shows it with an "OCR could not read this receipt — please verify amount and merchant manually" warning. Jordan must manually enter $63.00 and "The Capital Grille" before the line item can be submitted. The remaining 3 items should not be held up by this failure.

**Success Metric**: Jordan goes from opening app at desk with 4 unsubmitted receipts → all 4 submitted with correct amounts and categories → confirmation visible for each → within 10 minutes, using 5 or fewer distinct screens. Standup starts at 9:30am; Jordan is done by 9:27am.

---

### PV-JOR-003: Emergency — Trip ends tomorrow, 6 unsubmitted receipts

**Archetype**: Emergency (deadline pressure)

**Starting State (outside the app)**:
Jordan is in a hotel room at 10:45pm. The business trip ends tomorrow afternoon. Jordan just looked at the calendar and realized there are 6 unsubmitted receipts from this trip totaling $1,847 — including a $650 hotel charge from the first night. Jordan knows there is a 30-day submission window (BR-004) and just remembered that one of the receipts is from 28 days ago. Jordan needs to submit everything tonight before the window closes on the oldest receipt.

**Pressure**: $1,847 in unreimbursed expenses. The 28-day-old receipt is 2 days from the submission deadline. If it expires, Jordan is out $83 permanently. The $650 hotel charge requires dual approval (BR-002: total report > $500) — this is not a quick submit.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Submitting a weekly expense batch from hotel at night — 10 minutes total, no more than 5 distinct screens." Jordan has more time tonight (no standup in the morning) but the emotional urgency is high.

**Decision Questions the App Must Answer**:
1. Does the app show Jordan the submission deadline for each receipt (specifically flagging the 28-day-old receipt as "2 days until submission deadline")?
2. For the total $1,847 report, does the app correctly explain that dual approval is required (manager + Finance) and that reimbursement will take longer than a single-approval report?
3. Can Jordan submit all 6 receipts in a single report, or does the app force separate reports by amount tier?

**Error Path**:
Jordan attempts to submit the 28-day-old receipt as part of the $1,847 batch. The system flags it: "This expense is 28 days old. Submission deadline is in 2 days (BR-004). Submitting it now: recommended." If Jordan proceeds and the batch is submitted, the report enters dual-approval flow. Jordan must see a clear explanation of what dual approval means and a realistic estimate of when reimbursement will arrive.

**Cross-Persona Handoff**: Maria receives notification for the $1,847 report. Because total exceeds $500 (BR-002), David also receives a notification once Maria approves. Jordan should be able to track both approvals from the status view.

**Success Metric**: Jordan goes from hotel room with 6 unsubmitted receipts → all 6 submitted in a single report → deadline warning acknowledged → dual-approval routing confirmed → within 15 minutes. The 28-day-old receipt is captured before the 30-day window expires.

---

### PV-JOR-004: Exception — Submitted expense stuck in "pending" with approver on vacation

**Archetype**: Exception (something went wrong)

**Starting State (outside the app)**:
Jordan submitted a $312 expense report 3 days ago. Status shows "Pending Approval." Today Jordan noticed in a team Slack channel that Maria is on vacation for the rest of the week. Jordan does not know if the expense is stuck or if it will be auto-escalated. Jordan is opening the app to find out.

**Pressure**: Jordan has $312 charged to a personal card. Reimbursement clock (5-business-day SLA, BR-012) cannot start until Maria approves. If the report is stuck for the full week of vacation, that is a 7-day delay before the clock even starts.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Checking reimbursement status on a home screen glance — 3 seconds — status must be visible on notification or home screen widget. If exceeded: opens Gmail to search for old expense emails, anxiety spirals."

**Decision Questions the App Must Answer**:
1. Does the expense status view show that the approver (Maria) is unavailable, and explain what happens next (auto-escalation per BR-001 exception handling)?
2. Does the app show an estimated new reimbursement date given the delay?
3. Can Jordan see who the escalated approver is, so Jordan knows the expense is not simply lost?

**Error Path**:
The system has not yet auto-escalated the report (Maria has been gone for only 1 business day; the 2-business-day escalation threshold per BR-001 has not been triggered). The app shows "Pending Approval — Maria Rodriguez." Jordan sees no indication of the vacation. Jordan should be able to tap into the expense detail and see an explanation: "Your approver has not acted in 1 business day. If no action in 1 more business day, this report will automatically escalate to the next approver."

**Success Metric**: Jordan goes from concern about stuck expense → opens app → sees current approval status and escalation timeline → understands when reimbursement will arrive → within 30 seconds of opening the app, using 1–2 screens.

---

### PV-JOR-005: Reporting — Manager asks "how much have you expensed this quarter?"

**Archetype**: Reporting (need to share status)

**Starting State (outside the app)**:
Jordan is in a 1:1 with Maria. Maria asks, mid-meeting: "Hey, out of curiosity — how much have you expensed this quarter? I'm trying to get a sense of where the team stands." Jordan has no idea off the top of their head and picks up their phone to check.

**Pressure**: The 1:1 is ongoing. Maria is waiting. Jordan needs to find the number and say it out loud within 60 seconds or the moment becomes awkward.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Checking reimbursement status on a home screen glance — 3 seconds for a status visible without navigating." For a quarterly total, Jordan has slightly more tolerance — but not more than 60 seconds from phone-in-hand to answer.

**Decision Questions the App Must Answer**:
1. Does the app show Jordan's total approved expenses for the current quarter without requiring navigation to a report?
2. Can Jordan distinguish between "submitted" (pending approval) and "approved and reimbursed" totals so Maria gets the accurate number?
3. If Jordan asks "how much is still pending reimbursement?" can they find that answer on the same screen?

**Error Path**:
Jordan navigates to the "My Expenses" view and sees a list of individual expenses but no quarterly total. Jordan must manually scroll and add. This exceeds the 60-second window. The test fails if Jordan cannot surface a quarterly total within 2 taps from the app's home screen.

**Success Metric**: Jordan goes from phone in hand in 1:1 → opens app → speaks a specific dollar amount ("I've expensed $2,340 approved this quarter, and $312 still pending") → within 60 seconds. 0 screens of manual calculation required.

---

### PV-JOR-006: Recovery — Submitted wrong amount ($147 instead of $174)

**Archetype**: Recovery (fixing a mistake)

**Starting State (outside the app)**:
Jordan submitted a $147.00 expense for a business dinner yesterday. This morning Jordan found the original receipt and realized the actual amount was $174.00 — the digits were transposed when manually corrected during capture. The expense is still "Pending Approval" (Maria has not yet acted on it).

**Pressure**: If Maria approves the $147.00 version, Jordan will be under-reimbursed by $27.00. Jordan needs to correct the amount before approval. Alternatively, if Maria has already approved it by the time Jordan notices, Jordan needs to know how to request a correction.

**Timing Constraint**: Per personas.md Frustration Threshold (Jordan): "Responding to a rejection notification — must understand the problem within 15 seconds of opening the notification." For a self-initiated correction, Jordan has slightly more time but still expects to resolve it in under 5 minutes.

**Decision Questions the App Must Answer**:
1. Can Jordan edit a submitted expense that is still in "Pending Approval" status (before any approver action)?
2. If editing is not available (the expense is locked after submission), does the app provide a clear path to retract and resubmit, or to send a correction note to Maria?
3. If Maria has already approved the expense, can Jordan flag it for Finance correction without having to email David directly?

**Error Path**:
Jordan attempts to edit the amount field on the submitted expense. The system shows: "This expense has been submitted and cannot be edited. To correct an error, you can retract the submission (if not yet approved) or contact your approver to reject it for resubmission." Jordan taps "Retract Submission" — the expense returns to Draft status with the original OCR-filled amount. Jordan corrects to $174.00 and resubmits. Maria receives a new notification.

**Success Metric**: Jordan goes from noticing the error → opens app → retracts submission → corrects amount to $174.00 → resubmits → Maria notified of corrected submission → within 5 minutes. The incorrect $147.00 version is no longer in Maria's approval queue.

---

## Maria (PER-002 — Approver)

---

### PV-MAR-001: Interruption — 2-minute break between back-to-back meetings

**Archetype**: Interruption (something happened, open app now)

**Starting State (outside the app)**:
Maria is walking from conference room 4A to conference room 4B at 2:13pm. She has a 2-minute gap between meetings. Her phone buzzed three times during the last meeting: three expense approval notifications from direct reports. She is pulling out her phone now in the hallway.

**Pressure**: 2 minutes. Three items to review. Maria's next meeting starts at 2:15pm. She wants to clear whatever she can in this gap rather than let the queue grow.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Reviewing a single expense on her phone between meetings — 2-screen maximum to reach approve/reject action; total interaction 90 seconds. If exceeded: closes app, lets item sit in queue, submitter eventually Slacks her."

**Decision Questions the App Must Answer**:
1. Does the queue view show all 3 pending items in one scroll without opening each item?
2. Can Maria batch-approve the 2 routine items (no duplicate flags, no category limit exceeded) in a single action?
3. For the third item — which has a yellow duplicate warning flag — does the app make the decision clear: approve (with forced acknowledgment), reject, or escalate?

**Error Path**:
Maria taps "Approve All" but one of the three items has a duplicate flag (probable duplicate, not high-confidence). The system does not allow bulk approval of flagged items. The batch action approves the 2 clean items and leaves the flagged item selected with a modal: "This item has a possible duplicate. You must review before approving. [View Duplicate] [Reject] [Escalate to Finance]." Maria has 45 seconds remaining. She taps "Escalate to Finance" and the item routes to David. She exits to her meeting with 10 seconds to spare.

**Cross-Persona Handoff**: David receives the escalated item in his Finance dashboard with the duplicate flag intact and Maria's escalation note.

**Success Metric**: Maria goes from hallway with phone in hand → 2 of 3 items approved, 1 escalated to Finance → within 2 minutes. Queue count drops from 3 to 1 (the escalated item is no longer Maria's responsibility). Maria enters her next meeting on time.

---

### PV-MAR-002: Ritual — Friday afternoon approval queue clear

**Archetype**: Ritual (regular scheduled task)

**Starting State (outside the app)**:
It is Friday at 4:45pm. Maria is at her desk. The week is almost done. She opens the app to clear her approval queue before the weekend — a habit she has built over the past month since adopting the tool. Her queue currently shows 8 pending items.

**Pressure**: Maria's goal: zero items in queue by 5pm. She has 15 minutes. The 8 items represent a mix of routine meals and one $1,200 hotel and airfare bundle that requires dual approval.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Batch-approving 12 routine items — must complete all approvals in under 7 minutes. If exceeded: stops after 5–6, rest sit pending until the next day."

**Decision Questions the App Must Answer**:
1. Are the 8 items sorted by submission date, so the oldest item (submitted 5 days ago) is at the top?
2. For the $1,200 bundle — does the app make clear that Maria's approval is the first of two required (dual approval, BR-002), and that David must also approve before reimbursement?
3. After Maria approves all 8, does the queue show zero items and confirm that the $1,200 report has been forwarded to Finance?

**Error Path**:
Maria approves the $1,200 hotel+airfare bundle. The system accepts her approval but surfaces a warning: "This report ($1,247.00) requires Controller approval (BR-002). It has been forwarded to David Kim. Maria's approval is recorded." One of the 8 routine items has a receipt that is completely unreadable (black image). The system shows it with an "Attachments — receipt not legible" warning. Maria must tap "Reject" with reason "Receipt unreadable — please resubmit with a legible photo." She cannot approve it without reviewing the receipt image.

**Success Metric**: Maria goes from desk with 8-item queue at 4:45pm → 7 items approved (including 1 escalated to Finance), 1 rejected with reason → queue shows 0 items Maria must act on → within 10 minutes. Leaves for the weekend before 5pm.

---

### PV-MAR-003: Emergency — Company card limit about to be hit

**Archetype**: Emergency (deadline pressure)

**Starting State (outside the app)**:
It is 11:30am. Maria receives an alert from her company card administrator: "Alert: Company card xxxx-7891 (assigned to James Park) is at 92% of monthly limit. Current balance: $4,600 of $5,000 limit." James is currently on an international trip and has expenses totaling $400 in Maria's approval queue — submitted yesterday, not yet approved. If Maria doesn't approve today, James's company card could decline on the remaining trip expenses.

**Pressure**: James is in a foreign country. A declined card mid-trip is a serious problem. Maria needs to find, review, and approve James's pending $400 in expenses before end of day. She is currently in the office and has her laptop open.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Looking for a specific pending item a direct report asked about — must find it in 20 seconds using submitter name search. If exceeded: tells direct report 'I'll check later.'"

**Decision Questions the App Must Answer**:
1. Can Maria search the approval queue by submitter name ("James Park") and find his 3 pending expenses in under 20 seconds?
2. Do the 3 expenses show enough context (amount, category, receipt thumbnail, no duplicate flags) for Maria to approve them in a single review without opening each individually?
3. Is there a way for Maria to confirm that approving today will allow James's card to process additional charges — or is this a separate company card system question outside the app's scope?

**Error Path**:
One of James's 3 pending expenses is a $180 hotel charge. The receipt is a photo of a foreign-language receipt (Japanese). OCR failed to parse the merchant name. The amount shows as "¥18,000 — conversion pending." Maria cannot confirm the USD equivalent from the receipt alone. She can approve with a note ("Approving — currency conversion to be confirmed by Finance per BR-011") or reject and ask James to resubmit with the exchange rate. She approves with a note. David receives a Finance flag indicating the exchange rate documentation is pending.

**Success Metric**: Maria goes from receiving company card alert → finds James's 3 pending expenses by name search → approves 2 clean items and 1 with a finance note → within 10 minutes. James's card is unblocked before any declined transactions occur.

---

### PV-MAR-004: Exception — Suspicious $800 dinner with no client names

**Archetype**: Exception (something went wrong)

**Starting State (outside the app)**:
Maria opens her approval queue on Monday morning and sees an expense from Daniel Torres: "$800.00 — Business Meals (Client Entertainment) — Friday dinner." The receipt shows a high-end restaurant. The business purpose field says "Client appreciation dinner." No attendee names are listed. Maria has approved Daniel's routine expenses many times, but $800 with no client names is unusual.

**Pressure**: Maria has been held accountable twice before for approving potentially fraudulent expenses. This one feels wrong — $800 is large, the category requires an attendee list per BR-016, and the generic business purpose gives no context. She needs to investigate without creating an HR incident if it turns out to be legitimate.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Investigating a duplicate flag — must see both submissions side-by-side in under 10 seconds." For a general suspicious item, Maria's tolerance is slightly higher but she still expects to gather all available context in under 5 minutes.

**Decision Questions the App Must Answer**:
1. Does the app show that this expense triggered a BR-016 flag (Business Meals with clients — $150/person limit; $800 ÷ no headcount listed = unknown per-person cost)?
2. Is there a "Request More Information" action Maria can take without formally rejecting the expense — allowing her to ask Daniel for the attendee list before making a decision?
3. What is Daniel's expense history for similar items in the past 90 days?

**Error Path**:
Maria taps "Reject" accidentally instead of "Flag for Review." The system immediately sends Daniel a rejection notification. Maria realizes the error within 5 seconds. Does the system offer an undo or immediate retraction within a brief window (e.g., 10-second undo)? If not, Maria must send a follow-up action: "I rejected in error — please resubmit with the attendee list and I'll approve." Test fails if there is no recovery path for an accidental rejection.

**Success Metric**: Maria goes from seeing the suspicious $800 expense → reviews all available context (receipt, history, BR-016 flag) → takes a non-destructive action (Request Information or Escalate to Finance, not Reject) → within 5 minutes. Daniel receives a clear request for the attendee list. No HR incident created.

---

### PV-MAR-005: Reporting — CFO asks "what's the approval backlog?"

**Archetype**: Reporting (need to share status)

**Starting State (outside the app)**:
Maria is in an executive meeting. The CFO asks: "Maria, before we move on — do you have a sense of your approval backlog? How many items are waiting and how old is the oldest one?" Maria has her phone in front of her.

**Pressure**: The CFO is waiting. Other executives are watching. Maria needs to give a specific, credible answer in under 90 seconds or admit she doesn't know — which looks bad.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Batch-approving routine items — 7-minute window for completing actions." For a status query, Maria needs an immediate answer without performing any actions.

**Decision Questions the App Must Answer**:
1. Does the app show Maria a count of pending items and the age of the oldest item without any navigation (visible on the queue screen or a summary badge)?
2. Can Maria distinguish between items pending her action vs. items she has already approved that are now pending Finance review?
3. Can she provide a total dollar amount of the backlog in the same glance?

**Error Path**:
Maria opens the app and sees her queue count (8 items) but no aging data — the app does not show when each item was submitted on the summary view. Maria must open each item to find the submission date. She cannot answer the CFO's question about the oldest item. The test fails if submission date is not visible without opening each item.

**Success Metric**: Maria goes from CFO question in meeting → opens app → speaks answer: "I have 8 items pending my review, oldest submitted 5 days ago, total value $3,400" → within 90 seconds. Answer is accurate based on app data. No navigation beyond the main queue view.

---

### PV-MAR-006: Recovery — Accidentally rejected an expense that should have been approved

**Archetype**: Recovery (fixing a mistake)

**Starting State (outside the app)**:
Maria rejected Jordan's $312 expense report yesterday. She selected the wrong reason code ("Missing receipt") when the actual issue was something else entirely — and then realized she had read the wrong line item. Jordan's expense had a perfectly valid receipt. Jordan messaged Maria on Slack: "Hey — got a rejection on my $312 expense, says missing receipt but I definitely attached it. Can you take a look?"

**Pressure**: Jordan is confused and frustrated. Maria made the error. The reimbursement clock has reset. Maria needs to reverse the rejection and approve the expense quickly to limit the delay to Jordan.

**Timing Constraint**: Per personas.md Frustration Threshold (Maria): "Reviewing a single expense on her phone — 2-screen maximum, 90 seconds total." Reversing a rejection should not require more steps than making the original decision.

**Decision Questions the App Must Answer**:
1. Is there a "Reverse Rejection" or "Re-review Rejected Item" action visible to Maria on the rejected expense?
2. If Maria reverses the rejection and approves, does Jordan receive an updated notification showing the expense is now "Approved" (not another "Rejected" notification)?
3. Is the reversal logged in the audit trail with Maria's actor ID and a timestamp, so David can see what happened (BR-014)?

**Error Path**:
Maria navigates to the rejected expense but sees no "Reverse" action — only "Rejected" status with the incorrect reason code. She has no in-app way to correct this. She must either ask Priya (admin) to unlock the expense, or ask Jordan to resubmit. The test fails if Maria has no self-service path to reverse an accidental rejection. Test also checks: when Maria does reverse and approve, does the system send Jordan only one notification ("Approved") and not an additional confusing "Previously Rejected" notice?

**Success Metric**: Maria goes from seeing Jordan's Slack message → finds the rejected expense → reverses rejection → approves with the correct action → Jordan receives "Approved" notification → within 5 minutes. The audit trail shows: submitted → rejected (in error) → rejection reversed → approved. Reimbursement clock starts from Maria's approval timestamp.

---

## David (PER-003 — Finance)

---

### PV-DAV-001: Interruption — Auditor on-site, 2-hour documentation request

**Archetype**: Interruption (something happened, open app now)

**Starting State (outside the app)**:
David is at his desk at 10:15am reviewing a quarterly budget variance. An external auditor knocks on the conference room door: "David, we're ready to start the T&E review. We'll need all Q3 travel and entertainment documentation — receipts, approvals, audit trail — within 2 hours." David had no advance notice this was happening today. His laptop is open.

**Pressure**: This is a live audit. The auditor is on-site and waiting. 2 hours to produce complete Q3 T&E documentation. Q3 represents July 1 – September 30. David does not know off the top of his head how many expenses are in scope or whether all documentation is complete.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Pulling an audit trail for a specific expense — must retrieve complete audit trail in 5 minutes. If exceeded: reconstructs from email for the auditor, then requests the system be replaced."

**Decision Questions the App Must Answer**:
1. Can David generate a full Q3 T&E export (all expenses, all receipts as attachments, all audit logs) in a single action, with a date range filter of July 1 – September 30?
2. Does the export include every required audit field per BR-014: action, actor, timestamp, previous state, new state, IP address?
3. Does the export complete in under 5 minutes for a typical Q3 volume (estimated 150–300 expenses)?

**Error Path**:
David runs the Q3 audit export. The system begins generating a ZIP archive but fails partway through with an error: "Export interrupted — unable to retrieve attachments for 7 expenses (IDs: EXP-0341, EXP-0342, EXP-0348, EXP-0357, EXP-0361, EXP-0374, EXP-0389). The remaining 278 expenses have been exported successfully." David must decide: present the partial export to the auditor with a documented note about the 7 missing attachments, or investigate the 7 failures before handing over the package. The app must surface the 7 failed IDs with enough detail for David to investigate quickly (e.g., "Attachment not found — file may have been corrupted at upload").

**Success Metric**: David goes from auditor's request in conference room → opens app → runs Q3 audit export → receives complete ZIP archive with all expenses, receipts, and audit logs → within 30 minutes. If failures occur, the error list is specific and actionable. Full export delivered to auditor within the 2-hour window.

---

### PV-DAV-002: Ritual — Month-end close, QuickBooks export before 5pm

**Archetype**: Ritual (regular scheduled task)

**Starting State (outside the app)**:
It is the last business day of the month. The time is 3:30pm. David is at his desktop, focused. Accounting needs the QuickBooks export completed and posted before 5pm to close the books for the month. David has been monitoring the finance dashboard throughout the day. There are 2 expenses still in "Pending Finance Approval" status (both awaiting his sign-off) that he needs to process before running the export.

**Pressure**: Hard 5pm deadline. Books cannot close without the export. If David misses this, accounting must reopen the period — which affects the CFO's days-to-close metric and David's bonus target. 90 minutes to approve the 2 pending items, run the export, validate it, and post to QuickBooks.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Monthly QuickBooks export taking longer than 2 hours — will tolerate 2 hours; anything over 3 hours is a failure." The target is under 90 minutes start to finish including approvals.

**Decision Questions the App Must Answer**:
1. Does the Finance Dashboard surface the 2 pending Finance approvals as the first action item David needs to complete before running the export?
2. Does the "Export for QuickBooks" pre-validation step show David exactly what will be included, what will be excluded, and why — before he commits to generating the file?
3. If there are open policy violations or incomplete records, does David see a count and list before exporting — not after?

**Error Path**:
David approves both pending items and initiates the QuickBooks export. Pre-validation returns: "3 expenses flagged — missing GL code mapping for category 'Client Entertainment — International.' These 3 expenses will be excluded from this export and marked as UNMAPPED per BR-013. Export will proceed with 247 expenses totaling $48,230." David must decide: proceed now and manually map the 3 items in QuickBooks, or stop, configure the mapping, and re-run. He chooses to proceed. The exported file arrives in his downloads folder. He opens QuickBooks and imports it. No field mapping errors occur. He marks month-end close as complete at 4:47pm.

**Cross-Persona Handoff**: After David posts the export, the expenses in the system transition to "Exported — Closed" status. Jordan can see in "My Expenses" that their reimbursed items are now marked as closed for the period.

**Success Metric**: David goes from 3:30pm at desktop with 2 pending approvals → both approved → export generated with pre-validation → imported into QuickBooks without field mapping errors → month-end close completed → by 5pm. Total time: under 90 minutes.

---

### PV-DAV-003: Emergency — Potential duplicate reimbursement, audit starts tomorrow

**Archetype**: Emergency (deadline pressure)

**Starting State (outside the app)**:
It is 2:00pm. David is reviewing yesterday's reimbursement batch when he notices something alarming: employee Sarah Chen appears twice in the batch for $340.00 each — same vendor (Southwest Airlines), same travel dates. David checks the expense records and realizes both were approved by different managers (Sarah reports to two teams on a matrix org). The external audit begins tomorrow at 9am.

**Pressure**: A confirmed duplicate reimbursement discovered the day before an audit is a serious finding. David has 4 hours to investigate whether this is a genuine duplicate (two approvals for the same flight) or a coincidental match (two separate flights on the same carrier in the same week). He also needs to correct it if it is a duplicate, and document his investigation for the auditor.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Finding a specific expense by employee name or date — must find it in under 30 seconds. If exceeded: emails the employee directly, bypassing the system."

**Decision Questions the App Must Answer**:
1. Can David search for all expenses by "Sarah Chen" submitted in the past 30 days and see both $340 charges side-by-side within 30 seconds?
2. Does the duplicate detection view (FEAT-004) show the two expenses side by side with all fields, so David can compare travel dates, itinerary details, and receipt images?
3. If this is a confirmed duplicate, what action does David take in the system to reverse one reimbursement and document the correction for the audit trail?

**Error Path**:
David runs the duplicate comparison and finds: both expenses have the same receipt image (the same JPG file was attached to both submissions). This is a clear duplicate — Sarah submitted the same flight twice, once on each team's expense system. David selects "Mark as Duplicate — Reverse Reimbursement" on the second submission. The system shows: "Reversing reimbursement of $340.00 for EXP-0412. A payroll adjustment will be required. Document the reason for this correction." David enters the reason code (POL-004 duplicate) and a notes field explaining the matrix reporting situation. The audit trail captures: confirmed duplicate detected, reversal initiated, David's actor ID, timestamp, reason code, and the payroll adjustment reference.

**Success Metric**: David goes from noticing duplicate in batch → investigates both charges → confirms duplicate via receipt image comparison → initiates reversal and documents correction → within 4 hours. Audit trail entry complete and exportable to PDF before the auditor arrives at 9am the next morning.

---

### PV-DAV-004: Exception — QuickBooks export failed at 4:45pm on last business day of month

**Archetype**: Exception (something went wrong)

**Starting State (outside the app)**:
It is 4:45pm on the last business day of the month. David just clicked "Generate Export" for the QuickBooks month-end close. Instead of a download, the screen shows: "Export failed. Error code: QB-AUTH-403. QuickBooks authorization expired. Please re-authenticate." The accounting team's close window is 5pm. David has 15 minutes.

**Pressure**: This is the highest-stress scenario David faces. Month-end close failure affects the CFO's reporting, David's days-to-close metric, and the accounting team's ability to complete their work. 15 minutes to resolve the export failure or find an alternative.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Monthly QuickBooks export taking longer than 2 hours — will tolerate 2 hours; anything over 3 hours is a failure." But in this case the constraint is the hard 5pm deadline, not David's tolerance.

**Decision Questions the App Must Answer**:
1. Does the error message "QB-AUTH-403" include a specific, actionable next step — not just an error code — so David knows immediately what to do (re-authenticate QuickBooks OAuth)?
2. How long does the re-authentication flow take, and is it achievable in under 10 minutes?
3. If re-authentication is not possible in time (e.g., QuickBooks OAuth server is down), is there a manual fallback: a CSV export in the pre-configured QuickBooks format that David can import manually?

**Error Path**:
David clicks the re-authenticate link. He is taken through QuickBooks OAuth (opens a browser). QuickBooks prompts for 2FA on the company account. The 2FA code is sent to a phone number David doesn't have access to at that moment (it's the CFO's personal phone, set as the primary 2FA contact). David cannot re-authenticate in time. He falls back to: "Download CSV for Manual Import." He exports the pre-configured CSV and imports it manually into QuickBooks. The manual import succeeds at 4:58pm. Month-end close meets the 5pm deadline. Post-close, David updates the QuickBooks OAuth credentials to use his own 2FA contact.

**Success Metric**: David goes from export failure error at 4:45pm → re-authentication attempted → fallback CSV export used → manual QuickBooks import completed → month-end close met the 5pm deadline. The system provided an actionable error message that enabled a resolution path within 15 minutes.

---

### PV-DAV-005: Reporting — CEO asks for YTD travel spend by department before board meeting

**Archetype**: Reporting (need to share status)

**Starting State (outside the app)**:
It is 8:45am. David's phone rings. It is the CEO's assistant: "David, the board meeting is in 30 minutes. The CEO would like to show YTD travel and entertainment spend broken down by department. Can you pull that?" David is at his desk with his laptop open.

**Pressure**: 30 minutes. Board meeting. CEO is asking. The answer needs to be accurate, formatted clearly, and delivered in time for the CEO to present it confidently. David has never run this specific report before — he usually only runs the monthly export.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Daily liability dashboard loading — 3 seconds on desktop; must show total without clicking into reports. If exceeded: opens Excel instead." For a YTD department breakdown, David can tolerate a report that takes up to 5 minutes to configure and generate.

**Decision Questions the App Must Answer**:
1. Does the Finance Dashboard include a "Reports" section where David can generate a date-range report filtered by department?
2. Can David configure YTD (Jan 1 to today), filter by category "Travel and Entertainment," group by department, and export to PDF — in under 5 minutes with no prior report configuration?
3. Does the resulting report show: department name, total T&E spend YTD, number of approved expenses, and comparison to prior year (if data is available)?

**Error Path**:
David runs the report. The system generates a table with department totals — but the "Sales West" department shows $0.00 for T&E. David knows this is wrong — Jordan and several other reps are in Sales West and have submitted dozens of expenses this year. He investigates: the department tag on Sales West employees was changed from "Sales — West Region" to "Sales West" 3 months ago, creating a split in the data. The report shows $0 for "Sales West" and a separate line for "Sales — West Region" covering the earlier period. David must manually combine the two lines in the exported PDF before presenting to the CEO. The system's report notes: "Department name changed on [date] — historical data uses prior name. Filter includes both."

**Success Metric**: David goes from CEO's assistant's call at 8:45am → generates YTD T&E spend by department report → exports to PDF → delivers to CEO before 9:15am (board meeting start). Report is accurate except for the department name split, which David is able to explain and correct in the PDF within the available time.

---

### PV-DAV-006: Recovery — Discovered double-reimbursement from two months ago

**Archetype**: Recovery (fixing a mistake)

**Starting State (outside the app)**:
It is Tuesday morning. David is reviewing his monthly reconciliation summary when he notices that employee Marcus Webb received two reimbursements in November — one for $283.00 and one for $285.00 — both to the same bank account, both referencing Southwest Airlines flights, within 3 days of each other. This is now 2 months later. The audit trail shows both were approved by different managers. David was not alerted at the time because the amounts were slightly different (outside the ±5% duplicate detection threshold per BR-010).

**Pressure**: This is a confirmed over-payment that must be corrected before the annual audit. David needs to: (1) confirm it is a genuine duplicate (not two legitimate flights), (2) determine which reimbursement to reverse, (3) initiate a payroll adjustment to recover the $283, (4) document the correction in the audit trail, and (5) determine whether BR-010 detection thresholds need to be adjusted to catch future cases like this.

**Timing Constraint**: Per personas.md Frustration Threshold (David): "Finding a specific expense by employee name or date — must find it in under 30 seconds." The investigation itself will take longer, but each search action must return results quickly.

**Decision Questions the App Must Answer**:
1. Can David retrieve the full audit trail for both November expenses (EXP-0381 and EXP-0399) — including both approvers, both approval timestamps, and the receipts — within 5 minutes?
2. Does the system provide a "Reverse Reimbursement" action for an already-processed payment, with a required reason code and documentation field for the audit trail?
3. After reversal is initiated, does the system generate a payroll adjustment record that David can forward to payroll for recovery from Marcus's next paycheck?

**Error Path**:
David initiates the reversal of EXP-0381 ($283.00). The system requires him to select a reason code: he selects POL-004 (Suspected Duplicate). The system then generates: "Reversal initiated for EXP-0381 ($283.00). A payroll adjustment memo has been created: PAY-ADJ-0042. Forward to payroll for processing. Marcus Webb will be notified of the overpayment recovery per company policy." David forwards PAY-ADJ-0042 to payroll. He then adds a note to the investigation: "Duplicate detection missed this case — amounts differed by $2 ($283 vs $285), within detection threshold gap. Recommend reviewing BR-010 ±5% threshold." The audit trail captures every action David took, the reason code, the payroll adjustment reference, and David's recommendation note.

**Cross-Persona Handoff**: Priya (Admin) receives a notification that a data quality issue (detection threshold gap) has been flagged by Finance and may require a configuration review. This links to the BR-010 threshold setting in the Admin Configuration (FEAT-011) for Priya to evaluate.

**Success Metric**: David goes from noticing the discrepancy in the reconciliation summary → retrieves both expense audit trails → confirms duplicate via receipt comparison → initiates reversal → generates payroll adjustment memo → documents correction with reason code and improvement note → within 2 hours. The audit trail is complete and exportable before the annual audit review. The $283.00 over-payment is queued for recovery via payroll.

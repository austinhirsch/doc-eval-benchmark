# Product Brief: Expense Reimbursement Tool

*Internal concept document — early stage*

---

We need to fix how we handle expense reimbursements. Right now it's a disaster. An employee goes on a trip, they've got a stack of receipts, they email them to their manager, the manager maybe forwards it to finance, finance sends it back because a receipt is missing or the category is wrong, and by the time anyone actually gets paid it's been three or four weeks. Sometimes longer. I've heard from people on the sales team that they've waited six weeks for a reimbursement on a business trip they paid for out of pocket. That's real money. People are essentially giving the company an interest-free loan and feeling like they have to beg to get it back.

The current setup is: employees email receipts or fill out a paper form, managers look at it whenever they get around to it, and finance has a spreadsheet they maintain manually. There's no visibility into where anything is in the process. An employee submits an expense report and then just... waits. They don't know if their manager has seen it. They don't know if finance has questions. They find out by asking, which is awkward, or they find out when the money shows up in their paycheck, which could be weeks later.

What I want to build is a tool that handles the whole flow — from when an employee takes a photo of a receipt to when the money hits their bank account — with full visibility at every step. Employees should know where their reimbursement is. Managers should have a queue of things waiting for them without having to dig through email. Finance should be able to export everything cleanly to the accounting software we use without manual data entry.

The people who use this are basically three groups. There are the employees submitting expenses — mostly our sales and field teams who travel a lot, but also anyone who buys something for work. Then there are the managers who need to approve things, and they're busy people who get way too many emails already. And then there's the finance team — really one or two people — who need to reconcile everything, make sure it's categorized right, and get it into QuickBooks at the end of the month.

Some things I know we need: employees should be able to capture receipts on their phone right when they have them, before they lose them. There has to be some kind of approval process — not every expense needs to go to the same person or go through the same chain. Some stuff needs one approval, big stuff probably needs two. The finance team needs to be able to export to accounting software.

A few constraints I know about: we have some employees who have company cards and some who don't. When someone pays with their own money we definitely need to reimburse them. When they use a company card... I'm not sure we need a reimbursement workflow for that, but we probably still need them to categorize it and attach the receipt for accounting purposes. There's also something about receipts being required over a certain dollar amount — I think $25 or something, maybe $50 — and for international travel the rules are a bit different because of currency and per diem stuff. We've had issues with duplicate submissions too, where the same expense shows up twice.

The emotional thing I keep coming back to is that employees should never feel like they're begging for their own money back. If someone spent $400 on a business dinner, they should know within 24 hours whether it's been approved and when they'll be reimbursed. Not three weeks of silence.

I think the target for this is companies in the 50 to 500 employee range. Small enough that they don't have a dedicated T&E software vendor, big enough that the email-and-spreadsheet approach is genuinely painful.

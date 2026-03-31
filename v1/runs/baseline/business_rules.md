# Business Rules: Expense Reimbursement Tool

> **Purpose**: Define enforceable constraints governing expense submission, approval, reimbursement, and compliance. Each rule is traceable to a regulatory source, includes exception handling, specifies an enforcement mechanism, and is referenced by at least one user story or feature.

---

## Overview

**Affected Entities**: Expense Report, Expense Line Item, Approval, Reimbursement, Audit Log, User Account

**Key Stakeholders**: Finance Director (rule owner), Legal/Compliance, IT Administrator (system enforcement), Department Managers (approvers)

**Regulatory Basis**: IRS Publication 463 (Travel, Gift, and Car Expenses), IRS Revenue Procedure 2023-34 (standard mileage rates), GSA Federal Travel Regulation (FTR) 41 CFR Part 301, SOX Sections 302 and 404, company Expense & Travel Policy v1.0

---

## BR-001: Single vs. Dual Approval Thresholds

**Rule ID**: BR-001

**Rule Statement**: Any expense report with a total amount less than $500.00 requires one approval (the submitter's direct manager). Any expense report with a total amount of $500.00 or greater requires two sequential approvals: the direct manager first, then a Finance team member. Both approvals must be obtained before reimbursement is processed.

**Source**: Company Expense & Travel Policy v1.0, Section 3.1. Threshold is a company-defined value; the two-tier structure aligns with internal controls best practice for T&E under SOX Section 404 (management assessment of internal controls over financial reporting).

**Exception Handling**: The Finance Director may approve a single-approver exception for recurring vendor payments or pre-authorized travel packages. Exception must be documented in writing (email to finance@company.com or via in-app exception request), attached to the expense report, and retained for 7 years (BR-011). Exception actor: Finance Director only.

**Enforcement Mechanism**: **Block.** The system routes automatically based on total amount at time of submission. Reports at or above $500.00 cannot advance to "Approved" status until both approvals are recorded. The system displays: *"This report requires two approvals. Approval 1 of 2 received from [Manager Name] on [Date]. Awaiting Finance approval."*

**Referenced by**: US-001, US-004, US-008, F-003 (Approval Workflow), F-004 (Dual Approval Queue)

---

## BR-002: Receipt Requirements

**Rule ID**: BR-002

**Rule Statement**: A receipt is required for any single expense line item with an amount of $75.00 or greater. Receipts are also required for all lodging expenses regardless of amount. For expense line items under $75.00, a receipt is recommended but not required; the submitter's certification is sufficient. This threshold applies to expenses incurred while away from home on business travel. For non-travel local expenses, the threshold is $25.00.

**Source**: IRS Publication 463 (2024 edition), Chapter 5: "How To Prove Expenses." The IRS accountable plan rules require documentary evidence (receipts) for lodging expenses and for any other expense of $75 or more. Source URL: https://www.irs.gov/pub/irs-pdf/p463.pdf. The $25 local expense threshold is company policy.

**Exception Handling**: If a receipt is unavailable (lost, vendor unable to re-issue), the submitter may submit a Missing Receipt Affidavit (MRA) in lieu of the receipt. The MRA must include: vendor name, date, amount, business purpose, and a statement under penalty of company policy that the expense was incurred. MRA approval requires the direct manager's explicit sign-off (separate from the general approval action). MRAs for amounts $200+ require Finance review in addition. Exception actor: Direct Manager (up to $199.99); Finance + Direct Manager (for $200+).

**Enforcement Mechanism**: **Block (for $75+ expenses).** The system prevents submission of any expense line item at or above $75.00 with no receipt attached and no MRA submitted. Error message: *"Receipt required for expenses of $75 or more. Attach a receipt or submit a Missing Receipt Affidavit to proceed."* For items under $75, the system shows a **warning** but does not block: *"No receipt attached. Attaching a receipt reduces the chance of rejection."*

**Referenced by**: US-001, US-002, F-001 (Receipt Capture), F-002 (Expense Submission)

---

## BR-003: Submission Deadline

**Rule ID**: BR-003

**Rule Statement**: Expense reports must be submitted within 30 calendar days of the date the expense was incurred. Expenses submitted after 30 days require manager justification. Expenses submitted after 60 days are not eligible for reimbursement and will be rejected by the system.

**Source**: IRS Publication 463 (2024 edition), Chapter 6: "How and When To Report." Under IRS accountable plan rules, employee expenses not substantiated within a reasonable period (defined by IRS as approximately 60 days after expense is paid or incurred) may be treated as wages rather than reimbursements, creating payroll tax consequences for the company. The 30-day warning and 60-day hard cutoff are company policy designed to stay well within IRS safe harbor. Company Expense & Travel Policy v1.0, Section 3.3.

**Exception Handling**: For expenses between 31–60 days old, the submitter must provide a written explanation for late submission (text field in the submission form, minimum 50 characters). The manager must actively acknowledge the late submission at approval (checkbox: "I acknowledge this expense was submitted more than 30 days after it was incurred"). Exception actor: Direct Manager. No exception is available for expenses over 60 days old unless approved in writing by the Finance Director and documented in the audit trail.

**Enforcement Mechanism**: **Warning (31–60 days): Block (61+ days).** At submission, the system checks the expense date against the current date. For expenses 31–60 days old: *"This expense is [N] days old. Please provide a reason for late submission."* For expenses 61+ days old: *"This expense was incurred more than 60 days ago and cannot be submitted for reimbursement. If you believe this is an error, contact finance@company.com."*

**Referenced by**: US-001, US-002, F-002 (Expense Submission)

---

## BR-004: Mileage Reimbursement Rate

**Rule ID**: BR-004

**Rule Statement**: Personal vehicle mileage used for business purposes is reimbursed at the IRS standard mileage rate for the calendar year in which the travel occurred. For calendar year 2025, the rate is $0.70 per mile (70 cents per mile). Mileage calculations must use the shortest reasonable route between the stated origin and destination. Commuting mileage (home to primary workplace) is not reimbursable.

**Source**: IRS Revenue Procedure 2024-25 (effective January 1, 2025), setting the optional standard mileage rate at 70 cents per mile for business use of a personal vehicle. Source: https://www.irs.gov/tax-professionals/standard-mileage-rates. Note: this rate is reviewed annually; the system must be updatable each January by the IT Admin (Priya) without a software deployment.

**Exception Handling**: If an employee uses a rental car or company vehicle, this rule does not apply — actual fuel costs are reimbursable with receipt per BR-002. If an employee believes a route was not the shortest reasonable route due to road closures, construction, or specific client location, they must provide a written explanation in the mileage claim notes field. Exception actor: Direct Manager.

**Enforcement Mechanism**: **Auto-calculate.** When a submitter enters a mileage claim (origin address, destination address, miles driven), the system calculates the reimbursable amount as: miles × $0.70, rounded to two decimal places. The system does not block but will **flag** if the submitted mileage exceeds the map-calculated route by more than 15%: *"The submitted mileage ([N] miles) is more than 15% greater than the estimated route ([M] miles). Please verify or provide a note explaining the difference."*

**Referenced by**: F-002 (Expense Submission), F-008 (Mileage Claim)

---

## BR-005: Per Diem Rates

**Rule ID**: BR-005

**Rule Statement**: Meal and incidental expense (M&IE) per diem rates are set by the U.S. General Services Administration (GSA) Federal Travel Regulation and vary by destination city. For travel within the contiguous United States (CONUS), the standard M&IE per diem rate is $68 per day as of FY2025 (October 1, 2024–September 30, 2025). High-cost localities receive higher rates per the GSA per diem table. For the first and last day of travel, 75% of the applicable M&IE rate is allowed. Lodging per diem rates also vary by locality per the GSA schedule.

**Source**: GSA Federal Travel Regulation (FTR), 41 CFR Part 301-11, and the FY2025 Per Diem Rates table published at https://www.gsa.gov/travel/plan-book/per-diem-rates. FY2025 standard M&IE rate: $68/day. High-cost examples: New York City: $79/day M&IE; San Francisco: $79/day M&IE; Washington DC: $79/day M&IE. For international travel, rates are set by the U.S. Department of State (see BR-007).

**Exception Handling**: If actual meal costs exceed the per diem rate and the excess is business-justified (e.g., required client entertainment at a specific venue), the submitter may submit actual meal costs with receipts. This exception requires manager approval (a specific "actual cost override" field at approval) and a written business justification. Per diem exceptions exceeding 150% of the applicable rate also require Finance review. Exception actor: Direct Manager (up to 150% of per diem); Finance + Direct Manager (150%+ of per diem).

**Enforcement Mechanism**: **Warn.** When a meal expense in a single day exceeds the applicable GSA per diem rate for the destination, the system displays: *"Meals for [Date] in [City] total $[X], which exceeds the GSA per diem rate of $[Y]. Attach receipts and provide a business justification."* The system does not block submission but flags the expense for approver attention.

**Referenced by**: US-003 (international), US-004 (approver batch), F-002 (Expense Submission), F-006 (International Expense)

---

## BR-006: Company Card vs. Personal Card Workflow

**Rule ID**: BR-006

**Rule Statement**: Expenses paid with a company-issued credit card do not generate a reimbursement to the employee. The employee must still submit the expense for categorization and receipt attachment within the standard 30-day window (BR-003). Company card expenses that are not categorized within 30 days will be flagged to the employee's manager. Expenses paid with a personal card or cash generate a reimbursement to the employee after approval. The payment method must be declared at line-item level, not at the report level.

**Source**: Company Expense & Travel Policy v1.0, Section 2.1. Company card expenses are a direct company liability; personal card expenses are an employee liability until reimbursed. This distinction affects both the payment workflow and accounting treatment.

**Exception Handling**: If an employee mistakenly submits a company card expense as personal (requesting reimbursement they are not owed), Finance can reject the reimbursement request and reclassify the expense as a company card submission. This reclassification is logged in the audit trail with the Finance actor's identity and timestamp. Exception actor: Finance (David).

**Enforcement Mechanism**: **Route differently.** At submission, the employee selects "Company Card" or "Personal Card / Cash" per line item. Company card submissions route through the standard approval chain but skip the reimbursement payment step — they are marked "Categorized & Filed" after final approval. Personal card submissions route through the same approval chain and then trigger a reimbursement payment event. The submission form requires payment method selection before the category field becomes active. If "Company Card" is selected, the reimbursement total for that line item is displayed as $0.00.

**Referenced by**: US-001, US-003, US-006, F-003 (Approval Workflow), F-005 (Company Card Expense)

---

## BR-007: International Expense Handling

**Rule ID**: BR-007

**Rule Statement**: Expenses incurred in a foreign currency must be converted to USD at the exchange rate in effect on the date the expense was incurred. The accepted conversion source is the U.S. Federal Reserve H.10 release (daily exchange rates) or, for currencies not covered, the OANDA daily exchange rate as of the transaction date. The submitted USD amount must match the converted original currency amount within a $2.00 tolerance (rounding). International M&IE per diem rates are set by the U.S. Department of State Standardized Regulations (DSSR) and vary by country and city.

**Source**: IRS Publication 463, Chapter 1 (foreign currency rules); U.S. Federal Reserve H.10 Statistical Release (https://www.federalreserve.gov/releases/h10/); U.S. Department of State Standardized Regulations (DSSR), updated at https://aoprals.state.gov/web920/per_diem.asp. Example: Tokyo, Japan per diem M&IE rate as of 2025: $143/day.

**Exception Handling**: If the submitter used a credit card and the card issuer applied a conversion rate different from the Federal Reserve H.10 rate, the actual charged USD amount (from the card statement or receipt) takes precedence over the calculated conversion. The submitter must attach the card statement showing the USD charge. Exception actor: System auto-approves if within $2.00 tolerance; Finance review required if variance exceeds $2.00.

**Enforcement Mechanism**: **Flag for review.** When a non-USD currency is entered, the system auto-converts using the Federal Reserve H.10 rate for the expense date. The submitter sees: *"Amount converted: [original amount] [currency] = $[USD amount] USD at rate [rate] on [date]. Source: U.S. Federal Reserve H.10."* If the submitter overrides the converted amount by more than $2.00, the system flags the line for Finance review: *"Currency conversion variance of $[X] exceeds $2.00 tolerance. Finance review required before approval."*

**Referenced by**: US-003, F-006 (International Expense)

---

## BR-008: Duplicate Submission Detection

**Rule ID**: BR-008

**Rule Statement**: The system must detect and flag potential duplicate expense line items. A duplicate is defined as two or more expense line items from the same submitter with the same: vendor name (fuzzy match, 80% similarity threshold), amount (within $0.01), and date (within ±1 day). When a potential duplicate is detected, both submissions are flagged and held pending manual review. Neither is approved until the duplicate flag is resolved.

**Source**: Company Expense & Travel Policy v1.0, Section 4.2 (Duplicate Prevention). The ±1 day tolerance addresses cases where an expense date is reported as the date of the meal vs. the date the receipt was issued. The 80% fuzzy vendor match addresses common variations (e.g., "Mastro's" vs. "Mastro's Steakhouse" vs. "MASTROS STEAKHSE").

**Exception Handling**: When a duplicate flag is raised, the submitter is notified and asked to confirm that both are distinct expenses (e.g., two visits to the same restaurant on consecutive days) or to withdraw the duplicate. If the submitter confirms both are distinct, the manager must explicitly override the flag at approval (checkbox: "I confirm these are not duplicates — see submitter explanation"). Finance is notified of all overridden duplicate flags. Exception actor: Submitter (first response) + Direct Manager (override confirmation) + Finance notification (always).

**Enforcement Mechanism**: **Hold with notification.** Both flagged line items are placed in "Duplicate Review" status. System notifies submitter: *"A potential duplicate has been detected: [Expense 1 details] and [Expense 2 details] appear to be the same expense. Please confirm or withdraw one."* System notifies manager: *"Expense report [ID] is on hold pending duplicate review. Submitter has been notified."*

**Referenced by**: US-005, F-007 (Duplicate Detection)

---

## BR-009: Manager Conflict of Interest

**Rule ID**: BR-009

**Rule Statement**: A manager cannot approve their own expense reports. A manager cannot approve expense reports submitted by another person who holds approval authority over the manager (i.e., no circular approval relationships). Violation of this rule voids the approval and constitutes a reportable compliance event under SOX Section 302.

**Source**: SOX Section 302 (Corporate Responsibility for Financial Reports) requires effective internal controls over financial reporting. Self-approval of expenses is a material control weakness. Company Expense & Travel Policy v1.0, Section 3.5.

**Exception Handling**: When a manager has no qualified approver (e.g., the CEO with no direct manager above them), their expenses must be approved by the Finance Director or the Audit Committee designee. This alternate approver relationship must be pre-configured in the system by the IT Admin (Priya). Exception actor: Finance Director or Audit Committee designee; configuration by IT Admin.

**Enforcement Mechanism**: **Block.** The system evaluates the approval routing at time of submission. If the system detects that the assigned approver is the same person as the submitter, or that the assigned approver is a direct report of the submitter, the routing is flagged immediately: *"[Manager Name] cannot approve this expense because of a conflict of interest. This report has been routed to [Alternate Approver] per company policy."* The original approver is notified but cannot see the expense content.

**Referenced by**: US-004, US-005, F-003 (Approval Workflow)

---

## BR-010: Reimbursement Timing SLA

**Rule ID**: BR-010

**Rule Statement**: Personal card and cash expenses (BR-006) must be reimbursed within 5 business days of final approval. If reimbursement is processed via payroll, the SLA applies to the next payroll run occurring at least 5 business days after final approval. If reimbursement is processed via ACH outside of payroll, the SLA is 5 business days from final approval. The system must notify the submitter when reimbursement is expected and again when it has been processed.

**Source**: Company Expense & Travel Policy v1.0, Section 5.1. While there is no federal statute mandating a specific reimbursement timeline for business expenses (FLSA minimum wage rules may apply if unreimbursed expenses bring pay below minimum wage), the 5-business-day SLA is a company commitment. In states with specific expense reimbursement laws (California Labor Code Section 2802; Illinois Wage Payment and Collection Act), timely reimbursement is legally required. The SLA is set conservatively to ensure compliance in all operating states.

**Exception Handling**: If a payroll or ACH processing error causes a delay beyond 5 business days, the Finance team must notify the affected employee within 24 hours of identifying the delay, provide an updated expected date, and process reimbursement as soon as possible. Exception actor: Finance (David). No waiver of the notification requirement is allowed.

**Enforcement Mechanism**: **Automated SLA tracking with escalation.** The system tracks time from final approval to reimbursement status. At T+4 business days (1 day before SLA breach), the system sends an automated reminder to David: *"Reimbursement for [Employee Name] report #[ID] ($[Amount]) must be processed by [Date] to meet the 5-business-day SLA."* At T+5 business days, if no reimbursement has been marked, the system escalates to the Finance Director: *"SLA breach: Reimbursement for [Employee Name] is overdue. Last action: [Date/Actor]."*

**Referenced by**: US-008, F-009 (Reimbursement Status Notification)

---

## BR-011: Audit Trail and Data Retention

**Rule ID**: BR-011

**Rule Statement**: Every expense report, approval action, rejection, comment, configuration change, duplicate flag, and override must be recorded in an immutable audit log with: actor identity, action type, timestamp (UTC), and before/after values for any data changes. Expense records and their associated audit logs must be retained for a minimum of 7 years from the date of submission. Audit logs must be exportable by the Finance team in CSV or PDF format without IT assistance.

**Source**: SOX Section 404 (Management Assessment of Internal Controls) requires adequate internal controls over financial reporting. IRS regulations require business expense records to be kept for as long as they may be needed for the administration of any provision of the Internal Revenue Code — generally 3 years from filing but 6 years if income was understated by more than 25%; the 7-year retention period is conservative and meets all IRS and SOX requirements. Company Expense & Travel Policy v1.0, Section 6.1.

**Exception Handling**: Records may be deleted before the 7-year retention period only by the Finance Director with written documentation of the legal basis (e.g., court order, data deletion request under applicable privacy law). Any early deletion must itself be logged in a separate immutable deletion log that is retained for 10 years. Exception actor: Finance Director only; IT Admin executes the deletion.

**Enforcement Mechanism**: **Immutable logging.** No actor — including Admins — can delete or modify audit log entries. The system uses append-only storage for all audit events. Attempts to delete audit log entries via the API return HTTP 403 with message: *"Audit log entries cannot be modified or deleted. Contact compliance@company.com if you believe a log entry is in error."* The Finance team can access the audit log export function directly from the Reports section without filing an IT ticket.

**Referenced by**: US-007, F-010 (Audit Trail), F-011 (Admin Configuration)

---

## Cross-Reference Matrix

| Rule ID | Personas Affected | User Stories | Features |
|---------|------------------|-------------|---------|
| BR-001 | Jordan, Maria, David | US-001, US-004, US-008 | F-003, F-004 |
| BR-002 | Jordan, Maria, David | US-001, US-002 | F-001, F-002 |
| BR-003 | Jordan, Maria | US-001, US-002 | F-002 |
| BR-004 | Jordan | US-001 | F-002, F-008 |
| BR-005 | Jordan, David | US-003, US-004 | F-002, F-006 |
| BR-006 | Jordan, David | US-001, US-003, US-006 | F-003, F-005 |
| BR-007 | Jordan, David | US-003 | F-006 |
| BR-008 | Jordan, Maria, David | US-005 | F-007 |
| BR-009 | Maria, David, Priya | US-004, US-005 | F-003 |
| BR-010 | Jordan, David | US-008 | F-009 |
| BR-011 | David, Priya | US-007 | F-010, F-011 |

---

## Related Documents

- [personas.md](personas.md) — Personas whose decisions these rules constrain
- [user_stories.md](user_stories.md) — Stories that exercise these rules
- [features.md](features.md) — Features that enforce these rules
- [workflows.md](workflows.md) — Workflows where these rules are applied

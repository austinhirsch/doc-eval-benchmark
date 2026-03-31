---
status: complete
implementation: 100%
last_updated: 2026-03-28
updated_by: benchmark-generator
phase: 1
priority: high
modules: [issues, cycles, workspace, members, views]
code_paths: []
depends_on: []
blocks: [user_stories]
needs_work: []
tags: [requirements, personas, users]
---

# User Personas

> **Purpose**: Define the primary users of Plane (open source project management SaaS), their goals, pain points, and usage patterns to guide feature development and resolve GitHub issues correctly.

---

## Why Personas Matter

- **Focus development** on real user needs, not assumptions
- **Prioritize features** based on persona importance
- **Guide UI/UX decisions** with specific users in mind
- **Align stakeholders** around who we're building for
- **Write better user stories** by referencing specific personas

---

## Primary Personas

### PER-001: Alex (Software Engineer)

**ID**: PER-001
**Role**: Software Engineer
**System Role**: Member (workspace) / Member (project)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 24-38 |
| Tech Comfort | High |
| System Usage | Daily during active sprint; brief backlog check on Fridays |
| Primary Device | Desktop |

#### Goals

1. **Primary Goal**: Move issues through states as fast as possible without breaking focus
2. **Secondary Goal**: Know exactly which issues are in the current cycle vs. the backlog
3. **Hidden Goal**: Minimize the number of meetings and interruptions by keeping issue state accurate in real time

#### Pain Points

1. Before Plane: GitHub Issues handled creation but sprint tracking required a separate spreadsheet — two tools, constant switching
2. Issue creation friction: any flow requiring more than 3 steps or losing keyboard shortcut support causes Alex to drop the tool
3. Cycle visibility: Alex needs to see exactly which issues belong to the current cycle without loading a separate report

#### Day in the Life

**Morning**: Opens Plane to the active cycle view. Scans issues assigned to self. Picks up the top priority item and moves it to In Progress.
**Midday**: Updates issue states after each task completes. Adds sub-issues when scope expands. Uses keyboard shortcuts (`C` to create, `/` to search) throughout.
**End of Day**: Quick backlog scan on Fridays. Moves any incomplete items to the next cycle or back to backlog.

#### Quote

> "If creating an issue takes more than 10 seconds or my keyboard shortcuts break, I'm going back to GitHub Issues."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Create issue | Multiple daily | Critical | Plane (was GitHub Issues) |
| Update issue state | Multiple daily | Critical | Plane |
| Add sub-issue to parent | Several times/week | High | Plane |
| Review assigned issues in cycle | Daily | Critical | Plane cycle view |
| Check backlog | Weekly (Fridays) | Medium | Plane list view |

#### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create issues | Yes | No | BR-006: unlimited issues |
| Update issue state | Yes | No | Must follow state machine per BR-008 |
| Add sub-issues | Yes | No | Sub-issue must share parent's project per BR-009 |
| Assign issues to cycle | Yes | No | Cycle must exist and be open |
| Delete issues | Yes | No | Member can delete own issues |
| Create labels | Yes | No | Can create labels within existing categories |
| Apply label categories directly to issues | No | — | BR-012: categories cannot be applied to issues |
| Invite members to workspace | No | — | Admin only per BR-004 |
| Change workspace settings | No | — | Admin only per BR-004 |
| Access integrations | No | — | Admin only per BR-004 |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which issues go into this cycle vs. next | Sprint planning (biweekly) | Backlog priority, story points, cycle capacity | Sprint overruns; issues fall through | Spreadsheet + gut feel |
| Whether to add a sub-issue or a new top-level issue | Multiple daily | Parent issue scope | Hierarchy confusion, orphaned work | Judgment call |
| When to move issue to Done vs. leaving In Review | Per ticket | PR merged, QA passed | Inaccurate velocity tracking | Manual check |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Standup begins in 5 minutes | High (time-boxed) | Need to know status of all assigned issues | Cycle view loaded, all issues visible in < 2 seconds |
| Finishing a code change | Immediate | Want to move issue from In Progress to In Review | Status update in < 5 seconds, single click |
| Teammate pings "can you add that as a sub-issue?" | Medium | Need to find parent issue and attach | Sub-issue created and linked within 30 seconds |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Create issue | < 10 seconds | Mid-flow coding context; can't lose focus | Keyboard shortcut must work from any view; minimal required fields |
| Update status | < 5 seconds | Between tasks; momentum-critical | One click from list view; no page reload required |
| Load issue list | < 2 seconds | Standup imminent | List view must render without spinner on subsequent loads |

#### Before & After the App

- **Before**: Alex is in VS Code or terminal finishing a task
- **Uses app**: Opens Plane with keyboard shortcut, taps `C` to create issue or clicks status pill to update
- **After**: Returns to VS Code immediately
- **Integration implication**: GitHub PR linking and issue state sync are high-value; round-trips to browser must be minimal

#### How They Measure Their Own Success

- Boss measures Alex on sprint velocity (story points completed per cycle)
- Boss measures Alex on cycle completion rate (% of committed issues finished)
- Boss measures Alex on issues not falling through (nothing committed to cycle that disappears without resolution)

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Mid-task issue creation | < 10 seconds, keyboard shortcut required | Abandons Plane, opens GitHub Issues instead |
| Status update between tasks | < 5 seconds, single click | Copy-pastes status into Slack, skips Plane update |
| Loading issue list | < 2 seconds | Assumes Plane is broken, escalates to Jordan |

#### Churn Triggers

- Issue creation takes more than 3 steps or requires mouse navigation when keyboard shortcut should work
- Keyboard shortcut `C` (create issue) stops working on any view
- Status change requires a page refresh to reflect

#### Success Metrics

- Sprint velocity (story points per cycle) trending up
- Cycle completion rate > 90%
- Zero issues committed to cycle with no resolution at cycle close

---

### PER-002: Jordan (Engineering Manager)

**ID**: PER-002
**Role**: Engineering Manager
**System Role**: Admin (workspace) / Admin (all projects)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 30-45 |
| Tech Comfort | High |
| System Usage | Weekly (deep planning); Daily (quick status checks) |
| Primary Device | Desktop |

#### Goals

1. **Primary Goal**: Ensure the team ships on time with sprint overruns caught before they become a problem
2. **Secondary Goal**: Manage workspace configuration, membership, and access control without weekly overhead
3. **Hidden Goal**: Maintain an audit trail for compliance and post-mortem reviews without manual record-keeping

#### Pain Points

1. Before Plane: Jira required ~2 hours/week of admin overhead (permission management, board configuration, board maintenance)
2. Permission changes that don't take effect immediately cause Jordan to lose confidence in the access model
3. Billing and seat management that is unclear or requires support tickets to resolve

#### Day in the Life

**Morning**: Quick check of all active cycles across projects. Identify any cycles at risk (burndown behind, blocked issues).
**Midday**: Respond to access requests. Set up new cycle for upcoming sprint. Review team velocity metrics.
**End of Day**: Weekly (Monday): invite new contractor, assign to project. Friday: close cycle, review completion rate.

#### Quote

> "I need permission changes to take effect the second I make them, and I need the workspace to reflect reality — not what it looked like 10 minutes ago."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Invite workspace members | As needed (multiple/week) | Critical | Plane workspace settings |
| Create and configure cycles | Biweekly | Critical | Plane project settings |
| Review team velocity | Weekly | High | Plane cycle analytics |
| Assign members to projects | As needed | High | Plane project settings |
| Change workspace settings | Occasionally | High | Plane workspace settings |
| Manage integrations (GitHub, Slack) | Occasionally | Medium | Plane integration settings |

#### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Invite members (up to seat limit) | Yes | No | BR-001: blocked at 13th invite on free tier |
| Remove members | Yes | No | |
| Change member roles | Yes | No | Permission takes effect immediately per BR-003 |
| Create/edit/delete cycles | Yes | No | BR-007: admin sets custom start/end dates |
| Create/edit/delete projects | Yes | No | |
| Define issue states | Yes | No | BR-008: admin defines valid states per project |
| Manage integrations | Yes | No | BR-004: admin-only |
| Manage billing | Yes | No | BR-004: admin-only |
| Delete workspace | No | — | BR-010: owner-only; Jordan cannot delete workspace |
| Access other users' private view filters | No | — | BR-014: filters are per-user per-project |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which projects get which team members | Weekly | Current project load, team capacity, skillset | Bottlenecks; members accessing wrong projects | Judgment + org chart |
| How to structure workspace states per project | Per new project | Team workflow, QA process | Unusable state machine, free-form chaos | Experience |
| When a cycle is at risk and needs intervention | Weekly | Burndown chart, blocked issue count | Sprint overrun, missed delivery | Gut feel from meetings |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| New team member starts Monday | High (deadline: before 9am) | Need to invite, assign to projects | Invite sent, project access confirmed in < 30 seconds |
| Sprint planning meeting starting | High (time-boxed) | Need to create cycle, set dates | Cycle created and visible to team before meeting ends |
| Compliance audit request | Medium | Need audit trail of permission changes | Full access log available without manual reconstruction |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Settings pages | < 3 seconds to load | Weekly focus time is short; each interruption costs context | Settings must load without skeleton screens > 3s |
| Member invite | < 30 seconds end-to-end | Often done between meetings | Invite flow: email input → role select → send — 3 steps max |
| Bulk actions | Must work without page refresh | Doing 10+ at once during planning | Bulk state changes must apply atomically; no partial failures |

#### Before & After the App

- **Before**: Jordan reviews team Slack for blockers and pings
- **Uses app**: Checks cycle burndown, updates member access, creates next cycle
- **After**: Posts sprint summary to team Slack; joins planning meeting
- **Integration implication**: Slack notifications for cycle completion and blocked issues reduce Jordan's polling behavior

#### How They Measure Their Own Success

- Boss measures Jordan on team shipping on time (sprint completion rate)
- Boss measures Jordan on zero sprint overruns surviving into following sprint
- Boss measures Jordan on audit trail completeness for compliance reviews

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Settings page load | < 3 seconds | Assumes Plane is degraded; opens Jira for comparison |
| Member invite completion | < 30 seconds | Resorts to manual Slack message; skips Plane |
| Bulk actions | Must apply without page refresh | Stops using bulk actions; updates issues one at a time |

#### Churn Triggers

- Permission changes (role assignment, project access) do not take effect immediately — Jordan loses confidence in the system
- Billing or seat management requires a support ticket or is hidden behind unclear upgrade prompts
- Cycle burndown chart does not update in real time

#### Success Metrics

- Team sprint velocity stable or improving quarter over quarter
- Zero sprint overruns (no committed issues unresolved at cycle close without documented reason)
- Audit trail sufficient to answer compliance questions without manual reconstruction

---

### PER-003: Casey (Contractor / External Reviewer)

**ID**: PER-003
**Role**: Contractor / External Reviewer
**System Role**: Guest (workspace) / Viewer (specific projects only)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 25-50 |
| Tech Comfort | Medium |
| System Usage | Intermittent — only when pinged by the team |
| Primary Device | Desktop or Mobile (whatever is at hand when pinged) |

#### Goals

1. **Primary Goal**: Read specific project issues and understand enough context to provide useful feedback
2. **Secondary Goal**: Avoid creating an account or learning Plane's full feature set
3. **Hidden Goal**: Not be blocked by login walls, SSO, or access request flows when the team says "just look at the link"

#### Pain Points

1. Before Plane: Email threads with screenshots — no single source of truth, version confusion
2. Account creation requirements: Casey will not create an account to view a single issue; this is a hard stop
3. Context gaps: if the issue doesn't have enough detail (description, attachments, linked sub-issues), Casey cannot give feedback remotely

#### Day in the Life

**Morning**: Receives Slack or email ping from Jordan or Alex with a Plane link
**Midday**: Opens the link, reads the issue or set of issues, writes feedback in a comment (if allowed) or in a reply to the team's message
**End of Day**: No further Plane usage until next ping

#### Quote

> "If I have to create an account just to read an issue description, I'll just ask them to paste it in Slack."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| View shared project issues | Intermittently | Critical | Plane (public project link) |
| Read issue description and attachments | Per visit | Critical | Plane |
| View issue state and assignee | Per visit | High | Plane |
| Comment on an issue | Occasionally | Medium | Plane (if Guest commenting is enabled) |

#### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View issues in shared project (public link) | Yes | No | BR-005, BR-015: no login required for public projects on cloud |
| View other projects in workspace | No | — | BR-005: Guest cannot see workspace or other projects |
| View workspace member list | No | — | BR-005: Guest cannot see member list |
| Create issues | No | — | Guest is read-only per BR-005 |
| Update issue state | No | — | Guest is read-only per BR-005 |
| Delete issues | No | — | Guest is read-only per BR-005 |
| Invite other members | No | — | Admin only per BR-004 |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Is this issue description clear enough to provide feedback on? | Per visit | Issue title, description, attachments, current state | Wasted async back-and-forth | Reads the issue; asks for more context if unclear |
| Does this require a full account or can I read it as-is? | Per visit | Whether login wall appears | Casey exits immediately if login required | Tests the link |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Slack/email message with Plane link | Medium (async) | Away from own work; checking quickly | Page loads in < 5 seconds; issues readable without login |
| Follow-up request for feedback on specific issue | Low | May be days after initial ping | Same URL still accessible; no expiry surprise |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Load shared project link | < 5 seconds | Checking quickly between other work | Public project pages must render without auth redirect |
| Read issue and form opinion | 2-5 minutes | Async; not blocking | Issue detail view must show description, state, assignee, sub-issues without additional navigation |

#### Before & After the App

- **Before**: Casey receives a Slack or email ping with a URL
- **Uses app**: Opens the URL, reads the issue(s), forms feedback
- **After**: Replies in Slack/email with feedback; closes Plane tab
- **Integration implication**: The public share link must work without any auth; account creation must never be forced for Guest access to shared public projects

#### How They Measure Their Own Success

- Casey's work contact measures them on quality of feedback provided, not on Plane usage
- Plane is a means to an end; the fewer friction points, the more useful the tool

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Shared project link load | < 5 seconds | Closes tab; asks team to send screenshot or paste text |
| Login requirement | Zero tolerance | Immediately closes tab; does not create account |
| Account creation prompt | Zero tolerance | Tells team Plane is blocking them |

#### Churn Triggers

- Any auth wall or account creation prompt when following a public project link
- Link loads but shows no issue content (blank state, empty project)
- Requires navigation away from the linked issue to understand context

#### Success Metrics

- Casey can load a shared Plane issue and understand it without creating an account
- Feedback provided via Plane-linked context is actionable for the team

---

### PER-004: Sam (Product Manager)

**ID**: PER-004
**Role**: Product Manager
**System Role**: Member (workspace) / Member with elevated project permissions (project)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 28-42 |
| Tech Comfort | High |
| System Usage | Multiple times daily |
| Primary Device | Desktop |

#### Goals

1. **Primary Goal**: Maintain a live roadmap in Gantt view that reflects what engineering is actually building
2. **Secondary Goal**: Run triage efficiently — quickly decide what goes on the roadmap, what gets deferred, what gets closed
3. **Hidden Goal**: Eliminate the sync overhead between roadmap tool (Notion) and engineering tracker (Linear) that previously consumed hours per week

#### Pain Points

1. Before Plane: Two-tool problem — Notion for roadmap, Linear for engineering; sync was manual and constantly out of date
2. Gantt view performance: with 100+ issues, a Gantt that loads in > 3 seconds or renders incorrectly breaks Sam's roadmap review flow
3. Filter persistence: if filters don't persist between sessions, Sam rebuilds the same view every morning — a friction loop that compounds over time

#### Day in the Life

**Morning**: Opens Plane to Gantt view for the active roadmap project. Checks for state changes overnight. Reviews any issues that moved to Done or got unblocked.
**Midday**: Triage session — reviews incoming issues (from Slack, Jira imports, team requests), decides state and priority. Writes descriptions for new feature issues.
**End of Day**: Updates roadmap — moves issues on Gantt, adjusts dates, bulk-updates priorities.

#### Quote

> "If the Gantt view breaks or my filters reset, I'm back to maintaining a separate Notion roadmap, which defeats the entire point."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| View and update roadmap in Gantt | Daily | Critical | Plane Gantt view |
| Create feature issues with full descriptions | Multiple daily | Critical | Plane issue editor |
| Run triage (decide state, priority, assignment) | Daily | Critical | Plane list view with filters |
| Bulk update issue priorities | Weekly | High | Plane bulk actions |
| View all issues across projects (Global view) | Daily | High | Plane "All Issues" view |

#### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create issues | Yes | No | BR-006: unlimited |
| Bulk update issue state, priority, assignee | Yes | No | BR-014: changes visible to all; filters are personal |
| Set issue due dates and appear in Gantt | Yes | No | |
| Create and manage modules | Yes | No | |
| View all issues (Global All Issues view) | Yes | No | Cross-project visibility |
| Persist personal view filters | Yes | No | BR-014: per-user per-project, session-persistent |
| Apply label categories directly to issues | No | — | BR-012: only labels within categories, not categories themselves |
| Create or delete workspace | No | — | Member cannot create new workspaces; delete is owner-only (BR-010) |
| Invite workspace members | No | — | Admin only per BR-004 |
| Manage workspace integrations | No | — | Admin only per BR-004 |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| What goes on the roadmap vs. backlog | Daily | Business priority, engineering capacity, dependencies | Wrong things built; roadmap loses credibility | Triage session with stakeholders |
| Triage: close vs. defer vs. accept | Daily (20-50 issues/session) | Issue description quality, votes, linked features | Backlog bloat; missed user needs | Judgment + filter views |
| Roadmap date adjustments | Weekly | Cycle velocity, blocker status | Stakeholder expectations misaligned | Gantt view + cycle burndown |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Engineering asks "is X on the roadmap?" | High (blocking) | Need to answer quickly | Global All Issues view or Gantt loads in < 3 seconds |
| Stakeholder roadmap review meeting | High (time-boxed) | Must present live roadmap | Gantt for 100+ issues renders in < 3 seconds |
| Overnight Slack threads with new requests | Medium | Morning triage | Filter views load with persisted filters from last session |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Gantt view load | < 3 seconds | Roadmap review meetings are live | Gantt must handle 100+ issues without deferred rendering |
| Bulk update | < 5 seconds for batch | Triage is high-volume; slow bulk actions break momentum | Bulk actions must apply immediately without page refresh |
| Filter persistence | Must survive session end | Morning re-setup is friction that compounds daily | Filters saved to user profile server-side per BR-014 |

#### Before & After the App

- **Before**: Sam opens Slack, reads overnight requests, opens Plane
- **Uses app**: Triage session, roadmap update, Gantt review, issue creation
- **After**: Posts roadmap update to stakeholder Slack channel; joins engineering planning call
- **Integration implication**: Slack notifications for cycle state changes and new high-priority issues reduce Sam's polling; Gantt export would reduce meeting prep time

#### How They Measure Their Own Success

- Measured on roadmap accuracy (are the things marked In Progress actually being worked on?)
- Measured on triage throughput (incoming issue backlog does not grow unbounded)
- Measured on stakeholder satisfaction with roadmap communication

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Gantt view with 100+ issues | < 3 seconds load | Reverts to Notion roadmap; Plane becomes engineering-only |
| Bulk update | < 5 seconds | Updates issues one at a time; stops using bulk actions |
| Filter reset on session re-open | Zero tolerance | Rebuilds Notion duplicate to avoid daily setup cost |

#### Churn Triggers

- Gantt view is broken, slow (> 3 seconds), or renders incorrectly for 100+ issues
- View filters do not persist between sessions (BR-014 not implemented correctly)
- Bulk update applies partially or requires page refresh to confirm

#### Success Metrics

- Roadmap in Plane is the single source of truth (no Notion duplicate maintained)
- Triage backlog < 20 issues at any time
- Gantt view load time < 3 seconds measured at 100 issues

---

## Persona Registry

| ID | Name | Role | System Role | Priority | RBAC Status |
|----|------|------|-------------|----------|-------------|
| PER-001 | Alex | Software Engineer | Member | Critical | Complete |
| PER-002 | Jordan | Engineering Manager | Admin | Critical | Complete |
| PER-003 | Casey | Contractor / External Reviewer | Guest | High | Complete |
| PER-004 | Sam | Product Manager | Member (elevated project) | Critical | Complete |

---

## Persona Priority Matrix

| ID | Persona | Priority | Reason |
|----|---------|----------|--------|
| PER-001 | Alex (Engineer) | Critical | Primary daily user; issue creation and state management are the core product loop |
| PER-002 | Jordan (EM) | Critical | Controls workspace configuration, permissions, cycles; admin flows must be reliable |
| PER-004 | Sam (PM) | Critical | Gantt view and triage are the product's PM use case; churn risk if Gantt is broken |
| PER-003 | Casey (Guest) | High | Guest access represents the "share with stakeholder" use case; login friction kills it |

---

## Using Personas in User Stories

Reference personas by ID when writing user stories:

**Good**: "As **[PER-001] Alex (Software Engineer)**, I want to create an issue with a single keyboard shortcut, so that I can capture work without losing coding context."

**Bad**: "As a user, I want to create an issue."

---

## Persona Validation

| Validation Method | Completed | Date | Findings |
|-------------------|-----------|------|----------|
| Stakeholder interviews | ✅ | 2026-03-28 | Based on Plane open source community research |
| Usage analytics review | ✅ | 2026-03-28 | Patterns derived from GitHub issue reports |
| Survey | ☐ | | |
| User observation | ☐ | | |

---

## Related Documents

- [[user_stories]] - Stories reference these personas
- [[business_rules]] - Role-based access rules map to personas
- [[features]] - Feature specs reference persona needs
- [[workflows]] - Workflows show persona interactions

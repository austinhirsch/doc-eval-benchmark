---
status: complete
implementation: 100%
last_updated: 2026-03-28
updated_by: benchmark-generator
phase: 1
priority: high
modules: [issues, cycles, workspace, members, views, guest-access]
code_paths: []
depends_on: [personas, business_rules, user_stories, features]
blocks: []
needs_work: []
tags: [requirements, workflow, plane]
---

# Workflows: Plane Project Management Platform

> **Purpose**: Document end-to-end workflows for Plane's core processes — issue triage, sprint cycle, member onboarding, guest access, and workspace deletion — from trigger to completion.

---

## Workflow 1: Issue Triage

> **Purpose**: Document the triage process from issue creation through backlog categorization and cycle assignment.

---

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Sam (PER-004) creates a new feature issue or receives a request via Slack/email |
| **End State** | Issue is either assigned to an active or upcoming cycle OR moved to backlog with a priority set OR closed/cancelled |
| **Frequency** | Daily (Sam runs triage sessions; volume: 20–50 issues per session) |
| **Duration** | 2–5 minutes per issue in initial triage; bulk triage sessions 30–60 minutes |
| **Business Value** | Prevents backlog bloat; ensures only prioritized work reaches engineering cycles; maintains roadmap accuracy |

---

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Sam | Creates issues, writes descriptions, triages priority and state | [[personas#PER-004]] |
| Jordan | Reviews triage decisions, moves issues into cycles, confirms sprint scope | [[personas#PER-002]] |
| System | Validates state transitions, persists filters, emits real-time updates | — |

---

### Process Diagram

```
       [SAM / PM]              [JORDAN / EM]           [SYSTEM]
           │                        │                      │
           ▼                        │                      │
   ┌───────────────┐                │                      │
   │ Receives       │                │                      │
   │ feature request│               │                      │
   │ (Slack/email) │                │                      │
   └──────┬────────┘                │                      │
          │                         │                      │
          ▼                         │                      │
   ┌───────────────┐                │                      │
   │ Opens Plane   │                │                      │
   │ presses C     │                │                      │
   │ (new issue)   │                │                      │
   └──────┬────────┘                │                      │
          │                         │                      │
          │ ──── creates issue ─────────────────────────▶ │
          │                         │                ┌─────┴──────────┐
          │                         │                │ Validates state │
          │                         │                │ (BR-008)        │
          │                         │                │ Validates labels │
          │                         │                │ (BR-012)        │
          │                         │                └─────┬──────────┘
          │                         │                      │
          │ ◀── 201 Created ────────────────────────────── │
          ▼                         │                      │
   ┌───────────────┐                │                      │
   │ Issue lands   │                │                      │
   │ in Backlog    │                │                      │
   │ (default state│                │                      │
   └──────┬────────┘                │                      │
          │                         │                      │
          ▼                         │                      │
   ┌───────────────┐                │                      │
   │ Sam sets      │                │                      │
   │ priority,     │                │                      │
   │ labels, due   │                │                      │
   │ date, module  │                │                      │
   └──────┬────────┘                │                      │
          │                         │                      │
          │ ─── triage decision ──▶ │                      │
          │                    ┌────┴──────────┐           │
          │                    │ Jordan reviews │           │
          │                    │ in weekly      │           │
          │                    │ planning       │           │
          │                    └────┬──────────┘           │
          │                         │                      │
          │                         ▼                      │
          │                  ┌──────────────┐              │
          │                  │ Moves issue  │              │
          │                  │ to cycle OR  │              │
          │                  │ leaves in    │              │
          │                  │ backlog      │              │
          │                  └──────────────┘              │
          ▼                         ▼                      ▼
```

---

### Detailed Steps

| # | Actor | Action | System Support | Business Rule | Pain Point Without System |
|---|-------|--------|----------------|---------------|--------------------------|
| 1 | Sam | Receives feature request in Slack | — | — | Requests pile up; no single source of truth |
| 2 | Sam | Presses `C` from any Plane view to open issue creation modal | Keyboard shortcut active on all views | BR-006 (unlimited issues) | Without shortcut, context-switching breaks flow |
| 3 | Sam | Enters title, selects project, optionally adds description | Modal pre-selects last used project; description uses rich text | BR-008 (state assigned from project default) | Free-form status leads to data quality problems |
| 4 | System | Creates issue in project's default state (Backlog/Unstarted) | Validates state_id, labels, parent_id | BR-008, BR-009, BR-012 | Silent failures leave issues in invalid states |
| 5 | Sam | Sets priority (Urgent/High/Medium/Low), adds labels, optionally sets due date | Label selector shows categories as non-interactive headers | BR-012 (no label categories on issues) | Applying a category instead of a label corrupts filter queries |
| 6 | Sam | Applies view filters to see only High priority Backlog issues | Filters persist server-side across sessions | BR-014 (per-user per-project persistence) | Rebuilding filters every session = Sam maintains a Notion duplicate |
| 7 | Sam | Bulk-selects 10 issues, sets state to "Triaged" | Bulk action toolbar; partial success handled with HTTP 207 | BR-008 (invalid transitions skipped) | Individual updates at 20–50 issues/session = 30+ minutes of clicking |
| 8 | Jordan | Reviews triage decisions in weekly sprint planning | Cycle view shows issues assigned to upcoming cycle | BR-007 (cycle dates valid) | Without cycle structure, sprint scope is defined in Slack messages |
| 9 | Jordan | Moves approved issues into the upcoming cycle | Issue cycle assignment validated (one cycle per issue) | BR-013 (workspace-scoped) | Cross-workspace moves not possible; scope is clear |
| 10 | Sam/Jordan | Issues that fail triage are moved to Cancelled state | State machine validates the transition to Cancelled | BR-008 | Without state machine, "closed" and "cancelled" are free text and unsearchable |

---

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is the request a valid feature? | Sam's product judgment + team feedback | Create issue, set priority, add to triage queue | Close/cancel immediately with reason in description |
| Does this go in the next cycle? | Jordan's capacity assessment in sprint planning | Assign to upcoming cycle | Leave in backlog with priority set |
| Is the issue a duplicate? | Sam searches before creating | Link to existing issue as sub-issue or close the new one | Proceed with creation |
| Does the state transition require a specific intermediate state? | Project state machine graph | Follow intermediate steps | State machine error shown; user picks correct path |

---

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Sam | Jordan | Sam marks issue as "Triaged" with priority set | Issue state change triggers Jordan's weekly planning view | Jordan misses issues that were triaged between planning sessions |
| Jordan | Alex | Jordan moves issue into active or upcoming cycle | Issue appears in Alex's cycle view | Alex does not see new issues if cycle view is not refreshed |
| System | Sam | Filter persistence on session re-open | Server-side stored filter_config loaded on view mount | If server-side storage fails, Sam rebuilds filters manually |

---

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| BR-006 | Issues are unlimited | Sam can create without hesitation; no metering friction |
| BR-008 | Issues follow project state machine | Triage states must be defined by Jordan in project settings; free-form status not possible |
| BR-012 | Label categories cannot be applied to issues | Label selector must show categories as headers only; filter-by-label queries return clean results |
| BR-014 | Filters per-user per-project; persist across sessions | Sam's triage filter view (High priority, Backlog state) is ready each morning |
| BR-009 | Sub-issues same project as parent | When Sam creates sub-tasks of a feature, they stay in the same project |

---

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Issue created with wrong project | Sam selects wrong project in modal | Move is not directly supported; must recreate in correct project | Sam |
| State machine blocks intended transition | Issue cannot skip from Backlog → Done | Admin (Jordan) edits state machine to add direct transition, or Sam follows intermediate steps | Jordan |
| Bulk triage partial failure | Some issues have invalid state transitions | System returns HTTP 207; Sam sees "[X] updated, [Y] skipped"; manually fixes skipped issues | Sam |
| Filters reset unexpectedly | Bug in server-side filter persistence | Sam reports as GitHub issue; workaround: re-apply filters manually | Engineering |

---

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Triage session duration | 60+ min/day (pre-Plane) | < 30 min/day | Session time in Plane analytics |
| Backlog age (average days in backlog) | Unbounded (Notion) | < 14 days | Issue created_at vs. first cycle assignment |
| Triage throughput | — | 20–50 issues/session | Issues transitioned from Backlog per Sam session |

---

### System Requirements Derived

| Requirement | Priority | User Story |
|-------------|----------|------------|
| Keyboard shortcut `C` creates issue from any view | High | [[user_stories#US-ISSUE-001]] |
| Bulk state update with partial success handling | High | [[user_stories#US-ISSUE-004]] |
| Server-side filter persistence | Critical | [[user_stories#US-VIEW-001]] |
| Label category non-selectability in UI and API | High | [[user_stories#US-ISSUE-005]] |

---

---

## Workflow 2: Sprint Cycle

> **Purpose**: Document the full sprint cycle process — cycle creation, issue assignment, active sprint execution, and cycle close.

---

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Jordan (PER-002) creates a new cycle for an upcoming sprint |
| **End State** | Cycle end date passes; all issues are either Done, Cancelled, or moved to next cycle |
| **Frequency** | Biweekly (standard 2-week sprint cadence) |
| **Duration** | 2 weeks per cycle; creation and planning = 30–60 minutes; daily updates throughout |
| **Business Value** | Sprint velocity tracking; cycle completion rate are primary measures of team health |

---

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jordan | Creates cycle, sets dates, reviews burndown, closes cycle | [[personas#PER-002]] |
| Alex | Pulls issues into cycle, works through states, updates progress | [[personas#PER-001]] |
| Sam | Reviews cycle scope from roadmap perspective; confirms feature priorities | [[personas#PER-004]] |
| System | Computes cycle status (Upcoming/Active/Completed), updates burndown, validates state transitions | — |

---

### Process Diagram

```
    [JORDAN / EM]         [ALEX / ENGINEER]       [SAM / PM]          [SYSTEM]
          │                       │                    │                   │
          ▼                       │                    │                   │
  ┌──────────────┐                │                    │                   │
  │ Navigate to  │                │                    │                   │
  │ Cycles >     │                │                    │                   │
  │ New Cycle    │                │                    │                   │
  └──────┬───────┘                │                    │                   │
         │                        │                    │                   │
         │ ── create cycle ───────────────────────────────────────────▶  │
         │                        │                    │          ┌────────┴───────┐
         │                        │                    │          │ Validates dates │
         │                        │                    │          │ (BR-007):       │
         │                        │                    │          │ end >= start    │
         │                        │                    │          └────────┬───────┘
         │ ◀── 201 Created ────────────────────────────────────────────── │
         ▼                        │                    │                   │
  ┌──────────────┐                │                    │                   │
  │ Cycle status │                │                    │                   │
  │ = Upcoming   │                │                    │                   │
  └──────┬───────┘                │                    │                   │
         │                        │                    │                   │
         │ ── sprint planning ──▶ │ ◀── confirms ──── │                   │
         │                        │     roadmap scope  │                   │
         │                        ▼                    │                   │
         │                ┌───────────────┐            │                   │
         │                │ Alex pulls    │            │                   │
         │                │ issues from   │            │                   │
         │                │ backlog into  │            │                   │
         │                │ cycle         │            │                   │
         │                └───────┬───────┘            │                   │
         │                        │                    │                   │
         │                        │ ── assign issues ──────────────────▶  │
         │                        │                    │          ┌────────┴───────┐
         │                        │                    │          │ Validates:      │
         │                        │                    │          │ one cycle per   │
         │                        │                    │          │ issue           │
         │                        │                    │          └────────┬───────┘
         │                        │                    │                   │
         │                        │ ── start date reached ─────────────▶  │
         │                        │                    │          ┌────────┴───────┐
         │                        │                    │          │ Cycle status   │
         │                        │                    │          │ auto-changes   │
         │                        │                    │          │ to Active      │
         │                        │                    │          └────────┬───────┘
         │                        ▼                    │                   │
         │                ┌───────────────┐            │                   │
         │                │ Alex works    │            │                   │
         │                │ through       │            │                   │
         │                │ issues:       │            │                   │
         │                │ Todo →        │            │                   │
         │                │ In Progress → │            │                   │
         │                │ In Review →   │            │                   │
         │                │ Done          │            │                   │
         │                └───────┬───────┘            │                   │
         │                        │                    │                   │
         │                        │ ── state changes ─────────────────▶   │
         │                        │                    │          ┌────────┴───────┐
         │                        │                    │          │ Burndown cache  │
         │                        │                    │          │ updated within  │
         │                        │                    │          │ 60 seconds      │
         │                        │                    │          └────────┬───────┘
         ▼                        │                    │                   │
  ┌──────────────┐                │                    │                   │
  │ Jordan views │                │                    │                   │
  │ burndown     │                │                    │                   │
  │ weekly       │                │                    │                   │
  └──────┬───────┘                │                    │                   │
         │                        │                    │                   │
         │ ── end date reached ───────────────────────────────────────▶   │
         │                        │                    │          ┌────────┴───────┐
         │                        │                    │          │ Cycle status   │
         │                        │                    │          │ auto-changes   │
         │                        │                    │          │ to Completed   │
         │                        │                    │          └────────────────┘
         ▼                        ▼                    ▼
```

---

### Detailed Steps

| # | Actor | Action | System Support | Business Rule | Pain Point Without System |
|---|-------|--------|----------------|---------------|--------------------------|
| 1 | Jordan | Navigates to project Cycles section, clicks "New Cycle" | Cycle creation form with date pickers | — | Without cycle structure, sprint = Slack thread |
| 2 | Jordan | Sets Name, Start Date, End Date | Date picker blocks end < start | BR-007 (end >= start) | Date paradoxes corrupt sprint reporting |
| 3 | System | Cycle status = Upcoming (start_date is in the future) | Computed field; no manual status management | BR-007 | Manual status requires Jordan to remember to update |
| 4 | Jordan + Alex + Sam | Sprint planning: Jordan presents cycle; Alex and Sam confirm scope | Issues visible in backlog panel within cycle view | — | Scope defined in Slack is lost immediately |
| 5 | Alex | Adds issues from backlog to cycle via "Add issues" panel | Panel shows all issues not yet in any cycle; one-cycle-per-issue enforced | — | Issues accidentally double-committed to two sprints |
| 6 | System | Validates each issue is not already in another cycle | HTTP 422 if issue already in a cycle | — | Silent double-commit causes burndown inflation |
| 7 | System | On start_date, cycle status auto-changes to Active | Computed daily or on view load | BR-007 | Manual activation requires Jordan to remember each sprint |
| 8 | Alex | Moves issues through states: Todo → In Progress → In Review → Done | State pill click; optimistic update; < 200ms UI response | BR-008 (state machine) | Free-form status = unreportable |
| 9 | System | Burndown cache updated within 60 seconds of each Done transition | Issue state change event triggers cache invalidation | BR-008 (terminal state = is_terminal) | Stale burndown misleads Jordan about sprint health |
| 10 | Jordan | Reviews burndown weekly; identifies at-risk issues | Burndown chart visible on cycle detail page | — | Without burndown, Jordan discovers risk in retrospective |
| 11 | System | On end_date, cycle status auto-changes to Completed | Computed field | — | |
| 12 | Jordan | Reviews completed cycle: what shipped, what didn't | Completed cycle shows all issues and their final states | — | Post-sprint analysis requires manually correlating Slack history |
| 13 | Jordan | Moves unfinished issues to the next cycle or back to backlog | Drag or re-assign via issue detail | — | Unfinished work silently falls through without explicit re-commitment |

---

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is an issue ready to pull into the cycle? | Priority is set; description is complete; no blocking dependencies | Alex adds to cycle | Stays in backlog |
| Is the cycle at risk? | Burndown actual line is significantly above ideal line midway through cycle | Jordan intervenes: removes issues, escalates blockers | No action needed |
| Should unfinished issues roll to next cycle? | Issue was worked on but not completed; still relevant | Move to next cycle with same priority | Move to backlog; re-triage |
| Is this issue blocked? | Issue has a blocker not yet resolved | Flag as blocked; mark dependency | Continue working |

---

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Jordan | Alex | Cycle created and issues added; sprint planning complete | Plane cycle view visible to all team members | Alex does not pull issues until explicitly told to check Plane |
| Alex | Jordan | Issue moved to Done | Real-time burndown update | Jordan polls burndown daily; risk of checking too infrequently |
| System | Jordan | Cycle end date reached | Cycle status changes to Completed | Jordan must remember to review completed cycle and manage unfinished issues |

---

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| BR-007 | Cycle end_date >= start_date | Prevents invalid cycle creation; date pickers enforce this in UI |
| BR-008 | State machine defines valid transitions | Alex's state updates follow defined workflow; burndown accuracy depends on terminal states being correct |
| BR-013 | Cycles are workspace-scoped | Cycles cannot be moved between workspaces; project stays in its workspace |

---

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Cycle created with wrong dates | Jordan selects wrong start/end | Edit cycle dates (allowed while Upcoming or Active) | Jordan |
| Issue stuck in non-terminal state at cycle end | Developer left issue In Progress; cycle completed | Jordan manually moves issue to next cycle or closes it | Jordan |
| Burndown shows higher-than-expected issues | Issues added to cycle after start without burndown recalculation | System recalculates burndown baseline on issue addition post-start | System |
| State machine blocks In Progress → Done transition | Project has a required "In Review" intermediate state | Alex moves to In Review first; Jordan or reviewer approves; then moves to Done | Alex + reviewer |

---

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Cycle completion rate | — | > 90% committed issues completed | (Done issues at cycle end) / (total cycle issues at sprint start) |
| Sprint velocity | — | Stable or increasing | Story points completed per cycle |
| At-risk detection lag | End of sprint (retrospective) | Mid-sprint (day 5 of 14) | Burndown deviation from ideal line |

---

---

## Workflow 3: Member Onboarding

> **Purpose**: Document the process for adding a new team member or contractor to the Plane workspace and the correct projects.

---

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | A new engineer, PM, or contractor needs access to Plane |
| **End State** | Member has accepted the invite, is assigned to the correct projects with correct roles, and can access their work |
| **Frequency** | As needed; typically several times per month as teams grow |
| **Duration** | < 5 minutes end-to-end for Jordan; < 2 minutes for the new member |
| **Business Value** | Onboarding friction wastes engineering time; incorrect permissions cause security incidents or missed access |

---

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jordan | Sends invite, assigns to projects, configures roles | [[personas#PER-002]] |
| New Member | Accepts invite, accesses workspace | New PER-001 (Alex) or PER-004 (Sam) instance |
| System | Validates seat limits, sends invite email, enforces role permissions | — |

---

### Detailed Steps

| # | Actor | Action | System Support | Business Rule | Pain Point Without System |
|---|-------|--------|----------------|---------------|--------------------------|
| 1 | Jordan | Navigates to Workspace Settings > Members | Settings page loads < 3 seconds | — | Jordan can't invite if settings page is slow |
| 2 | Jordan | Enters new member's email, selects workspace role (Admin/Member/Guest) | Role selector with descriptions | BR-004 (Admin-only invite) | Non-admins attempting to invite causes confusion |
| 3 | System | Checks accepted seat count against tier limit | If free tier and count = 12, blocks with upgrade prompt | BR-001 (12-seat free tier limit) | Without this check, workspace silently exceeds paid tier |
| 4 | System | Sends invite email; creates pending invite record | Pending invite does not count against seat limit | BR-001 (pending ≠ accepted) | Pending invites counting toward limit causes premature upgrade prompts |
| 5 | New Member | Clicks link in invite email, accepts workspace invite | Account created or logged in; workspace joined | — | |
| 6 | System | Accepted member count increases by 1; seat limit re-evaluated | Real-time seat count update | BR-001 | |
| 7 | Jordan | Assigns new member to specific project(s) via Project Settings > Members | Project role selector | BR-003 (effective role = MAX) | Without project assignment, member can see workspace but no project content |
| 8 | System | Permission takes effect within 30 seconds | Cache invalidation | BR-003, BR-004 | Delayed permission propagation causes member to see access denied errors |
| 9 | New Member | Accesses assigned project; sees issues and cycle | Project visible in sidebar | BR-005 (for Guests: only assigned projects visible) | |
| 10 | Jordan | Verifies new member has correct access | Check project member list | — | |

---

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is this person an internal team member or external contractor? | Jordan determines | Internal: Member or Admin role; External: Guest role | — |
| Is the free tier seat limit reached? | accepted_member_count = 12 on free tier | Block invite; show upgrade prompt | Proceed with invite |
| Does the new member need project-level Admin (e.g., to create cycles)? | Jordan's judgment | Assign Admin on specific project via BR-003 elevation | Assign Member role |
| Is this a self-hosted instance with registration disabled? | BR-015; admin disabled public registration | New member can only join via invite link (no self-register) | Self-register available |

---

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Jordan | New Member | Invite email sent | Email (Plane sends automatically) | Email goes to spam; member never joins |
| New Member | Jordan | Member accepts invite | Plane notifies Jordan (if notification enabled) | Jordan assumes member joined; they didn't |
| Jordan | New Member | Project assigned | Member sees project in sidebar immediately | Jordan forgets to assign projects; member has workspace access but no project access |

---

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| BR-001 | Free tier: max 12 accepted seats | Blocks invite before send if limit reached; requires upgrade to continue |
| BR-003 | effective_role = MAX(workspace, project) | Jordan can elevate a Member to project-level Admin without changing their workspace role |
| BR-004 | Only Admin can invite | Jordan must have workspace Admin role; Members cannot invite |
| BR-005 | Guest: read-only, only assigned projects | External contractors assigned as Guest cannot see internal projects or member list |
| BR-015 | Self-hosted: admin can disable public registration | On self-hosted instances, Jordan may need to share a direct invite link rather than relying on open registration |

---

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Invite email not received | Spam filter or wrong email address | Jordan resends invite from Settings > Pending Invites | Jordan |
| Free tier limit reached at inopportune time | 12 seats accepted; 13th needed | Jordan upgrades to Business tier; then resends invite | Jordan (billing) |
| Member joined but can't see any projects | Jordan forgot to assign project | Jordan navigates to Project Settings > Members; adds member | Jordan |
| Permission change not reflected | Cache not invalidated within 30 seconds | Member logs out and back in as workaround; report as bug | Engineering |

---

---

## Workflow 4: Guest Access

> **Purpose**: Document the process for sharing a project with an external reviewer (Casey) via a public link, and what Casey can and cannot do.

---

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Jordan or Sam wants to share specific project issues with an external contractor or stakeholder |
| **End State** | Casey has read the relevant issues and provided feedback without creating a Plane account |
| **Frequency** | As needed; typically once per sprint or for specific review milestones |
| **Duration** | < 5 minutes for Jordan to set up; < 10 minutes for Casey to read and respond |
| **Business Value** | External review without onboarding overhead; eliminates the email-with-screenshots anti-pattern |

---

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jordan | Enables public sharing on the project; shares URL | [[personas#PER-002]] |
| Casey | Opens the URL, reads issues, provides feedback | [[personas#PER-003]] |
| System | Serves public project view without authentication; enforces read-only; hides workspace context | — |

---

### Detailed Steps

| # | Actor | Action | System Support | Business Rule | Pain Point Without System |
|---|-------|--------|----------------|---------------|--------------------------|
| 1 | Jordan | Navigates to Project Settings > Access | Settings page loads < 3 seconds | BR-004 (Admin sets project visibility) | Without this setting, there is no public share option |
| 2 | Jordan | Enables "Public access" on the project | Toggle generates shareable URL | BR-015 (cloud: always available) | |
| 3 | Jordan | Copies the project URL and sends to Casey via Slack/email | URL is stable (not time-limited by default) | — | Time-limited links expire before Casey reads them |
| 4 | Casey | Opens the URL in a browser (no Plane account, not logged in) | System serves project page without auth redirect | BR-005, BR-015 | Login wall = immediate abandonment |
| 5 | System | Validates project.public_access = true; serves issue list | Rate limiting applied to public endpoints | BR-015 | |
| 6 | Casey | Browses issue list; clicks into individual issues | Issue detail shows title, description, state, assignee, labels, sub-issues | BR-005 (no workspace context, no member list) | Casey can't see what they need without full account |
| 7 | System | Hides all edit controls (state dropdown, edit button, comment input if Guest comments disabled) | Read-only rendering; Guest role enforced | BR-005 | Edit controls showing to unauthenticated users is a security issue |
| 8 | Casey | Formulates feedback based on issue content | — | — | |
| 9 | Casey | Sends feedback via Slack/email reply (or adds comment if Guest commenting is enabled) | — | — | Without shared context, feedback is "I looked at the screenshot you sent" |
| 10 | Jordan | Reviews Casey's feedback; updates issue accordingly | Jordan can update issue with Casey's input | — | |

---

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is the project set to public access? | project.public_access = true | Casey can access without login | Show "This project is private or the link has been revoked." |
| Does Casey need to comment directly on issues? | Team preference | Enable Guest commenting in project settings | Casey provides feedback externally (Slack/email) |
| Is the instance self-hosted with registration disabled? | BR-015 | Casey still cannot access without being added as Guest if self-hosted instance blocks unauthenticated access | Public access works as described |

---

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| BR-005 | Guest: read-only, only assigned projects | Casey cannot see workspace, other projects, or member list even on the public URL |
| BR-015 | Cloud: public registration always open; self-hosted: admin-controlled | On cloud Plane, public project = no login required. On self-hosted, public access depends on instance configuration |

---

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Casey sees login wall on public project | Project not set to public access, OR self-hosted with public access disabled | Jordan enables public access in Project Settings | Jordan |
| Public project URL shows blank/empty | Project has no issues, OR project was deleted | Jordan verifies project has issues and the correct URL was shared | Jordan |
| Casey accidentally opens edit mode | UI bug: edit controls visible to unauthenticated users | Fix: edit controls must check authentication state; Guest/unauthenticated = read-only render | Engineering |
| Casey tries to comment but sees no comment box | Guest commenting disabled | Jordan can enable Guest commenting in Project Settings, or Casey provides feedback externally | Jordan |

---

---

## Workflow 5: Workspace Deletion

> **Purpose**: Document the process for permanently deleting a Plane workspace, including why only the Owner (not Admins) can perform this action.

---

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | The workspace Owner decides to permanently shut down the workspace |
| **End State** | Workspace and all associated data (projects, issues, cycles, modules, members) are permanently deleted |
| **Frequency** | Rare; typically once per workspace lifetime |
| **Duration** | < 5 minutes for the Owner to confirm; 24 hours until hard delete |
| **Business Value** | GDPR compliance and clean data removal; business closure or migration scenario |

---

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Workspace Owner | The only person who can initiate and confirm workspace deletion | Workspace Owner (elevated above PER-002 / Jordan) |
| System | Validates Owner role; presents confirmation step; executes soft then hard delete | — |

---

### Detailed Steps

| # | Actor | Action | System Support | Business Rule | Critical Note |
|---|-------|--------|----------------|---------------|---------------|
| 1 | Owner | Navigates to Workspace Settings > Danger Zone | Settings page visible to Owner | BR-010 | Danger Zone section must NOT be visible to Admins |
| 2 | Owner | Clicks "Delete Workspace" | Red danger zone button | BR-010 | Button not rendered for non-Owner roles |
| 3 | System | Opens confirmation dialog requiring workspace name input | Input: "Type [workspace-name] to confirm" | BR-010 | Prevents accidental clicks; workspace name is hard to guess |
| 4 | Owner | Types exact workspace name | System validates exact string match (case-sensitive) | — | Mismatch = error: "The workspace name you entered does not match." |
| 5 | System | Soft-deletes workspace (24-hour recovery window) | Workspace marked deleted_at = now; not accessible | BR-010 | Recovery window allows Owner to undo if accidental |
| 6 | System | Sends deletion confirmation email to Owner | Email: "Your workspace [name] has been scheduled for permanent deletion in 24 hours." | — | |
| 7 | Owner | (Optional) Cancels deletion within 24 hours | Cancel link in email or Settings | — | |
| 8 | System | After 24 hours: hard-deletes all data (projects, issues, cycles, modules, members) | Transactional cascade delete | BR-013 (all data is workspace-scoped) | Hard delete is irreversible |

---

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is the requesting user the workspace Owner? | workspace_role = Owner | Proceed to confirmation step | HTTP 403: "Only the workspace owner can delete a workspace." |
| Does the typed name match the workspace name? | Exact string match (case-sensitive) | Proceed to soft delete | Error shown; deletion blocked |
| Does the Owner cancel within 24 hours? | Cancel action received before 24h timer | Workspace restored to active | Hard delete proceeds after 24h |

---

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| BR-010 | Workspace delete: Owner only, not Admin | Jordan (Admin) cannot delete workspace even with full Admin permissions; only the workspace Owner can |
| BR-013 | All data workspace-scoped | Hard delete cascades to all projects, issues, cycles, modules, and member records in the workspace |

---

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Admin attempts to delete workspace | Jordan (Admin) navigates to Danger Zone | "Delete Workspace" button not rendered; API returns HTTP 403 if called directly | System (enforced) |
| Owner accidentally confirms deletion | Typed workspace name, clicked confirm | 24-hour recovery window; cancel link in confirmation email | Owner |
| Hard delete fails mid-cascade | Database error during cascade | Deletion halted; workspace remains soft-deleted; engineering retries the cascade | Engineering |
| Owner loses access to email (cannot receive confirmation email) | Email delivery failure | Owner must contact Plane support for manual recovery during 24h window | Plane support |

---

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Accidental deletion rate | — | < 0.1% of delete initiations | Cancellations within 24h / total delete confirmations |
| Time from Owner confirmation to hard delete | — | Exactly 24 hours | Measured from soft-delete timestamp |

---

## Related Documents

- [[personas]] - Actors in these workflows (PER-001 through PER-004)
- [[business_rules]] - Rules BR-001 through BR-015 governing workflow behavior
- [[user_stories]] - Feature requirements derived from these workflows
- [[features]] - Feature specifications implementing these workflows

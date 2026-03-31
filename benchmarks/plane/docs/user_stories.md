---
status: complete
implementation: 100%
last_updated: 2026-03-28
updated_by: benchmark-generator
phase: 1
priority: high
modules: [issues, cycles, workspace, members, views, labels, modules]
code_paths: []
depends_on: [personas, business_rules]
blocks: [features, workflows]
needs_work: []
tags: [requirements, user-stories, issues, cycles, permissions, views]
---

# User Stories: Plane Project Management Platform

> **Purpose**: User requirements for all core Plane feature areas, written from the perspective of specific personas defined in [[personas]].

---

## Overview

Plane is an open source project management platform. These user stories cover the primary workflows: issue creation and management, cycle (sprint) management, workspace and member management, guest access, view filtering, and label management. All stories reference personas by ID (PER-001 through PER-004) and cite applicable business rules (BR-NNN).

**Primary Personas**: PER-001 (Alex, Engineer), PER-002 (Jordan, EM), PER-003 (Casey, Contractor/Guest), PER-004 (Sam, PM)

**Related Workflows**: [[workflows#issue-triage]], [[workflows#sprint-cycle]], [[workflows#member-onboarding]], [[workflows#guest-access]], [[workflows#workspace-deletion]]

---

## Epic: Issue Creation and Management

### Description

The issue is the fundamental unit of work in Plane. This epic covers creating issues (with keyboard shortcuts), managing hierarchy (epic → issue → sub-issue), updating states, applying labels, and bulk operations.

### Business Value

Issue management is the core product loop. Engineers create and update issues dozens of times per day. Friction here (slow creation, broken shortcuts, missing hierarchy) is the primary churn trigger for the Engineering persona (PER-001) and the Product Manager persona (PER-004).

---

## User Stories

### US-ISSUE-001: Create Issue via Keyboard Shortcut

**As a** [PER-001] Alex (Software Engineer)
**I want to** press `C` from any view to open the issue creation modal
**So that** I can capture a new work item without leaving my current context or reaching for the mouse

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am authenticated as a Member in any project view (List, Board, Gantt, Calendar)
WHEN I press the `C` key
THEN the issue creation modal opens immediately (< 500ms)
AND the modal pre-selects the current project
AND focus is placed in the Title field

GIVEN the issue creation modal is open
WHEN I type a title and press Enter
THEN the issue is created with status = default state for the project
AND the modal closes
AND the new issue appears in the current view without a full page reload

GIVEN I am on a view with no project context (e.g., workspace home or All Issues)
WHEN I press `C`
THEN the modal opens
AND I am required to select a project before the issue can be saved
```

**Business Rules Applied**:
- [[business_rules#BR-006]] - Issues are unlimited; no count check needed
- [[business_rules#BR-008]] - New issue is assigned the project's default state (not free-form text)

**UI/UX Notes**:
- Keyboard shortcut must be active on every authenticated view, including Gantt, Calendar, and Table views
- Modal must not require more than 3 fields for a minimal issue (title, project, state)
- Full form (description, assignee, priority, labels) is available but optional on creation

**Technical Notes**:
- Keyboard listener must not fire when focus is inside an input or textarea
- `C` shortcut must be documented in a discoverable keyboard shortcut list (`?` key)

**Out of Scope**:
- Bulk issue creation from CSV (separate feature)
- Template-based issue creation

**Dependencies**: None

**Related Stories**: US-ISSUE-002, US-ISSUE-003

---

### US-ISSUE-002: Update Issue State in < 5 Seconds

**As a** [PER-001] Alex (Software Engineer)
**I want to** click a state pill on an issue card in the list view and immediately change its state
**So that** I can update status between tasks without breaking my focus

**Priority**: P1 (Critical)

**Story Points**: 2

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing the project issue list as a Member
WHEN I click the state pill on any issue card
THEN a dropdown of valid next states appears (based on the project's state machine)

GIVEN the state dropdown is open
WHEN I click a new state
THEN the issue state updates immediately (optimistic UI update within 200ms)
AND the change persists to the server
AND no page reload is required
AND the issue reorders in the list if the view is sorted by state

GIVEN I attempt to change an issue to a state that is not a valid transition from the current state
WHEN I click the invalid state in the dropdown
THEN the invalid state is not shown in the dropdown (only valid transitions shown)
AND if accessed via API with an invalid state, a 422 error is returned with message "Invalid state transition"
```

**Business Rules Applied**:
- [[business_rules#BR-008]] - Only project-defined states are valid; transitions must follow the state machine graph

**UI/UX Notes**:
- Optimistic update: show the new state immediately on click; roll back on server error with a toast notification
- State pill color must match the state's configured color

**Technical Notes**:
- State transition graph is per-project; UI must fetch project states at view load, not per-issue
- Server-side validation of transitions must return HTTP 422 with body `{"error": "Invalid state transition", "current_state": "...", "attempted_state": "..."}`

**Out of Scope**:
- State machine configuration (separate admin story)

**Dependencies**: None

**Related Stories**: US-ISSUE-001, US-ADMIN-003

---

### US-ISSUE-003: Create Sub-Issue from Parent Issue

**As a** [PER-001] Alex (Software Engineer)
**I want to** add a sub-issue to an existing issue from the issue detail view
**So that** I can break down complex work without creating unrelated top-level issues

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing an issue detail page for an issue in Project A
WHEN I click "Add sub-issue"
THEN a sub-issue creation form opens pre-set to Project A

GIVEN the sub-issue creation form is open
WHEN I attempt to set the sub-issue's project to Project B (different from the parent's project)
THEN Project B is not selectable (greyed out or hidden)
AND a tooltip reads: "Sub-issues must belong to the same project as the parent issue."

GIVEN I create a sub-issue with a valid title and the same project
WHEN the sub-issue is saved
THEN it appears in the parent issue's sub-issues list
AND it appears in Project A's issue list with a "sub-issue" indicator
AND it does NOT appear as a top-level issue in the issue list

GIVEN the parent issue is deleted
WHEN the deletion is confirmed
THEN all sub-issues are also deleted (cascade)
AND the user is warned: "This will also delete [N] sub-issues."
```

**Business Rules Applied**:
- [[business_rules#BR-009]] - Sub-issues must belong to the same project as the parent

**UI/UX Notes**:
- Project selector in sub-issue form must be disabled/fixed to parent's project with a visible explanation
- Sub-issue indicator in list view: small indented indicator or parent issue reference

**Technical Notes**:
- `parent_id` on Issue must enforce `project_id` equality with parent via DB constraint or API-layer validation
- Cascade delete must be explicit (not rely on DB cascade silently)

**Out of Scope**:
- Multi-level nesting beyond epic → issue → sub-issue

**Dependencies**: None

**Related Stories**: US-ISSUE-001

---

### US-ISSUE-004: Bulk Update Issue Priority and State

**As a** [PER-004] Sam (Product Manager)
**I want to** select multiple issues in the list view and bulk-update their priority or state
**So that** I can run triage sessions efficiently without updating issues one at a time

**Priority**: P1 (Critical)

**Story Points**: 5

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing a project issue list as a Member
WHEN I check the checkbox on 3 or more issue rows
THEN a bulk action toolbar appears at the bottom of the screen
AND the toolbar shows: "N issues selected" with actions: Set Priority, Set State, Set Assignee, Delete

GIVEN the bulk action toolbar is visible with N issues selected
WHEN I click "Set Priority" and select "High"
THEN all N selected issues have their priority updated to High
AND the update is reflected in the list view within 5 seconds without a page reload
AND the bulk action toolbar remains visible

GIVEN I bulk-update state on a set of issues that include some with invalid transitions
WHEN the update is applied
THEN issues with valid transitions update successfully
AND issues with invalid transitions show an inline error indicator
AND a summary toast reads: "[X] issues updated, [Y] issues skipped (invalid state transition)"
```

**Business Rules Applied**:
- [[business_rules#BR-008]] - State updates must respect state machine; invalid transitions are skipped, not silently accepted
- [[business_rules#BR-014]] - Bulk updates affect the actual issue data (visible to all users), not just personal view filters

**UI/UX Notes**:
- Checkbox must appear on hover of each issue row (not always visible, to reduce clutter)
- Bulk action toolbar must be sticky at the bottom of the view
- Partial failure must be communicated clearly (not silently succeed on some and fail on others)

**Technical Notes**:
- Bulk update API must be a single endpoint accepting an array of issue IDs and patch fields, not N individual requests
- Partial success (some valid, some invalid transitions) returns HTTP 207 Multi-Status

**Out of Scope**:
- Bulk delete (separate story with higher confirmation requirement)

**Dependencies**: None

**Related Stories**: US-ISSUE-002, US-VIEW-001

---

### US-ISSUE-005: Apply Labels (Not Label Categories) to Issues

**As a** [PER-004] Sam (Product Manager)
**I want to** apply labels to issues to categorize them
**So that** I can filter and group issues by label during triage

**Priority**: P2 (High)

**Story Points**: 2

**Acceptance Criteria**:

```gherkin
GIVEN I am editing an issue
WHEN I open the label selector
THEN I see a list of labels organized by their categories (e.g., "Bug", "Feature" under category "Type")
AND category names are shown as non-selectable group headers
AND only individual labels (not category names) have selection checkboxes

GIVEN the label selector is open
WHEN I click on a label category name (not a label within it)
THEN nothing is selected (categories are not selectable)
AND no error is shown (categories visually indicate they are not selectable)

GIVEN the label selector is open
WHEN I click on a label within a category
THEN the label is applied to the issue
AND the label appears on the issue card in list view

GIVEN a developer calls the API directly with a LabelCategory ID in the labels field
WHEN the request is processed
THEN the API returns HTTP 422 with message: "Label categories cannot be applied to issues. Use a label ID instead."
```

**Business Rules Applied**:
- [[business_rules#BR-012]] - Label categories cannot be applied to issues; only individual labels within categories can

**UI/UX Notes**:
- Category headers in the label dropdown must be styled as non-interactive (greyed, no hover state, no checkbox)
- Visual hierarchy: Category header (bold, non-clickable) → Labels (indented, clickable)

**Technical Notes**:
- Label and LabelCategory are separate model types; the issue's `labels` array must only accept `Label` IDs, not `LabelCategory` IDs
- Validation must be in the API layer (not just UI) because integrations and the API can bypass the UI

**Out of Scope**:
- Creating or deleting label categories (admin story)

**Dependencies**: None

**Related Stories**: US-VIEW-001

---

## Epic: Cycle (Sprint) Management

### Description

Cycles are time-boxed sprints with start and end dates. This epic covers creating cycles, adding issues to cycles, tracking burndown, and closing cycles.

### Business Value

Sprint velocity and cycle completion rate are how Jordan (PER-002) and Alex's (PER-001) manager measure their work. Cycles must be reliable and accurate; broken burndown or state tracking undermines the team's core accountability mechanism.

---

### US-CYCLE-001: Create a Cycle with Custom Dates

**As a** [PER-002] Jordan (Engineering Manager)
**I want to** create a new cycle for a project with custom start and end dates
**So that** I can define sprint boundaries and give the team a time-boxed container for their work

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am an Admin in a project
WHEN I navigate to the Cycles section and click "New Cycle"
THEN a creation form opens with fields: Name (required), Start Date, End Date, Description (optional)

GIVEN the cycle creation form is open
WHEN I submit with Start Date = 2026-04-01 and End Date = 2026-04-14
THEN the cycle is created with those dates
AND it appears in the Cycles list with status "Upcoming" (if start date is in the future)

GIVEN the cycle creation form is open
WHEN I submit with End Date < Start Date (e.g., Start = 2026-04-14, End = 2026-04-01)
THEN the form does NOT submit
AND an inline error appears under End Date: "Cycle end date must be on or after the start date."

GIVEN a cycle exists
WHEN the current date crosses the start date
THEN the cycle status changes to "Active" automatically
AND issues assigned to the cycle appear in the active cycle view
```

**Business Rules Applied**:
- [[business_rules#BR-007]] - Cycles enabled by default; admin sets custom dates; end_date >= start_date required

**UI/UX Notes**:
- Date pickers must enforce the end >= start constraint in the UI (disable dates before start date in the end date picker)
- Cycle status (Upcoming / Active / Completed) must be clearly labeled

**Technical Notes**:
- `start_date` and `end_date` stored as date (not datetime) to avoid timezone edge cases
- Status is computed field: if today < start_date → Upcoming; start_date <= today <= end_date → Active; today > end_date → Completed

**Out of Scope**:
- Recurring cycles (auto-create next sprint)

**Dependencies**: None

**Related Stories**: US-CYCLE-002

---

### US-CYCLE-002: Add Issues to Active Cycle

**As a** [PER-001] Alex (Software Engineer)
**I want to** pull issues from the backlog into the current active cycle
**So that** I can commit to a set of work for the sprint

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing the active cycle for my project
WHEN I click "Add issues"
THEN a panel or modal opens showing all backlog issues not yet in any cycle
AND I can select one or more issues

GIVEN I have selected 5 backlog issues
WHEN I click "Add to cycle"
THEN all 5 issues appear in the active cycle view
AND the backlog count decreases by 5
AND the cycle's issue count increases by 5

GIVEN an issue is already in a different cycle
WHEN I view the "Add issues" panel
THEN that issue appears with a label showing which cycle it belongs to
AND I cannot add it to the current cycle without removing it from the other cycle first
AND an error reads: "This issue is already in [Cycle Name]. Remove it from that cycle before adding here."
```

**Business Rules Applied**:
- [[business_rules#BR-007]] - Cycles are per-project; issues within the cycle must belong to the same project

**UI/UX Notes**:
- Show issue title, current state, and assignee in the add-issues panel for context
- Allow filtering the add-issues panel by state, label, and assignee

**Technical Notes**:
- An issue can only belong to one cycle at a time (one-to-one cycle assignment per issue)
- Moving an issue from one cycle to another must be an atomic operation

**Out of Scope**:
- Moving issues between cycles via drag-and-drop on a timeline view

**Dependencies**: US-CYCLE-001

**Related Stories**: US-CYCLE-003

---

### US-CYCLE-003: View Cycle Burndown

**As a** [PER-002] Jordan (Engineering Manager)
**I want to** see a burndown chart for the active cycle showing total issues vs. completed issues over time
**So that** I can identify at a glance whether the team is on track or falling behind

**Priority**: P2 (High)

**Story Points**: 5

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing the active cycle detail page
WHEN the page loads
THEN a burndown chart is visible showing:
  - X-axis: dates from cycle start to cycle end
  - Y-axis: number of issues (or story points if configured)
  - Ideal line: straight line from total issues on start date to 0 on end date
  - Actual line: cumulative count of remaining open issues per day

GIVEN 5 issues are closed today
WHEN I view the burndown chart
THEN the actual line reflects the 5 completions in today's data point
AND the chart updates within 60 seconds of the state change (near real-time, not daily batch)

GIVEN the cycle has 0 issues
WHEN I view the burndown
THEN an empty state message reads: "No issues in this cycle yet. Add issues to see burndown data."
```

**Business Rules Applied**:
- [[business_rules#BR-008]] - "Completed" state must be the project's designated terminal state; burndown counts issues in non-terminal states as "remaining"

**UI/UX Notes**:
- Burndown must load in < 3 seconds even for cycles with 100+ issues
- Mobile-friendly chart (horizontal scroll on small screens)

**Technical Notes**:
- Burndown data should be pre-computed and cached; recalculated on issue state change events
- "Completed" states are those marked as `is_terminal = true` in the project state config

**Out of Scope**:
- Story point-based burndown (requires story point field to be enabled per project)

**Dependencies**: US-CYCLE-001, US-CYCLE-002

**Related Stories**: US-ISSUE-002

---

## Epic: Workspace and Member Management

### Description

Jordan (PER-002) manages who is in the workspace, what roles they have, and what projects they can access. This epic covers inviting members, enforcing seat limits, assigning roles, and the workspace deletion flow.

### Business Value

Access control is a critical compliance requirement. Incorrect permissions cause security incidents and cause Jordan's team to lose trust in the system. The 13th-invite blocking rule and the owner-only deletion rule must be enforced without exception.

---

### US-ADMIN-001: Invite a New Member to the Workspace

**As a** [PER-002] Jordan (Engineering Manager)
**I want to** invite a new engineer by email with a selected workspace role
**So that** they can access the workspace and the projects I assign them to

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am an Admin in the workspace and the current member count is < 12 (free tier)
WHEN I navigate to Workspace Settings > Members and enter an email address and role
AND I click "Invite"
THEN an invitation email is sent to the address
AND the member appears in the pending invites list with status "Invited"
AND the page does not reload (invite completes without full page refresh)

GIVEN I am an Admin in the workspace on the free tier
AND the current accepted member count is exactly 12
WHEN I attempt to invite the 13th member
THEN the invite button is disabled OR the submission is blocked before sending
AND a modal or inline message reads: "Your workspace has reached the 12-seat limit on the free plan. Upgrade to Business to add unlimited members."
AND no invitation email is sent

GIVEN I am a Member (not Admin) in the workspace
WHEN I navigate to Workspace Settings
THEN the "Invite Member" button is not visible
AND if accessed directly via URL, the invite endpoint returns HTTP 403
```

**Business Rules Applied**:
- [[business_rules#BR-001]] - Free tier limited to 12 accepted seats; 13th invite blocked
- [[business_rules#BR-004]] - Only Admins can invite members

**UI/UX Notes**:
- Seat counter should be visible in Settings: "12 / 12 seats used" with upgrade CTA when at limit
- Pending invites do not count toward the seat limit until accepted (per BR-001 implementation note)

**Technical Notes**:
- Seat check must use accepted member count, not pending invite count
- HTTP 403 must be returned from the API if a non-Admin calls the invite endpoint

**Out of Scope**:
- Bulk CSV invite
- SSO-based provisioning

**Dependencies**: None

**Related Stories**: US-ADMIN-002

---

### US-ADMIN-002: Assign Members to Projects After Invite

**As a** [PER-002] Jordan (Engineering Manager)
**I want to** assign an accepted workspace member to a specific project with a project-level role
**So that** they can see and work on that project's issues

**Priority**: P1 (Critical)

**Story Points**: 2

**Acceptance Criteria**:

```gherkin
GIVEN a workspace member has accepted their invite
WHEN I navigate to Project Settings > Members and add the member
THEN the member is added with the selected project role (Member or Admin)
AND the change takes effect immediately (member can access the project within 30 seconds)
AND no page reload is required for the change to persist

GIVEN a Member-level workspace user is assigned Admin on a specific project
WHEN they access that project
THEN they have Admin-level permissions within the project (per BR-003: higher permission wins)
AND they still cannot invite workspace members (workspace-level Admin required per BR-004)

GIVEN a Guest user in the workspace
WHEN I add them to a project as Viewer
THEN they can access that project's issues read-only
AND they cannot see other projects, the workspace member list, or workspace settings (per BR-005)
```

**Business Rules Applied**:
- [[business_rules#BR-003]] - Effective permission = MAX(workspace role, project role)
- [[business_rules#BR-004]] - Workspace-level Admin actions still require workspace Admin role regardless of project role
- [[business_rules#BR-005]] - Guests can only see projects they are explicitly added to

**UI/UX Notes**:
- Role assignment change must apply in < 30 seconds; show a success toast
- When assigning a Guest, show a warning: "Guests have read-only access. They cannot create or edit issues."

**Technical Notes**:
- Permission resolution must be server-side; do not rely on client-side caching of role
- Role changes must invalidate any cached permission tokens for that user

**Out of Scope**:
- Project-level role changes applied in bulk across multiple projects simultaneously

**Dependencies**: US-ADMIN-001

**Related Stories**: US-GUEST-001

---

### US-ADMIN-003: Define Project Issue States (State Machine Configuration)

**As a** [PER-002] Jordan (Engineering Manager)
**I want to** define the issue states and allowed transitions for a project
**So that** the team uses a consistent state machine and reports reflect actual workflow stages

**Priority**: P1 (Critical)

**Story Points**: 5

**Acceptance Criteria**:

```gherkin
GIVEN I am an Admin on a project
WHEN I navigate to Project Settings > States
THEN I see the current list of states with their names, colors, and category (Backlog, Unstarted, Started, Completed, Cancelled)

GIVEN the States settings page is open
WHEN I add a new state "In Review" with category "Started" and color #FFAA00
THEN the state is added to the project's state list
AND immediately available in the state dropdown for all issues in this project

GIVEN a state "In Review" exists in the project
WHEN I delete the state
AND there are issues currently in "In Review" state
THEN the system blocks deletion
AND shows an error: "Cannot delete state 'In Review' — [N] issues are currently in this state. Move them first."

GIVEN a state is marked as is_terminal = true (Completed or Cancelled category)
WHEN I view the burndown chart
THEN issues in terminal states are counted as "done" in the burndown calculation
```

**Business Rules Applied**:
- [[business_rules#BR-008]] - Admin defines states; free-form status not allowed; issues must use defined states only

**UI/UX Notes**:
- State category colors: Backlog (grey), Unstarted (orange), Started (blue), Completed (green), Cancelled (red)
- Drag-to-reorder states for display order in dropdowns

**Technical Notes**:
- Each state has: id, name, color, category (enum), is_terminal (bool), project_id, display_order
- State deletion must check `issues.state_id = state.id` before allowing delete

**Out of Scope**:
- Transition rules (which states can transition to which) — this is a future enhancement beyond basic state machine

**Dependencies**: None

**Related Stories**: US-ISSUE-002

---

### US-ADMIN-004: Delete Workspace (Owner Only)

**As a** workspace Owner
**I want to** permanently delete the workspace and all its data
**So that** I can shut down the workspace when it is no longer needed

**Priority**: P2 (High)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am the workspace Owner
WHEN I navigate to Workspace Settings > Danger Zone
THEN I see a "Delete Workspace" button

GIVEN I click "Delete Workspace"
WHEN the confirmation dialog opens
THEN it requires me to type the exact workspace name to confirm
AND it displays: "This will permanently delete the workspace and all projects, issues, cycles, and modules. This cannot be undone."

GIVEN I type the correct workspace name
WHEN I click "Permanently Delete"
THEN the workspace and all associated data are deleted
AND I am redirected to workspace creation or a landing page
AND an email confirmation of deletion is sent to the owner

GIVEN I am an Admin (not Owner)
WHEN I navigate to Workspace Settings > Danger Zone
THEN the "Delete Workspace" button is not visible
AND if I call the delete endpoint directly via API
THEN I receive HTTP 403 with message: "Only the workspace owner can delete a workspace."
```

**Business Rules Applied**:
- [[business_rules#BR-010]] - Only the workspace Owner (not Admin) can delete the workspace

**UI/UX Notes**:
- Danger Zone section must have a red visual treatment with high-contrast warnings
- "Type workspace name" confirmation is required (not just a checkbox)

**Technical Notes**:
- `DELETE /api/v1/workspaces/{id}` must check `requesting_user.workspace_role == OWNER`
- Deletion is a soft-delete initially (24-hour recovery window), then hard-delete
- All cascade deletes (projects, issues, cycles, modules, members) must be transactional

**Out of Scope**:
- Workspace export before deletion (separate feature)

**Dependencies**: None

**Related Stories**: None

---

## Epic: Guest Access

### Description

Casey (PER-003) represents external reviewers who access specific project issues via a shared link. This epic covers how public project sharing works and what Guests can and cannot do.

### Business Value

The "share with a stakeholder" use case is blocked entirely if Guests must create accounts. Casey's churn trigger is a login wall. This epic must ensure public project links work without authentication on cloud instances.

---

### US-GUEST-001: Access a Public Project via Share Link (No Login Required)

**As a** [PER-003] Casey (Contractor / External Reviewer)
**I want to** open a shared project link and read issues without creating an account
**So that** I can review the team's work and provide feedback without onboarding friction

**Priority**: P1 (Critical)

**Story Points**: 5

**Acceptance Criteria**:

```gherkin
GIVEN a project is set to public sharing and Jordan shares the project URL
WHEN Casey opens the URL in a browser (not logged in, no Plane account)
THEN the project issue list loads within 5 seconds
AND no login modal, account creation prompt, or auth redirect appears
AND Casey can browse all issues in the project

GIVEN Casey is viewing the public project issue list
WHEN Casey clicks on an individual issue
THEN the issue detail page loads showing: title, description, state, assignee, labels, sub-issues, and creation date
AND Casey cannot see the workspace member list
AND Casey cannot see any other projects in the workspace

GIVEN Casey is viewing a public project issue
WHEN Casey attempts to edit the issue title or state
THEN no edit controls are visible (edit buttons, inline edit, state dropdown are all hidden or disabled)
AND if Casey calls the update API directly
THEN HTTP 403 is returned with "Guest users cannot modify issues."

GIVEN the project is set to private (not public)
WHEN Casey opens the previously shared URL
THEN a message reads: "This project is private or the link has been revoked."
AND no issue content is shown
```

**Business Rules Applied**:
- [[business_rules#BR-005]] - Guest can only see assigned project; no workspace access, no member list
- [[business_rules#BR-015]] - Cloud instances allow public project access without login

**UI/UX Notes**:
- Public project view must load in < 5 seconds on a cold browser (Casey's frustration threshold)
- No Plane header nav for guest view — minimal chrome, focused on issues
- "Guest view" label should be visible so Casey knows they have limited access

**Technical Notes**:
- Public project URLs are shareable tokens, not authenticated sessions
- Rate limiting must apply to public project views to prevent scraping
- Guest read operations must not require a user session; authorization is based on the project's public setting

**Out of Scope**:
- Guest commenting (separate access control story)
- Guest SSO login

**Dependencies**: US-ADMIN-002

**Related Stories**: US-ADMIN-002

---

## Epic: View Filters and Persistence

### Description

Sam (PER-004) and Alex (PER-001) use filtered views as their daily working context. Filters must persist per user per project across sessions and must not affect other users' views.

### Business Value

Filter persistence is a churn trigger for Sam (PER-004): if filters reset every session, Sam rebuilds a Notion duplicate to avoid the daily setup cost. BR-014 defines this as a first-class requirement, not a nice-to-have.

---

### US-VIEW-001: Persist View Filters Across Sessions (Per User Per Project)

**As a** [PER-004] Sam (Product Manager)
**I want to** set filters on the issue list (e.g., Priority = High, State = Backlog) and have those filters still applied when I return to the view in a new browser session
**So that** I do not have to rebuild my working view every morning

**Priority**: P1 (Critical)

**Story Points**: 3

**Acceptance Criteria**:

```gherkin
GIVEN I am viewing Project A's issue list as Sam
WHEN I set filters: Priority = High, State = Backlog
THEN the filtered view shows only matching issues immediately

GIVEN I have set Priority = High, State = Backlog in Project A
WHEN I close the browser and reopen Plane the next day
THEN Project A's issue list loads with Priority = High, State = Backlog filters still applied
AND the filter chips are visible showing the active filters

GIVEN Sam has filters Priority = High on Project A
AND Alex is also viewing Project A's issue list
THEN Alex does NOT see Sam's filters applied to their view
AND Alex's view shows all issues (or Alex's own saved filters if set)

GIVEN I clear all filters in Project A
WHEN I close and reopen the browser
THEN Project A loads with no filters applied
AND the cleared state is persisted (not reverted to previous filters)
```

**Business Rules Applied**:
- [[business_rules#BR-014]] - Filters are per-user per-project; persist across sessions; do not affect other users

**UI/UX Notes**:
- Active filters must be visible as chips/pills in the filter bar at all times
- "Clear filters" button must be available when any filter is active
- Filter state must load before the issue list renders (not applied after issues load, causing visual jump)

**Technical Notes**:
- Filters stored server-side as `user_project_filter` table: (user_id, project_id, filter_config JSON)
- Do NOT use localStorage or sessionStorage; must survive browser clears and different machines
- Filter config schema must be versioned to handle backward compatibility when new filter types are added

**Out of Scope**:
- Shared/public saved views (separate "Saved Views" feature)
- Workspace-wide filter presets

**Dependencies**: None

**Related Stories**: US-ISSUE-004

---

## Story Status Summary

| ID | Title | Priority | Points | Status |
|----|-------|----------|--------|--------|
| US-ISSUE-001 | Create issue via keyboard shortcut | P1 | 3 | Documented |
| US-ISSUE-002 | Update issue state < 5 seconds | P1 | 2 | Documented |
| US-ISSUE-003 | Create sub-issue from parent | P1 | 3 | Documented |
| US-ISSUE-004 | Bulk update issue priority and state | P1 | 5 | Documented |
| US-ISSUE-005 | Apply labels (not categories) to issues | P2 | 2 | Documented |
| US-CYCLE-001 | Create cycle with custom dates | P1 | 3 | Documented |
| US-CYCLE-002 | Add issues to active cycle | P1 | 3 | Documented |
| US-CYCLE-003 | View cycle burndown | P2 | 5 | Documented |
| US-ADMIN-001 | Invite member (with 12-seat limit enforcement) | P1 | 3 | Documented |
| US-ADMIN-002 | Assign members to projects | P1 | 2 | Documented |
| US-ADMIN-003 | Define project states (state machine config) | P1 | 5 | Documented |
| US-ADMIN-004 | Delete workspace (owner only) | P2 | 3 | Documented |
| US-GUEST-001 | Guest access via public link (no login) | P1 | 5 | Documented |
| US-VIEW-001 | Persist view filters across sessions | P1 | 3 | Documented |

---

## Definition of Done

A story is complete when:

- [ ] All acceptance criteria pass in integration tests
- [ ] Code reviewed and merged to main
- [ ] Unit tests written and passing for all business rule enforcement points
- [ ] API returns correct error codes (422 for validation, 403 for permission violations)
- [ ] UI matches acceptance criteria (no edit controls visible to Guest, correct error messages shown)
- [ ] Product owner accepts in demo

---

## Related Documents

- [[personas]] - Persona definitions (PER-001 through PER-004)
- [[business_rules]] - Rules BR-001 through BR-015 referenced in stories
- [[features]] - Detailed feature specifications
- [[workflows]] - Workflows that these stories support

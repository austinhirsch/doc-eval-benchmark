<!-- benchmark-v1: gap-filled for full issue coverage -->
---
status: complete
implementation: 100%
last_updated: 2026-03-28
updated_by: benchmark-generator
phase: 1
priority: high
modules: [issues, cycles, workspace, members, views, labels, modules, integrations]
code_paths: []
depends_on: [personas, business_rules, user_stories]
blocks: []
needs_work: []
tags: [feature, specification, plane]
---

# Feature Specifications: Plane Project Management Platform

> **Purpose**: Detailed functional specifications for all core Plane features — issue management, cycle management, workspace and member management, guest access, view filtering, and label management.

---

## Feature: Issue Management

> **Purpose**: Enable engineers and PMs to create, update, organize, and track issues through a project-defined state machine with sub-issue hierarchy and real-time collaborative editing.

---

### Overview

#### Summary

Issue management is the core product loop of Plane. An issue represents a unit of work — a bug, task, feature, or sub-task — that lives inside a project within a workspace. Issues follow a project-defined state machine (not free-form status), support a three-level hierarchy (epic → issue → sub-issue), and support real-time collaborative editing for descriptions.

The issue creation flow is optimized for speed: a keyboard shortcut (`C`) opens the creation modal from any view. State updates are optimistic (immediate UI feedback before server confirmation). Bulk operations allow triage-scale changes without one-at-a-time updates.

Every issue must belong to exactly one project. Sub-issues must belong to the same project as their parent (BR-009). State transitions must follow the project's configured state machine (BR-008).

#### Key Capabilities

- **Fast creation**: Keyboard shortcut `C` opens creation modal from any view; minimal required fields (title only); < 10 second creation path
- **State machine**: Admin-defined states per project; issues can only transition to valid states; terminal states (Completed, Cancelled) used for burndown calculation
- **Hierarchy**: Epic → Issue → Sub-issue with enforced same-project constraint
- **Bulk operations**: Multi-select with bulk state, priority, and assignee updates
- **Real-time collaboration**: Last-write-wins for simple fields; operational transforms (OT) for description field
- **Label system**: Labels grouped by categories; only individual labels (not categories) can be applied to issues

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-ISSUE-001 | Create issue via keyboard shortcut | P1 |
| US-ISSUE-002 | Update issue state < 5 seconds | P1 |
| US-ISSUE-003 | Create sub-issue from parent | P1 |
| US-ISSUE-004 | Bulk update priority and state | P1 |
| US-ISSUE-005 | Apply labels (not categories) to issues | P2 |

---

### Functional Requirements

#### FR-ISSUE-001: Issue Creation

**Description**: Any authenticated Member or Admin can create an issue in any project they have access to. The creation modal must be accessible from any view via the `C` keyboard shortcut.

**Trigger**: User presses `C` key (any authenticated view) or clicks "+ New Issue" button

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| title | string | Yes | 1–255 characters; cannot be blank |
| project_id | UUID | Yes | User must have Member or higher access to this project |
| state_id | UUID | No | Must be a valid state in the project's state list (BR-008); defaults to project's default state if omitted |
| description | rich text | No | Operational transform-managed (BR-011) |
| priority | enum | No | None, Urgent, High, Medium, Low; default = None |
| assignee_id | UUID | No | Must be a member of the same project |
| labels | UUID[] | No | Must be Label IDs (not LabelCategory IDs) per BR-012 |
| parent_id | UUID | No | If set, validates that parent's project_id matches this issue's project_id per BR-009 |
| due_date | date | No | ISO 8601 date |

**Processing**:
1. Validate all required fields
2. Validate project access for the creating user
3. Validate state_id exists in the project's state list; if omitted, assign project default state
4. If parent_id is provided, validate parent.project_id == issue.project_id; reject with HTTP 422 if mismatch
5. Validate all label IDs are Label records (not LabelCategory records); reject with HTTP 422 if any are categories
6. Create issue record with created_by = requesting user
7. Emit real-time event to all project subscribers for live view updates
8. Return 201 Created with issue object

**Outputs**:
| Output | Type | Description |
|--------|------|-------------|
| issue | Issue object | Full created issue including generated ID, sequence number, timestamps |

**Error Handling**:
| Condition | Response |
|-----------|----------|
| title is blank | HTTP 422: "Title is required." |
| state_id not in project states | HTTP 422: "Invalid state. Use one of the states defined for this project." |
| parent_id references issue in different project | HTTP 422: "Sub-issues must belong to the same project as their parent." |
| label ID is a LabelCategory ID | HTTP 422: "Label categories cannot be applied to issues. Use a label ID instead." |
| User does not have project access | HTTP 403: "You do not have access to this project." |

---

#### FR-ISSUE-002: Issue State Update

**Description**: Members and Admins can update the state of any issue in their project. State transitions must follow the project's configured state machine.

**Trigger**: User clicks state pill in list view or issue detail; API PATCH request

**Processing**:
1. Validate new state_id exists in the project's state list
2. Validate the transition is allowed (current state → new state must be valid per project transition graph)
3. Apply optimistic update in UI (before server response)
4. Persist change; emit real-time event
5. If server rejects, roll back optimistic update and show toast error

**Error Handling**:
| Condition | Response |
|-----------|----------|
| new state not in project states | HTTP 422: "Invalid state." |
| transition not allowed by state machine | HTTP 422: "Invalid state transition from [current] to [target]." |

---

#### FR-ISSUE-003: Sub-Issue Creation, Validation, and Ordering

**Description**: Any Member can add a sub-issue to an existing issue. The sub-issue must belong to the same project as the parent. Sub-issues are displayed in a user-controlled persistent order.

**Trigger**: User clicks "Add sub-issue" in issue detail view; user reorders sub-issues via drag-and-drop

**Processing**:
1. Pre-set the sub-issue's project_id to parent issue's project_id
2. Lock the project selector in the sub-issue creation form to the parent's project
3. On save, re-validate parent.project_id == sub_issue.project_id server-side
4. Assign the new sub-issue a `display_order` value = current max display_order for this parent + 1 (appends to end of list)
5. When rendering sub-issues, return them ordered by display_order ASC NULLS LAST, created_at ASC. This order must be applied server-side in the query, not client-side after fetch.
6. When user reorders sub-issues (drag-and-drop), send PATCH `/issues/{parent_id}/sub-issues/reorder` with the full ordered array of sub-issue IDs. Server recalculates display_order for all sub-issues in the array atomically.
7. On parent issue deletion, cascade-delete all sub-issues (with user confirmation showing count)

**Display Order Invariant**: The order returned by the API for sub-issues of a given parent must be identical on every call, regardless of when the call is made. A different order on reload (without the user having reordered) is a bug (BR-016).

**Error Handling**:
| Condition | Response |
|-----------|----------|
| parent_id project mismatch (API bypass attempt) | HTTP 422: "Sub-issues must belong to the same project as their parent." |
| Reorder payload contains IDs not belonging to this parent | HTTP 422: "All sub-issue IDs in the reorder request must belong to the specified parent issue." |

---

#### FR-ISSUE-004: Bulk Issue Update

**Description**: Members can select multiple issues and apply batch changes to state, priority, or assignee.

**Trigger**: User selects multiple issues via checkboxes; bulk action toolbar appears

**Processing**:
1. Validate each issue in the selected set for the requested change independently
2. Apply valid changes; skip issues with invalid transitions (state machine violations per BR-008)
3. Return HTTP 207 Multi-Status if some changes succeed and some fail
4. UI displays: "[X] issues updated, [Y] issues skipped (invalid state transition)"

**Error Handling**:
| Condition | Response |
|-----------|----------|
| All issues fail validation | HTTP 422 with array of per-issue errors |
| Partial success | HTTP 207 with per-issue success/failure array |

---

---

#### FR-ISSUE-005: Cross-Project Issue Transfer

**Description**: A Member or Admin can transfer an issue from one project to another project within the same workspace. This is a supported operation (BR-018). Transfer is atomic: all field remapping and sub-issue re-parenting succeeds together or fails entirely.

**Trigger**: User selects "Move to project" from issue detail actions menu; API PATCH `/issues/{id}` with updated `project_id`

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| issue_id | UUID | Yes | Must be a valid issue the user has access to |
| destination_project_id | UUID | Yes | Must be in the same workspace; user must have Member or higher access |

**Processing**:
1. Validate destination_project_id is in the same workspace as the source project (BR-018; cross-workspace transfer is rejected per BR-013)
2. Remap state: find destination project's states; select the state whose category matches the current state's category. If no match found, assign destination project's default state.
3. Identify labels to drop: find which of the issue's current label IDs do not exist in the destination project; collect them for UI notification.
4. Identify assignees to remove: find which of the issue's current assignees are not members of the destination project; collect them for UI notification.
5. Clear cycle_id and module_id (cycles and modules are project-scoped; the issue's current assignments are not valid in the destination project).
6. Collect all direct sub-issues of this issue; they will be re-parented to the destination project in the same transaction.
7. Execute atomic transaction: update issue.project_id, issue.state_id (remapped), remove invalid labels, remove invalid assignees, clear cycle/module assignments, update all sub-issues' project_id to destination project.
8. If any step in the transaction fails, roll back entirely. Return HTTP 500 with error: "Issue transfer failed. No changes were made."
9. Return 200 with the updated issue object and a `transfer_summary` field indicating dropped labels and removed assignees.

**Error Handling**:
| Condition | Response |
|-----------|----------|
| destination_project_id is in a different workspace | HTTP 422: "Issues can only be transferred between projects within the same workspace." |
| User does not have access to destination project | HTTP 403: "You do not have access to the destination project." |
| Destination project has no states defined | HTTP 422: "Cannot transfer issue to a project with no states configured." |
| Transfer transaction fails | HTTP 500: "Issue transfer failed. No changes were made." (full rollback guaranteed) |

**Transfer Summary (UI)**:
After a successful transfer, the UI must display a notification listing: (a) labels that were dropped because they do not exist in the destination project, and (b) assignees that were removed because they are not members of the destination project. This notification is informational only; the transfer has already completed.

---

### Business Rules

#### Rules Applied to This Feature

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-006 | Issues are unlimited at all tiers | No count check on issue creation |
| BR-008 | Issue state must follow project state machine | Validate state_id and transition on every state update |
| BR-009 | Sub-issues must belong to same project as parent | Enforce at API layer on create and parent change |
| BR-011 | Real-time collaboration: OT for description, LWW for other fields | OT sync for description; standard PUT/PATCH for other fields |
| BR-012 | Label categories cannot be applied to issues | Reject LabelCategory IDs in issue.labels array |
| BR-016 | Sub-issue display order is persisted server-side per parent | ORDER BY display_order ASC NULLS LAST, created_at ASC in all sub-issue queries |
| BR-018 | Cross-project issue transfer within workspace is supported | PATCH project_id on issue; state remapping, label/assignee cleanup, sub-issue re-parenting all in single transaction |

#### Feature-Specific Rules

| Rule ID | Rule | Error Message |
|---------|------|---------------|
| ISS-001 | Issue title cannot exceed 255 characters | "Issue title must be 255 characters or fewer." |
| ISS-002 | An issue cannot be its own parent | "An issue cannot be a sub-issue of itself." |
| ISS-003 | Sub-issue display order must be server-side persisted and returned consistently (BR-016) | No error; a non-deterministic order is a silent bug, not a user-facing error |

---

### Data Model

#### Primary Entities

| Entity | Role in Feature |
|--------|-----------------|
| Issue | Primary record; contains title, state, priority, assignee, description, parent_id |
| IssueState | Project-specific states; defines valid states and terminal flags |
| Label | Tags applied to issues; grouped by LabelCategory |
| LabelCategory | Organizational container for labels; cannot be applied directly to issues |

#### Key Fields

| Entity | Field | Usage in Feature |
|--------|-------|------------------|
| Issue | state_id | Must reference IssueState in the same project |
| Issue | parent_id | If set, must reference an Issue in the same project_id |
| Issue | labels | Array of Label UUIDs (not LabelCategory UUIDs) |
| Issue | display_order | Integer; controls sub-issue order within parent; NULL treated as creation order; scoped per parent_id |
| IssueState | is_terminal | True for Completed/Cancelled states; used in burndown calculation |

#### Relationships

```
Workspace ──1:N──▶ Project ──1:N──▶ Issue ──0:N──▶ SubIssue
                           ──1:N──▶ IssueState
                           ──1:N──▶ LabelCategory ──1:N──▶ Label
```

---

### Security & Permissions

#### Role Access to Issues

| Role | Create | Read | Update | Delete | Notes |
|------|--------|------|--------|--------|-------|
| Owner | ✅ | ✅ | ✅ | ✅ | Full access |
| Admin | ✅ | ✅ | ✅ | ✅ | Full access |
| Member | ✅ | ✅ | ✅ | ✅ | Own and others' issues within assigned projects |
| Guest | ❌ | ✅ | ❌ | ❌ | Read-only per BR-005 |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Issue creation modal open | < 500ms | From `C` keypress to modal visible |
| Issue list load | < 2 seconds | Per PER-001 frustration threshold |
| State update (optimistic) | < 200ms (UI) | Server confirmation async |
| Bulk update (up to 50 issues) | < 5 seconds | Per PER-004 frustration threshold |

---

## Feature: Cycle Management

> **Purpose**: Enable Engineering Managers to create time-boxed sprints (cycles), add issues, track burndown, and manage sprint completion.

---

### Overview

#### Summary

Cycles are Plane's sprint mechanism. Each cycle has a name, start date, and end date. Admins create and configure cycles; Members add issues to cycles and track progress. Cycles are per-project and per-workspace scoped (BR-013).

A cycle's status is computed from its dates: Upcoming (not started), Active (in progress), Completed (past end date). Only one cycle can be active per project at a time (the one whose date range includes today). Issues can only belong to one cycle at a time.

Burndown tracking counts issues in non-terminal states as remaining and updates near real-time as issues are completed.

#### Key Capabilities

- **Date-gated status**: Upcoming / Active / Completed computed from today's date vs. start/end dates
- **Issue assignment**: Issues pulled from backlog into cycle; each issue belongs to at most one cycle
- **Burndown chart**: Ideal line + actual remaining issues; updates within 60 seconds of state changes
- **Date validation**: end_date >= start_date enforced at creation and edit (BR-007)

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-CYCLE-001 | Create cycle with custom dates | P1 |
| US-CYCLE-002 | Add issues to active cycle | P1 |
| US-CYCLE-003 | View cycle burndown | P2 |

---

### Functional Requirements

#### FR-CYCLE-001: Cycle Creation and Validation

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| name | string | Yes | 1–255 characters |
| start_date | date | Yes | ISO 8601 date |
| end_date | date | Yes | Must be >= start_date (BR-007) |
| description | string | No | Optional |
| project_id | UUID | Yes | Requesting user must be Admin on this project |

**Error Handling**:
| Condition | Response |
|-----------|----------|
| end_date < start_date | HTTP 422: "Cycle end date must be on or after the start date." |
| Non-Admin attempts to create cycle | HTTP 403: "Only project Admins can create cycles." |

---

#### FR-CYCLE-002: Issue Assignment to Cycle

**Description**: Issues can be assigned to or removed from a cycle. An issue can only be in one cycle at a time.

**Processing**:
1. When adding an issue to a cycle, check if issue already has a cycle_id
2. If issue is already in another cycle, reject with error
3. Set issue.cycle_id = this cycle's ID
4. Remove from backlog computed view

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Issue already in a different cycle | HTTP 422: "This issue is already in [Cycle Name]. Remove it from that cycle before adding here." |

---

#### FR-CYCLE-003: Burndown Calculation

**Description**: Burndown data is pre-computed and cached per cycle. It reflects the count of remaining (non-terminal) issues per day from cycle start to today.

**Processing**:
1. On issue state change, if issue is in a cycle, update the cycle's burndown cache
2. Cache invalidation and recomputation must complete within 60 seconds of the state change event
3. Ideal line: total_issues_at_start / (end_date - start_date) per day
4. Actual line: count of issues where state.is_terminal = false per day
5. "Completed" = any state with is_terminal = true

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-007 | end_date >= start_date | Enforced at API and UI |
| BR-013 | Cycles are workspace-scoped; no cross-workspace transfer | cycle.project_id must belong to the same workspace; no transfer endpoint |

---

### Security & Permissions

#### Role Access to Cycles

| Role | Create | Read | Update | Delete | Notes |
|------|--------|------|--------|--------|-------|
| Owner | ✅ | ✅ | ✅ | ✅ | |
| Admin | ✅ | ✅ | ✅ | ✅ | |
| Member | ❌ | ✅ | ❌ | ❌ | Can add/remove issues from cycle |
| Guest | ❌ | ✅ | ❌ | ❌ | Read-only |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Burndown chart load | < 3 seconds | Per PER-002 expectations |
| Cycle list load | < 3 seconds | Settings pages per PER-002 threshold |
| Burndown cache update after state change | < 60 seconds | Near real-time |

---

## Feature: Workspace and Member Management

> **Purpose**: Enable Admins to manage workspace membership, roles, seat limits, and project access, with the workspace Owner having exclusive access to workspace deletion.

---

### Overview

#### Summary

Workspace management encompasses inviting members, assigning roles, managing seat limits (BR-001), and configuring who can access which projects. The permission model is dual-layer: workspace role + project role, with effective permission = MAX of the two (BR-003).

Admin-only workspace actions (invite, settings, billing, integrations) are enforced at the API layer regardless of project role (BR-004). Guest restrictions (read-only, no workspace visibility) are always enforced (BR-005). Workspace deletion is Owner-only (BR-010).

#### Key Capabilities

- **Seat limit enforcement**: Free tier blocks the 13th invite with upgrade prompt (BR-001)
- **Dual-layer RBAC**: Effective permission = MAX(workspace role, project role) (BR-003)
- **Admin-only actions**: Invite, settings, billing, integrations require workspace Admin role (BR-004)
- **Guest isolation**: Guests see only their assigned projects; no workspace context (BR-005)
- **Owner-only deletion**: Workspace delete requires Owner; Admins cannot delete (BR-010)
- **Self-hosted registration control**: Admin can disable public registration on self-hosted instances (BR-015)

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-ADMIN-001 | Invite member (with 12-seat limit enforcement) | P1 |
| US-ADMIN-002 | Assign members to projects | P1 |
| US-ADMIN-003 | Define project states (state machine config) | P1 |
| US-ADMIN-004 | Delete workspace (owner only) | P2 |

---

### Functional Requirements

#### FR-ADMIN-001: Member Invite with Seat Limit Enforcement

**Description**: Admins can invite new members by email. On free tier, the 13th invite is blocked before sending.

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| email | string | Yes | Valid email format |
| workspace_role | enum | Yes | Admin, Member, Guest |

**Processing**:
1. Verify requesting user has workspace role = Admin or Owner (BR-004)
2. Count current ACCEPTED members (pending invites do not count per BR-001)
3. If workspace is on free tier AND accepted_member_count >= 12: reject with upgrade prompt
4. Send invitation email
5. Create pending invite record
6. Return 201 Created

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Requester is not Admin | HTTP 403: "Only workspace Admins can invite members." |
| Free tier at 12 accepted members | HTTP 422: "Your workspace has reached the 12-seat limit on the free plan. Upgrade to Business to add unlimited members." |
| Email already in workspace | HTTP 422: "A member with this email already exists in the workspace." |

---

#### FR-ADMIN-002: Role-Based Permission Resolution

**Description**: On every permission check, the system computes effective_role = MAX(workspace_role, project_role).

**Processing**:
1. Retrieve user's workspace_role and project_role for the current project
2. Compare ranks: Owner (4) > Admin (3) > Member (2) > Guest (1)
3. effective_role = whichever has the higher rank
4. Evaluate the requested action against effective_role
5. Never allow project_role to downgrade a higher workspace_role

**Example**:
- Workspace role: Member; Project role: Admin → Effective role: Admin (can create cycles in this project)
- Workspace role: Admin; Project role: Member → Effective role: Admin (workspace Admin always wins)
- Guest workspace role with any project role → Effective role: Guest (Guest cannot be elevated above Guest)

---

#### FR-ADMIN-003: Workspace Deletion (Owner-Only)

**Description**: Only the workspace Owner can delete the workspace. Admins cannot perform this action.

**Processing**:
1. Verify requesting user's workspace_role = Owner
2. Present "type workspace name" confirmation dialog
3. On confirmation match, soft-delete workspace (24-hour recovery window)
4. Send deletion confirmation email to Owner
5. Hard-delete after 24 hours (all projects, issues, cycles, modules, members)
6. Cascade is transactional: all-or-nothing

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Requester is Admin (not Owner) | HTTP 403: "Only the workspace owner can delete a workspace." |
| Workspace name confirmation mismatch | UI error: "The workspace name you entered does not match. Deletion cancelled." |

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-001 | Free tier: max 12 accepted seats | Count accepted members before invite; block 13th |
| BR-002 | Business: unlimited seats | No seat check on Business/Enterprise tier |
| BR-003 | effective_role = MAX(workspace, project) | Computed server-side on every permission check |
| BR-004 | Admin-only workspace actions | workspace_role check on invite/settings/billing/integrations endpoints |
| BR-005 | Guest: read-only, own projects only | Guest role check suppresses all write operations and cross-project access |
| BR-010 | Workspace delete: Owner only | workspace_role = Owner check on delete endpoint |
| BR-015 | Self-hosted: admin can disable public registration | Instance-level setting in admin panel; not applicable to cloud |

---

### Security & Permissions

#### Role Access to Workspace Settings

| Role | Invite Members | Change Settings | Manage Billing | Delete Workspace | View Member List |
|------|---------------|-----------------|----------------|------------------|------------------|
| Owner | ✅ | ✅ | ✅ | ✅ | ✅ |
| Admin | ✅ | ✅ | ✅ | ❌ | ✅ |
| Member | ❌ | ❌ | ❌ | ❌ | ✅ |
| Guest | ❌ | ❌ | ❌ | ❌ | ❌ |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Settings pages load | < 3 seconds | Per PER-002 frustration threshold |
| Member invite (end-to-end) | < 30 seconds | Per PER-002 frustration threshold |
| Permission change effective delay | < 30 seconds | Per PER-002 expectation |
| Bulk member actions | No page reload required | Per PER-002 requirement |

---

## Feature: Guest Access and Public Project Sharing

> **Purpose**: Allow external reviewers (Guest role) to access specific project issues via a shared link without requiring account creation, while enforcing strict read-only restrictions.

---

### Overview

#### Summary

Guest access is the "share with a stakeholder" use case. Jordan (PER-002) generates a project share link. Casey (PER-003) opens it in a browser without logging in or creating an account. Casey can read issues, issue details, states, assignees, and labels. Casey cannot create, edit, or delete anything.

On cloud instances, public projects are accessible without authentication (BR-015). On self-hosted instances, this depends on the admin's registration/public access configuration. Guests cannot see the workspace, the member list, or any project they are not explicitly added to (BR-005).

#### Key Capabilities

- **No-login access**: Public project links load without auth redirect on cloud instances
- **Read-only enforcement**: All write operations blocked for Guest role (UI and API)
- **Project isolation**: Guests see only their assigned project; workspace context hidden
- **< 5 second load**: Public pages must load within Casey's 5-second frustration threshold

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-GUEST-001 | Guest access via public link (no login required) | P1 |

---

### Functional Requirements

#### FR-GUEST-001: Public Project Access

**Description**: A project marked as public can be accessed via a shareable URL without authentication on cloud instances.

**Processing**:
1. Validate project public_access = true
2. Serve project issue list without requiring session token
3. Apply read-only rendering: hide all edit controls, create buttons, state dropdowns
4. Do not expose workspace member list, other projects, or workspace settings
5. Apply rate limiting to public project endpoints to prevent scraping

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Project is private | Show: "This project is private or the link has been revoked." No content shown. |
| Guest attempts write via API | HTTP 403: "Guest users cannot modify issues." |

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-005 | Guest: read-only, own projects only | All write endpoints check role; Guest returns HTTP 403 |
| BR-015 | Cloud: public registration always open; self-hosted: admin-controlled | Public project access on cloud requires no auth; self-hosted behavior depends on instance setting |

---

### Security & Permissions

#### Role Access to Project Issues (Public View)

| Role | Create Issue | Read Issue | Update Issue | Delete Issue | View Member List |
|------|-------------|------------|--------------|--------------|------------------|
| Owner | ✅ | ✅ | ✅ | ✅ | ✅ |
| Admin | ✅ | ✅ | ✅ | ✅ | ✅ |
| Member | ✅ | ✅ | ✅ | ✅ | ✅ |
| Guest | ❌ | ✅ | ❌ | ❌ | ❌ |
| Unauthenticated (public link) | ❌ | ✅* | ❌ | ❌ | ❌ |

*Public link read access requires project.public_access = true

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Public project page load (cold) | < 5 seconds | Per PER-003 frustration threshold |
| Issue list render | < 5 seconds | Guest has no patience for slow loads |

---

## Feature: View Filters and Persistence

> **Purpose**: Allow users to configure and persist issue list view filters per-user per-project across sessions, without affecting other users' views.

---

### Overview

#### Summary

View filters are personal working contexts. Sam (PER-004) sets Priority = High, State = Backlog every morning to run triage. Alex (PER-001) filters to Assignee = Self in the active cycle. These filters must persist server-side across sessions and browsers and must be invisible to other users (BR-014).

Filters are stored as `user_project_filter` records (user_id + project_id + filter_config JSON). They are loaded before the issue list renders to prevent visual jump. Clearing filters is persistent (the cleared state is also saved, not reverted on next session).

#### Key Capabilities

- **Session persistence**: Filters survive browser close, cache clear, and switching devices
- **User isolation**: Each user's filters are invisible to all other users
- **Immediate application**: Filters apply before issue list renders (no visual jump)
- **Clear state persists**: Clearing filters saves the cleared state; does not revert

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-VIEW-001 | Persist view filters across sessions | P1 |

---

### Functional Requirements

#### FR-VIEW-001: Filter Persistence and View Context Isolation

**Processing**:
1. On filter change, immediately persist to server: PATCH `/api/v1/user-filters/{project_id}/{view_context}` with filter_config JSON
2. On view load, fetch user's saved filters for this project AND this view context before rendering issue list
3. Apply filters to issue query before returning results
4. On "Clear filters", save empty filter_config to server for the current view context only

**View Context Isolation (BR-017)**: Filter state is per-user per-project per-view-context. The following view contexts are independent — a filter applied in one does NOT affect another:
- `main_list` — the main project issues list view
- `module_view` — any module's issue list
- `cycle_view` — any cycle's issue list
- `board_view` — the Kanban/board view

A user who sets Priority = High in `main_list` will not see that filter applied when they switch to a `module_view`. Each view context loads and saves its own filter state independently. **This means a blank main issues list while a module shows issues correctly is a known filter state isolation scenario, not a data bug.** The user has an active filter in `main_list` (possibly filtering to zero results) and no filter in the module view.

**Empty Filter State UI**: When a filtered view returns zero results, the system must render: "No issues match your current filters." with a "Clear filters" button. This is distinct from a loading error (spinner not resolving) and from a genuinely empty project (no issues created). The empty filter state must be distinguishable from both other cases.

**Data Model**:
```
UserProjectFilter:
  user_id: UUID (FK → User)
  project_id: UUID (FK → Project)
  view_context: enum  // main_list | module_view | cycle_view | board_view
  filter_config: JSONB  // {priority: ["High"], state: [...], assignee: [...], ...}
  updated_at: timestamp
  PRIMARY KEY (user_id, project_id, view_context)
```

**Filter Edge Cases — Null/Empty Filter Values**:

Filtering by an empty/null value for a field (e.g., "No Label", "Unassigned") is a valid and distinct filter state. The filter system must treat a null/empty filter value as an affirmative filter criterion — "show me issues where this field is empty" — not as "no filter applied on this field."

Examples:
- Filter: `labels = []` (empty array, meaning "no labels applied") → returns issues where the labels array is empty. This is NOT the same as removing the label filter entirely.
- Filter: `assignee = null` → returns issues with no assignee. This is NOT the same as "show all issues regardless of assignee."

The filter_config JSON schema must distinguish between:
- Key absent: `{}` — no filter applied for this field; all values included
- Key present with empty/null value: `{"labels": []}` — affirmative filter for empty value; only issues with no labels are returned

If a user applies "No Label" filter and zero issues are returned, the system must render the empty filter state UI ("No issues match your current filters.") — this is the correct behavior if no un-labeled issues exist. It is a bug if labeled issues are returned or if un-labeled issues exist but are not returned.

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Filter references a deleted state or label | Filter chip shown with "(deleted)" indicator; issue list renders without that filter applied |
| Filtered view returns zero results | Render empty filter state: "No issues match your current filters." + "Clear filters" button (not a blank page, not a loading error) |
| Filter for "No Label" (empty label array) applied | Return only issues where labels array is empty; this is an affirmative filter, not "no filter" |

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-014 | Filters are per-user per-project; persist across sessions; do not affect other users | UserProjectFilter table with (user_id, project_id) composite PK; server-side storage |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Filter load on view open | < 500ms additional delay | Should be parallelized with issue list query |
| Filter save on change | < 200ms (non-blocking) | Fire-and-forget; user should not wait for save confirmation |

---

## Feature: Label Management

> **Purpose**: Enable teams to organize issues with labels grouped by categories, with enforcement that categories themselves cannot be applied directly to issues.

---

### Overview

#### Summary

Labels in Plane are organized in a two-level hierarchy: LabelCategory (e.g., "Type") contains Labels (e.g., "Bug", "Feature"). Only individual Labels can be applied to issues. LabelCategories are organizational containers — they cannot be tagged directly onto issues (BR-012).

This distinction is critical for data integrity. The API must reject any attempt to set a LabelCategory ID in the issue's labels field, even when bypassing the UI.

#### Key Capabilities

- **Two-level hierarchy**: LabelCategory → Label; only Labels applied to issues
- **Category non-selectability**: UI renders categories as non-interactive headers
- **API enforcement**: LabelCategory IDs rejected in issue labels field with HTTP 422

#### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-ISSUE-005 | Apply labels (not categories) to issues | P2 |

---

### Functional Requirements

#### FR-LABEL-001: Label Application Validation

**Processing**:
1. When updating issue.labels, query each ID to determine if it is a Label or LabelCategory
2. If any ID resolves to a LabelCategory, reject the entire request with HTTP 422
3. In the UI label selector, render LabelCategory records as non-interactive section headers (no checkbox, no hover state)
4. Only Label records within categories have selection checkboxes

**Error Handling**:
| Condition | Response |
|-----------|----------|
| LabelCategory ID in issue.labels | HTTP 422: "Label categories cannot be applied to issues. Use a label ID instead." |

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-012 | LabelCategory cannot be applied to issues | API validates all label IDs; UI renders categories as non-selectable |

---

## Feature: View Layout System

> **Purpose**: Define the supported view layouts, which views each layout applies to, how layout state is persisted, and how layout switching failures must be handled.

---

### Overview

#### Summary

Plane supports multiple view layouts for browsing issues. Each layout presents the same underlying issue data in a different visual structure. Layout selection is per-user per-project-view (not global across the application). The last-used layout is persisted per project view context so users return to their preferred layout on re-open.

Layout switching is a client-side rendering change backed by server-side layout preference persistence. If a layout fails to render (e.g., crashes), the system must degrade gracefully to allow recovery — a failed layout must not trap the user in an unrecoverable blank state.

#### Supported Layouts

| Layout | Description | Project View | All Issues View | Notes |
|--------|-------------|-------------|-----------------|-------|
| List | Issues displayed as rows in a flat or grouped list | Supported | Supported | Default layout for all views |
| Kanban (Board) | Issues displayed as cards in state-based columns | Supported | NOT supported | Columns are defined by project states; multi-project Kanban is not supported because projects may have different state sets |
| Gantt | Issues displayed on a timeline based on due dates | Supported | NOT supported | Requires due_date field; multi-project Gantt is not supported |
| Calendar | Issues displayed on a calendar grid based on due dates | Supported | NOT supported | Requires due_date field; multi-project Calendar is not supported |
| Table (Spreadsheet) | Issues displayed as spreadsheet rows with inline editing | Supported | NOT supported | Table view renders all issue fields as editable columns inline |

**Important**: Kanban, Gantt, Calendar, and Table layouts are project-scoped views only. The "All Issues" cross-project view supports List layout only. Attempting to render a project-scoped layout in the All Issues context is not supported and must not be offered as an option in the All Issues view layout switcher.

#### Key Capabilities

- **Per-user per-project layout preference**: Layout selection is stored per-user per-project-view context; different users can use different layouts on the same project simultaneously
- **State preservation on layout switch**: When switching layouts, the current filter state, grouping, and sorting must be preserved and applied in the new layout
- **Graceful degradation on layout failure**: If a layout fails to render, the user must be able to switch to a different layout without requiring a full page reload
- **Table view inline editing**: Table layout renders issues as spreadsheet rows; cells are individually editable; changes persist identically to editing from the issue detail view
- **Persistent last-used layout**: The layout in use when the user leaves a view must be restored when they return to that view

---

### Functional Requirements

#### FR-LAYOUT-001: Layout Selection and Persistence

**Description**: Users can switch between supported layouts for a project view. The selected layout is persisted server-side and restored on next visit.

**Trigger**: User clicks a layout icon in the view toolbar

**Processing**:
1. User selects a layout from the layout switcher in the view toolbar
2. The new layout renders immediately with the current filter/grouping/sort state preserved
3. PATCH `/api/v1/user-layout-preferences/{project_id}/{view_context}` with `layout: "kanban"` (or other layout name)
4. On next view load, fetch stored layout preference and render in that layout

**Layout State Preservation on Switch**:
- Active filters must carry over to the new layout
- Current grouping selection must carry over where applicable (e.g., group by state carries from List to Kanban)
- Current sort order must carry over where applicable
- Scroll position is NOT preserved across layout switches (this is acceptable)

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Layout preference save fails (server error) | Layout still renders in the selected layout for this session; a background retry saves the preference; no error shown to user |
| Layout not available for this view context (e.g., Kanban in All Issues) | Layout option not rendered in the layout switcher; if accessed via direct URL manipulation, redirect to List layout with no error |

---

#### FR-LAYOUT-002: Layout Failure Recovery

**Description**: If a layout fails to render (JavaScript error, crash, empty view with no issues visible), the user must be able to recover by switching to a different layout without a full page reload.

**Processing**:
1. If a layout's render function throws an uncaught error, catch it at the layout boundary (error boundary component)
2. Render a fallback state: "This layout encountered an error. Switch to a different layout to continue." with layout switcher still functional
3. The layout switcher must remain interactive even when the layout content area is in error state
4. Switching to a different layout from the error state must immediately render the new layout without a page reload
5. The failed layout preference is NOT persisted; on next view load, the system falls back to List layout if the previous preference was the failed layout

**Critical Rule**: A layout switch failure must never leave the user unable to see their issues. The fallback is always List view, which must be the most stable layout and the last resort. If all other layouts fail, List view must render.

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Layout render error | Error boundary shown; layout switcher still interactive; user can switch to List view or another layout |
| Table view crash on Work Items / All Issues context (layout not supported) | Layout option not shown in All Issues; if somehow triggered, fall back to List view silently |

---

#### FR-LAYOUT-003: Table (Spreadsheet) Layout

**Description**: Table view renders issues as rows in a spreadsheet-style grid. Each column corresponds to an issue field. Cells are individually editable inline.

**Trigger**: User selects Table layout from the layout switcher in a project view

**Behavior**:
- Each row is one issue; columns include: title, state, priority, assignee, labels, due date, created date
- Clicking a cell puts it in edit mode; changes are saved on blur or Enter, identical to editing from the issue detail view
- All business rules that apply to issue field editing apply in Table view (BR-008 state machine, BR-012 label category restriction, etc.)
- Column visibility and order are user-configurable and persisted per-user per-project
- Table view is NOT available in the All Issues cross-project view (see layout support table above)

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-014 | Filter state is per-user per-project per-view-context | Filter state persists independently for each layout context |
| BR-017 | Filter scope isolation across view contexts | Switching layouts does not copy filter state from one view context to another |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| Layout switch render time | < 1 second | User should see the new layout begin rendering within 1 second of clicking |
| Table view render (100 issues) | < 3 seconds | Per PER-004 frustration threshold for data-dense views |
| Gantt view render (100+ issues) | < 3 seconds | Per PER-004 explicit frustration threshold |
| Layout preference save | < 200ms (non-blocking) | Fire-and-forget; user should not wait for preference save |

---

## Feature: All Issues (Cross-Project View)

> **Purpose**: Define the "All Issues" view that aggregates issues across all projects in the workspace that the user has access to, and specify its supported layouts and constraints.

---

### Overview

#### Summary

The "All Issues" view (also referred to as the "Work Items" view or "Global All Issues view" in persona documentation) is a cross-project aggregation view. It shows all issues from all projects the current user has access to in a single list. This view is Sam's (PER-004) primary mechanism for checking "what is engineering actually working on" across all projects.

Because this view aggregates issues across project boundaries, it has important constraints:

1. **Layout**: All Issues supports List layout only. Kanban, Gantt, Calendar, and Table layouts are NOT supported in All Issues. The reason is that these layouts depend on project-specific data that does not aggregate cleanly across projects: Kanban columns are defined by project states (and two projects may have different state sets); Gantt and Calendar require consistent date field configurations across projects; Table requires a consistent column definition across projects.

2. **Filtering**: Filters in the All Issues view apply across all visible projects simultaneously. A filter for State = "In Progress" shows issues where any of the user's projects has a state named "In Progress". States with the same name but different IDs across projects are matched by name, not ID.

3. **Grouping**: Issues in All Issues can be grouped by project, by state category (Backlog, In Progress, Done, Cancelled), by priority, or by assignee. Grouping by specific state (state name) is not available because state names differ across projects.

4. **Keyboard shortcut**: The `C` keyboard shortcut in All Issues requires the user to select a project before the issue can be saved (there is no default project in a cross-project view). This is documented in US-ISSUE-001.

#### Key Capabilities

- **Cross-project issue list**: All issues from all accessible projects in one scrollable list
- **List layout only**: No Kanban, Gantt, Calendar, or Table layout in this view
- **Cross-project filters**: Filters apply across all visible projects; state matching by category or name
- **Group by project**: Issues can be grouped by project for a project-by-project breakdown

---

### Functional Requirements

#### FR-ALL-ISSUES-001: All Issues View Rendering

**Description**: Renders all issues across all projects the current user has read access to.

**Processing**:
1. Query all issues where issue.project_id IN (projects the current user has Member or higher access to)
2. Apply user's saved filters for the All Issues view context (stored as view_context = `all_issues` in UserProjectFilter)
3. Apply user's saved grouping and sorting preferences for the All Issues context
4. Render in List layout (the only supported layout for this view)
5. Layout switcher in All Issues must show only "List" as an option; Kanban/Gantt/Calendar/Table are not offered

**Layout Constraint Enforcement**:
- The layout switcher in All Issues renders only the List option
- If a user navigates to All Issues with a URL parameter requesting a non-List layout, redirect to All Issues in List layout silently (no error shown)
- Adding Kanban, Gantt, Calendar, or Table support to All Issues is a future feature that would require: aggregating issues across project boundaries while respecting per-project state configurations, handling cases where two projects have different state sets (the columns in a cross-project Kanban would need to be defined by state category, not state name), and meeting the performance threshold of PER-004 (< 3 seconds for 100+ issues across multiple projects)

**Error Handling**:
| Condition | Response |
|-----------|----------|
| User has access to 0 projects | Render empty state: "You don't have access to any projects yet. Ask your workspace Admin to add you to a project." |
| All accessible projects have 0 issues | Render empty state: "No issues found across your projects." |
| Filtered results return 0 issues | Render filter empty state: "No issues match your current filters." + "Clear filters" button |

---

### Business Rules

| Rule ID | Rule | Implementation |
|---------|------|----------------|
| BR-014 | Filter state is per-user per-view-context | All Issues has its own filter context (`all_issues`); separate from per-project filter contexts |
| BR-017 | Filter scope isolation | All Issues filters do not bleed into project-specific views |
| BR-003 | Permission model | Only issues in projects where effective_role >= Member are included |

---

### Performance Requirements

| Metric | Requirement | Notes |
|--------|-------------|-------|
| All Issues load (100+ issues) | < 3 seconds | Per PER-004 frustration threshold |
| All Issues load (500+ issues) | < 5 seconds | Upper bound for large workspaces |

---

## Related Documents

- [[personas]] - Persona definitions that drive feature requirements
- [[business_rules]] - Rules enforced by these features
- [[user_stories]] - User stories these features implement
- [[workflows]] - End-to-end workflows that span multiple features

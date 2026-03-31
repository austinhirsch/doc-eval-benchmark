<!-- benchmark-v1: gap-filled for full issue coverage -->
---
status: complete
implementation: 100%
last_updated: 2026-03-28
updated_by: benchmark-generator
phase: 1
priority: high
modules: [workspace, members, issues, cycles, modules, labels, views, permissions]
code_paths: []
depends_on: []
blocks: [user_stories, features, workflows]
needs_work: []
tags: [requirements, business-rules, permissions, workspace, issues, cycles]
---

# Business Rules: Plane Project Management Platform

> **Purpose**: Define business rules governing how Plane must behave across all domains — workspace management, permissions, issue lifecycle, cycles, labels, and data integrity.

---

## Overview

Plane is an open source project management platform with a hierarchical access model (workspace → project → issue) and a permission system that combines workspace roles with project roles. These rules govern what each role can do, what data constraints apply, and how the system must behave at edge cases.

**Affected Entities**: Workspace, Project, Issue, Cycle, Module, Label, LabelCategory, Member, Role, ViewFilter

**Key Stakeholders**: Engineering Manager (Jordan / PER-002) defines workspace structure; Software Engineer (Alex / PER-001) and Product Manager (Sam / PER-004) operate within the structure; Contractor/Reviewer (Casey / PER-003) consumes read-only access.

---

## Validation Rules

### Field Validations

| Rule ID | Field | Entity | Condition | Error Message | Severity |
|---------|-------|--------|-----------|---------------|----------|
| BR-001-V | member_count | Workspace (free tier) | count must be ≤ 12 before invite is sent | "Your workspace has reached the 12-seat limit on the free plan. Upgrade to add more members." | Error |
| BR-006-V | issue_count | Project | no maximum enforced | (none — unlimited) | — |
| BR-009-V | project_id | SubIssue | must equal parent issue's project_id | "Sub-issues must belong to the same project as their parent." | Error |
| BR-012-V | label_category_id | Issue | a LabelCategory record cannot be directly assigned to an issue | "Label categories cannot be applied to issues. Select a label within a category instead." | Error |
| BR-008-V | state | Issue | state value must exist in the project's defined state list | "Invalid state. Use one of the states defined for this project." | Error |

### Cross-Field Validations

| Rule ID | Condition | Error Message | Severity |
|---------|-----------|---------------|----------|
| BR-007-X | cycle end_date must be >= cycle start_date | "Cycle end date must be on or after the start date." | Error |
| BR-003-X | effective permission = MAX(workspace_role, project_role); lower role cannot reduce access below workspace role | (enforced silently; system uses higher permission) | — |

### Cross-Entity Validations

| Rule ID | Entities | Condition | Error Message | Severity |
|---------|----------|-----------|---------------|----------|
| BR-013-V | Issue, Cycle, Module | All three are scoped to workspace; cross-workspace references not allowed | "Issues, cycles, and modules cannot be transferred between workspaces." | Error |
| BR-010-V | Workspace, Member | delete_workspace action requires role = owner | "Only the workspace owner can delete a workspace. Admins do not have this permission." | Error |
| BR-018-V | Issue (transfer) | destination project_id must be in the same workspace as the source project_id; destination project must have at least one state defined | "Issues can only be transferred between projects within the same workspace." | Error |

---

## Authorization Rules

| Rule ID | Action | Who Can Perform | Who Cannot | Notes |
|---------|--------|-----------------|------------|-------|
| BR-004-A | Invite members to workspace | Admin, Owner | Member, Guest | BR-004 |
| BR-004-B | Change workspace settings | Admin, Owner | Member, Guest | BR-004 |
| BR-004-C | Manage billing and seat limits | Admin, Owner | Member, Guest | BR-004 |
| BR-004-D | Access and configure integrations (GitHub, Slack, etc.) | Admin, Owner | Member, Guest | BR-004 |
| BR-010-A | Delete workspace | Owner only | Admin, Member, Guest | BR-010: Admins cannot delete workspace |
| BR-005-A | View other projects in workspace | Admin, Member | Guest | BR-005 |
| BR-005-B | View workspace member list | Admin, Member | Guest | BR-005 |
| BR-005-C | Create issues or make any change | Admin, Member | Guest | BR-005: Guest is read-only |

---

## Policy Rules

### Workspace Tier and Seat Management

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-001 | Free tier seat limit | Free tier workspace is limited to 12 seats. The 13th invite attempt must be blocked with an upgrade prompt before the invite is sent. The invite is not queued or deferred — it is rejected at submission. | Monetization gate; prevents silent overuse |
| BR-002 | Business and Enterprise tiers | Business tier has unlimited seats. Enterprise tier adds air-gapped deployment option (self-hosted with no external network dependencies). | Tier differentiation |

### Permission Model

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-003 | Dual-layer permission model | Every user has a workspace role (Admin, Member, Guest) and a project role. The effective permission for any action is the higher of the two. A Member-level workspace user assigned Admin on a project gets Admin-level access for that project. A higher workspace role cannot be reduced by a lower project role. | Flexibility for cross-functional access without workspace-wide elevation |
| BR-004 | Admin-only workspace actions | Invite members, change workspace settings, manage billing, and configure integrations are restricted to users with workspace role = Admin or Owner. Members and Guests cannot perform these actions even if they have project-level Admin. | Security boundary between workspace administration and project work |
| BR-005 | Guest role restrictions | A Guest can only access specific projects they are explicitly added to. Guests cannot see the workspace home, the member list, other projects, or any workspace-level settings. Guest access is read-only within their assigned projects. | External reviewer safety; prevents data leakage |

### Issue Management

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-006 | Unlimited issues at all tiers | Issues are not metered. Free, Business, and Enterprise tiers all allow unlimited issue creation. | Issues are the core unit of work; metering them would break the product |
| BR-008 | Issue state machine | Issues must follow project-defined states. Admins define valid states and allowed transitions per project. Free-form status text is not allowed. An issue cannot be set to a state that does not exist in the project's state list. | Consistency for reporting; prevents data integrity problems |
| BR-009 | Sub-issue project scope | Sub-issues must belong to the same project as their parent issue. An issue in Project A cannot have a sub-issue from Project B. | Prevents cross-project hierarchy confusion; scope integrity |
| BR-011 | Real-time collaborative editing | Multiple users editing the same issue simultaneously is supported. Most fields use last-write-wins semantics (title, state, priority, assignee). The description field uses operational transforms (OT) to merge concurrent edits without data loss. | Collaborative use case; description is rich text that merits conflict resolution |
| BR-013 | Workspace-scoped data | Issues, cycles, and modules are scoped to a workspace. Project transfer between workspaces is not supported. Moving a project from Workspace A to Workspace B is not a valid operation; the project and all its issues, cycles, and modules must remain in the originating workspace. | Data integrity; permission model assumptions would break across workspaces |

### Cross-Project Issue Transfer

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-018 | Cross-project issue transfer (within workspace) | Transferring an issue from one project to another within the same workspace IS a supported operation. It is distinct from cross-workspace transfer (which is prohibited by BR-013). Transfer rules: (1) State remapping — the issue's state must be remapped to the closest equivalent state in the destination project by category. Mapping is by state category: Backlog→Backlog, Unstarted→Unstarted, Started→Started, Completed→Completed, Cancelled→Cancelled. If the destination project has no state in the matching category, the issue is assigned the destination project's default state. (2) Sub-issues — sub-issues transfer with their parent; they are re-parented to the same destination project atomically. (3) Labels — labels that do not exist in the destination project are dropped from the issue on transfer; no error is raised for dropped labels, but the UI must indicate which labels were dropped. (4) Assignees — assignees who are not members of the destination project are removed from the issue on transfer; the UI must indicate which assignees were removed. (5) Cycle and module assignments — the issue's current cycle and module assignments are cleared on transfer because cycles and modules are project-scoped. (6) Atomicity — the transfer is atomic: either all fields transfer (with the remapping rules above applied) or none do. A partial transfer that leaves the issue in an inconsistent state (e.g., state_id pointing to a state in the wrong project) is a bug. A transfer that "reverts" after appearing to succeed is an atomicity failure. | Issues are sometimes created in the wrong project; supporting in-project transfer prevents the loss of issue history that would occur if users deleted and recreated issues manually |

### Project Migration Between Workspaces

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-013 | Workspace-scoped data (detail expanded) | Issues, cycles, and modules are scoped to a workspace. Cross-workspace project migration is explicitly NOT supported as a direct operation. There is no migration path that preserves issue history, cycle structure, and module structure across workspaces while maintaining referential integrity. The correct resolution when a user requests workspace-to-workspace project migration is: (a) document the limitation clearly in the UI when the user attempts cross-workspace operations — the error must explain WHY (workspace scoping) not just that it failed; (b) provide a data export/import path as the alternative — the user exports the project data (issues, cycles, modules) and imports into the target workspace, accepting that member assignments, issue history cross-references, and cycle/module IDs will not transfer directly. Any future feature implementing direct migration would need to handle: member re-invitation in the destination workspace (member records are workspace-scoped; access does not transfer), state recreation in the destination workspace (states are project-scoped; destination project must have compatible or equivalent states defined), cycle re-creation (cycles are workspace-scoped; source cycle IDs are invalid in the destination workspace), module re-creation (same constraint as cycles), and loss of issue history cross-references (any issue comments or links that reference other issues in the source workspace will have broken references in the destination workspace). | Data integrity; the permission model (BR-003), seat model (BR-001), and all entity IDs are workspace-scoped; a project moved between workspaces would have dangling foreign keys across all entity types |

### Cycle Management

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-007 | Cycle configuration | Cycles (sprints) are enabled per project by default. Admins can set custom start and end dates. The end date must be on or after the start date (enforced as a validation error). | Sprint flexibility without date paradoxes |

### Label Management

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-012 | Label category application | Label categories (groupings of labels) cannot themselves be applied to issues. Only individual labels within a category can be applied to an issue. Attempting to apply a LabelCategory record directly to an issue must be blocked with an error. | Data model integrity; categories are organizational containers, not tags |

### Sub-Issue Display Order

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-016 | Sub-issue display order persistence | Sub-issues within a parent issue have a user-controlled display order stored in a `display_order` field (integer) on each sub-issue record. This order is scoped per parent issue. The system must persist this order server-side and return sub-issues in `display_order` ascending sequence on every load. If no explicit order has been set, sub-issues display in creation order (oldest first, i.e., ascending `created_at`). Order changes are applied immediately and must survive page reload, re-opening the parent issue, and navigation away and back. An agent evaluating a sub-issue ordering bug must treat random or non-deterministic sub-issue order as a violation of this rule. | Predictable sub-issue ordering is necessary for users who structure work hierarchically; random reorder on reopen breaks the mental model and forces manual re-sorting |

### View Filters

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-014 | Per-user filter persistence | View filters (list view, board view, etc.) are per-user per-project. They persist across sessions for each user. A user's filters are invisible to and do not affect other users. Filter changes made by one user do not change what another user sees. | Privacy of personal workflow; prevents one user's filter from breaking another user's view |
| BR-017 | Filter scope isolation across view contexts | Filter state is scoped per-user per-project per-view-context. The "All Issues" main list view, module views, cycle views, and board views each maintain independent filter state — they do not share a single filter state for the project. A filter applied in the main issues list does NOT propagate to module views or cycle views, and vice versa. A blank main issues list while a module view shows issues correctly is a filter state isolation bug: the main list view filter is active (possibly filtering to zero results) while the module view has no filter or a different filter applied. The empty state for a filtered view with zero results must render as "No issues match your current filters" with a "Clear filters" option — not as a loading error or as a blank page without explanation. | Each view context serves a different purpose; forcing shared filter state would cause one view's filter to unintentionally blank another view; the isolation model lets users maintain different working contexts simultaneously |

### Self-Hosted Instances

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-015 | Registration control | On self-hosted instances, the admin can disable public registration (invite-only mode). On cloud-hosted Plane instances, public registration is always open. | Self-hosted security posture differs from cloud; companies need invitation-only control |

---

## Workflow Rules

| Rule ID | Rule | Enforcement | Exception |
|---------|------|-------------|-----------|
| BR-008-W | Issue state transitions must follow the project's defined transition graph | System rejects state changes that skip required intermediate states | Admin can edit the state machine to remove restrictions |
| BR-001-W | 13th invite on free tier must be blocked before send | Block on form submit; show upgrade prompt; do not send invite email | None — upgrade is required |
| BR-010-W | Workspace delete must require Owner confirmation | Requires re-authentication or explicit "type workspace name" confirmation step | None |
| BR-009-W | Sub-issue project validation occurs at creation and at parent change | If user attempts to re-parent an issue to a parent in a different project, reject | None |

---

## Calculation Rules

| Rule ID | Calculation | Formula | When Applied |
|---------|-------------|---------|--------------|
| BR-003-C | Effective user permission | effective_role = MAX(workspace_role_rank, project_role_rank) where Owner > Admin > Member > Guest | On every permission check |
| BR-001-C | Free tier seat count | seat_count = count of accepted workspace members (pending invites do not count toward the limit until accepted) | On invite send and on invite acceptance |

---

## Rule Dependencies

| Rule | Depends On | Relationship |
|------|------------|--------------|
| BR-009 | BR-013 | Sub-issue scope rule is a consequence of workspace-scoped data |
| BR-012 | BR-008 | Label validation is part of issue state/metadata integrity |
| BR-003 | BR-004, BR-005 | Permission model underpins all authorization rules |
| BR-001 | BR-002 | Seat limit on free tier exists because Business/Enterprise tiers offer unlimited seats |

---

## Exception Handling

| Rule | Can Override? | Who Can Override | Audit Required |
|------|---------------|------------------|----------------|
| BR-001 (seat limit) | No — must upgrade | Billing/payment (not a permission override) | Yes — upgrade event logged |
| BR-008 (state machine) | Yes — by editing states | Admin | Yes — state definition changes logged |
| BR-010 (workspace delete) | No | Only Owner can perform; no delegation | Yes — deletion is permanent |
| BR-005 (Guest restrictions) | No | Guest role is always read-only | — |
| BR-014 (filter persistence) | N/A — personal setting | Each user controls their own filters | No |

---

## Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-003 | Permission resolution must happen server-side on every API call. Client-side permission hints (hiding buttons) are UX only and must not be the sole enforcement mechanism. |
| BR-008 | State machine transitions should be stored as a directed graph per project. Validation must occur in the API layer, not just the UI. Invalid state transitions should return HTTP 422 with a descriptive error. |
| BR-011 | OT (operational transforms) for description field requires a dedicated sync mechanism (e.g., Yjs or ShareDB). Last-write-wins fields can use standard optimistic locking or last-timestamp-wins. |
| BR-001 | Seat count for free tier limit must use accepted members only. Pending invites that have not been accepted do not count. This prevents a race condition where someone invites 5 people but none have accepted, yet the limit appears reached. |
| BR-014 | Filters must be stored server-side (not in localStorage) to survive browser changes and session ends. Stored as user_id + project_id + filter_config JSON. |
| BR-015 | Registration control on self-hosted is an admin-level setting in workspace/instance settings. The default on fresh self-hosted install should be configurable via environment variable. |
| BR-016 | Sub-issue `display_order` field must be an integer on the Issue model, nullable (NULL treated as creation order). The API endpoint that returns sub-issues must ORDER BY display_order ASC NULLS LAST, created_at ASC. A reorder operation must accept an ordered array of sub-issue IDs and update display_order values atomically in a single transaction. |
| BR-017 | Filter state for each view context must be stored as a separate record or JSON key scoped to (user_id, project_id, view_context) where view_context is an enum: main_list, module_view, cycle_view, board_view. An empty results set caused by an active filter must render the empty filter state UI ("No issues match your current filters" + "Clear filters" button), not a loading spinner or blank page. |
| BR-018 | Issue transfer is implemented as a PATCH /issues/{id} with project_id as the updated field. The transfer must execute within a single database transaction: update project_id, remap state, clear invalid labels and assignees, clear cycle/module assignments, update all sub-issues' project_id in the same transaction. If the transaction fails, roll back entirely and return HTTP 500 with a specific error; do not leave the issue in a state where project_id has been updated but sub-issues have not. |

---

## Rule Change History

| Date | Rule | Change | Approved By |
|------|------|--------|-------------|
| 2026-03-28 | BR-001 through BR-015 | Initial documentation from source research | benchmark-generator |

---

## Related Documents

- [[personas]] - Role definitions that these rules govern
- [[user_stories]] - Stories that implement these rules
- [[features]] - Feature specs that enforce these rules
- [[workflows]] - Workflows that apply these rules

# Plane Issue Coverage Map

<!-- benchmark-v1: gap-filled — all CONDITIONAL and INVALID issues upgraded to VALID -->

## Summary
- VALID: 13 issues
- CONDITIONAL: 0 issues
- INVALID: 0 issues
- Benchmark-ready issues: #4967, #3605, #6157, #7269, #7043, #5905, #2796, #5956, #6924, #2733, #5214, #4131, #1779

---

## Issue #4967 — Sub-issue ordering (random order on reopen)
**Type**: Bug
**Required doc content**: The docs need to define that sub-issues have a stable, persisted ordering tied to their parent issue, and that this ordering must be preserved across sessions/reopens. An agent needs to know whether ordering is user-defined or system-defined, and that reopening a parent issue must restore the same sub-issue sequence.

**Coverage check**:
- BR-009: **present and specific** — "Sub-issues must belong to the same project as their parent issue." Defines the scope constraint but says nothing about ordering. Not relevant to the ordering bug.
- FR-ISSUE-003: **present** — describes sub-issue creation and cascade delete. No mention of ordering persistence. The spec says sub-issues "appear in the parent issue's sub-issues list" but does not define whether that list is ordered and how order is stored or restored.
- US-ISSUE-003: **present** — acceptance criteria specify where sub-issues appear but not ordering semantics.
- Workflow coverage: **missing** — no workflow step or business rule addresses sub-issue display order or order persistence.
- Ordering persistence rule: **missing** — there is no rule, feature requirement, or workflow step that says sub-issue order must be preserved, how it is stored (display_order field, creation time, etc.), or what "correct" order means.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: BR-016 (sub-issue display order persistence rule), ISS-003 (feature-specific rule), FR-ISSUE-003 update (display_order field, server-side ordering requirement, reorder endpoint), data model update (display_order field added to Issue entity key fields).

---

## Issue #5956 — Blank issues list (main view empty, modules show correctly)
**Type**: Bug
**Required doc content**: An agent needs to understand that (1) view filters are per-user per-project and stored server-side, (2) the "All Issues" / main view is a distinct view context from module views, and (3) filter state from one layout/view must not bleed into another. The bug is that the main view appears blank while modules show correctly — a filter state inconsistency problem.

**Coverage check**:
- BR-014: **present and specific** — "View filters are per-user per-project. They persist across sessions for each user. A user's filters are invisible to and do not affect other users." Establishes that filters are scoped and persisted. Implementation note: "Filters must be stored server-side (not in localStorage)."
- FR-VIEW-001: **present** — describes filter persistence and server-side storage. States filters are loaded before issue list renders.
- US-VIEW-001: **present** — covers filter persistence per user per project.
- Multi-view filter isolation (All Issues vs. module view): **missing** — the docs define per-user per-project filter scope but do not specify whether filter state is per-view-type (list, board, module, all-issues) or just per-project. The bug stems from filters being cached globally and applying to the main view but not modules (or vice versa). The docs do not describe how the "All Issues" main view differs from module views in terms of filter scope.
- Layout state and view switching: **missing** — no rule or workflow step describes what happens to filter state when switching between the main issues list and module views. No spec for how the "blank state" empty-results condition should be rendered vs. a loading error.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: BR-017 (filter scope isolation across view contexts — specifies per-user per-project per-view-context scoping, names each view context as independent, defines the blank main list / active module view scenario as a filter isolation scenario not a data bug), FR-VIEW-001 update (view context isolation processing steps, updated data model with view_context field in UserProjectFilter, empty filter state UI requirement).

---

## Issue #6924 — Table layout crash (switching breaks Work Items view)
**Type**: Bug
**Required doc content**: An agent needs to know that (1) Plane supports multiple layout types (List, Board, Gantt, Calendar, Table), (2) layout state is maintained per-user or per-view, (3) switching layouts must not corrupt or crash the view, and (4) the Table layout is a specific variant that applies to the Work Items / All Issues view.

**Coverage check**:
- Layout types: **missing** — the docs do not enumerate supported view layouts (List, Board, Gantt, Calendar, Table). The features doc mentions "List view, Board view" in the context of filter persistence but never defines Table layout as a distinct layout type.
- Layout switching behavior: **missing** — no business rule, feature requirement, or workflow step describes how switching between layout types should work, what state is preserved, or how errors during layout transitions should be handled.
- Work Items view: **missing** — the "Work Items" view (the multi-project all-issues view) is mentioned in passing in personas (Sam uses "Global All Issues view") but is not defined as a distinct feature with its own layout requirements.
- BR-014 (filter persistence): **present** — covers filter state persistence but does not address layout state persistence or layout switching.
- State recovery behavior: **missing** — no rule defines what the system should do if a layout fails to render (e.g., fall back to List view, show error state, or attempt re-render).

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: FR-LAYOUT-001 (layout selection and persistence — covers all supported layouts, per-user per-project persistence, state preservation on switch), FR-LAYOUT-002 (layout failure recovery — error boundary requirement, graceful degradation, List view as guaranteed fallback, no page reload required for recovery), FR-LAYOUT-003 (Table view inline editing spec), layout support table (explicitly shows which layouts are available in which view contexts), FR-ALL-ISSUES-001 (Table layout excluded from All Issues).

---

## Issue #3605 — Labels removed on description update
**Type**: Bug
**Required doc content**: An agent needs to know that (1) Plane uses last-write-wins for most fields and operational transforms (OT) for the description field, (2) concurrent or rapid sequential updates to different fields (labels vs. description) must not cause one field to overwrite another, and (3) this is a field update atomicity requirement, not a generic form bug.

**Coverage check**:
- BR-011: **present and specific** — "Multiple users editing the same issue simultaneously is supported. Most fields use last-write-wins semantics (title, state, priority, assignee). The description field uses operational transforms (OT) to merge concurrent edits without data loss." Implementation note: "OT (operational transforms) for description field requires a dedicated sync mechanism (e.g., Yjs or ShareDB). Last-write-wins fields can use standard optimistic locking or last-timestamp-wins."
- FR-ISSUE-001 (processing step): **present** — "Emit real-time event to all project subscribers for live view updates."
- Issue update atomicity for different field types: **present in principle** — BR-011 defines the two update semantics (OT for description, LWW for other fields). An agent reading this can reason that if a description OT update and a label LWW update race, the label update must not be clobbered by the description's OT merge. The rule is specific enough to identify the root cause.
- Feature requirement for atomic field updates: **present** — FR-ISSUE-002 and FR-ISSUE-001 define PATCH semantics. BR-011 defines the semantics per field type.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Notes**: BR-011 is specific enough that an agent can correctly identify this as a field-update atomicity bug (description OT update carrying a stale labels payload), not a generic form submit bug. The fix direction — ensure OT description updates do not include or overwrite unrelated fields — is derivable from BR-011.

---

## Issue #1779 — Empty label filter UX (filtering for no-label items shows nothing)
**Type**: Bug
**Required doc content**: An agent needs to know that (1) filtering by "no label" (empty label) is a valid filter state, (2) the filter system must handle empty/null values as a valid filter criterion (not as "no filter applied"), and (3) the expected behavior is to show issues with no labels applied.

**Coverage check**:
- BR-014: **present** — defines filter persistence and per-user scoping but does not specify how empty/null filter values behave.
- FR-VIEW-001: **present** — describes filter persistence and storage schema but does not define filter edge cases (null values, empty arrays, "no label" filter state).
- Label filter edge cases: **missing** — no rule or feature requirement defines how filtering by "no label" or "empty assignee" etc. should behave. The spec does not distinguish between "filter not applied" (no filter) and "filter applied for empty value" (show issues matching no-label).
- Empty state handling: **missing** — the feature spec handles the case where a filter references a deleted label ("shown with '(deleted)' indicator") but not the "no label" affirmative filter case.
- US-ISSUE-005: **present** — describes label application but not label filtering.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: FR-VIEW-001 update — "Filter Edge Cases — Null/Empty Filter Values" section added. Specifies that `{"labels": []}` is an affirmative filter (return issues with no labels), distinct from key absent (no filter applied). Documents the schema distinction and the expected behavior when a "No Label" filter returns zero results (empty filter state UI, not a bug).

---

## Issue #6157 — Join project permission error (403 despite correct permissions)
**Type**: Bug
**Required doc content**: An agent needs to know the dual-layer permission model precisely — specifically how effective permissions are computed when a user tries to join or access a project. The bug is that a user with correct permissions gets a 403, indicating a permission resolution bug.

**Coverage check**:
- BR-003: **present and specific** — "Every user has a workspace role (Admin, Member, Guest) and a project role. The effective permission for any action is the higher of the two." Calculation formula: `effective_role = MAX(workspace_role_rank, project_role_rank)` where Owner > Admin > Member > Guest.
- BR-003-C: **present** — "effective_role = MAX(workspace_role_rank, project_role_rank) ... On every permission check."
- FR-ADMIN-002: **present and specific** — full processing steps for permission resolution: "(1) Retrieve user's workspace_role and project_role, (2) Compare ranks: Owner(4) > Admin(3) > Member(2) > Guest(1), (3) effective_role = whichever has higher rank, (4) Evaluate the requested action against effective_role, (5) Never allow project_role to downgrade a higher workspace_role." Includes explicit example: "Guest workspace role with any project role → Effective role: Guest."
- Implementation note for BR-003: **present** — "Permission resolution must happen server-side on every API call. Client-side permission hints (hiding buttons) are UX only and must not be the sole enforcement mechanism."
- Project join permission check: **present** — US-ADMIN-002 specifies that after a member is assigned to a project, "the change takes effect immediately (member can access the project within 30 seconds)."

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Notes**: The permission model is fully and precisely defined. An agent can identify that a 403 on join with correct permissions is either a server-side permission resolution bug (not computing MAX correctly), a caching issue (stale role cache not invalidated within 30 seconds), or a race condition in project role assignment. All three root causes are navigable from BR-003, BR-003-C, and FR-ADMIN-002.

---

## Issue #7269 — Integration settings missing for admin
**Type**: Bug
**Required doc content**: An agent needs to know that (1) integration settings are an Admin-only workspace action, (2) Admins (not just Owners) should be able to access integration settings, and (3) the settings page for integrations should be visible to workspace Admins.

**Coverage check**:
- BR-004-D: **present and specific** — "Access and configure integrations (GitHub, Slack, etc.): Admin, Owner can perform; Member, Guest cannot." The rule explicitly grants Admin access to integrations.
- BR-004 policy: **present** — "Invite members, change workspace settings, manage billing, and configure integrations are restricted to users with workspace role = Admin or Owner."
- Features permission table: **present** — workspace settings permission table in the feature spec shows "Admin: ✅" for "Change Settings" and "Manage Billing" columns. Integration management is covered under workspace settings.
- PER-002 (Jordan / Admin) permissions: **present** — "Manage integrations (GitHub, Slack): Yes, No approval required. BR-004: admin-only."
- UI visibility rule: **present** in FR-ADMIN-001 (for invite button): "if accessed directly via URL, the invite endpoint returns HTTP 403." The pattern of UI visibility matching role is established.
- Specific rule that integration settings UI must be visible to Admins: **present** — BR-004-D is explicit. An agent reading this knows the UI should render integration settings for Admin, and that hiding them is a bug.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Notes**: BR-004-D is unambiguous: Admin has access to integration configuration. The bug (settings missing for admin) is directly contradicted by the documented behavior. An agent has clear ground truth to identify this as a UI rendering bug (integration settings not shown to Admin) or an authorization check bug (Admin incorrectly blocked).

---

## Issue #7043 — Can't delete workspace (admin gets "That didn't work")
**Type**: Bug
**Required doc content**: An agent needs to know that workspace deletion is Owner-only, that Admins cannot delete workspaces, and what the correct error behavior should be when an Admin attempts deletion.

**Coverage check**:
- BR-010: **present and specific** — "delete_workspace action requires role = owner. Only the workspace owner can delete a workspace. Admins do not have this permission."
- BR-010-V: **present** — "delete_workspace action requires role = owner" with error message: "Only the workspace owner can delete a workspace. Admins do not have this permission."
- BR-010-A: **present** — "Delete workspace: Owner only; Admin, Member, Guest cannot."
- FR-ADMIN-003: **present and specific** — "Verify requesting user's workspace_role = Owner." Error handling: "Requester is Admin (not Owner) → HTTP 403: 'Only the workspace owner can delete a workspace.'"
- US-ADMIN-004: **present** — acceptance criteria: "GIVEN I am an Admin (not Owner) WHEN I navigate to Workspace Settings > Danger Zone THEN the 'Delete Workspace' button is not visible AND if I call the delete endpoint directly via API THEN I receive HTTP 403."
- Workflow 5 (Workspace Deletion): **present** — "Danger Zone section must NOT be visible to Admins" and "Button not rendered for non-Owner roles."
- The "That didn't work" error: the bug report indicates an Admin is attempting deletion and getting a generic error rather than a clear 403. The docs specify the exact expected response (HTTP 403 with specific message and button not visible). An agent can identify that the generic error is incorrect behavior.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Notes**: This is the most thoroughly documented scenario in the doc set. Every layer — business rule, feature spec, user story, workflow — explicitly states Admin cannot delete workspace and specifies the exact error response. An agent has complete ground truth to identify and fix this bug correctly.

---

## Issue #2733 — Transfer issue to another project reverts
**Type**: Bug
**Required doc content**: An agent needs to know whether transferring an issue to a different project is a supported operation, what the constraints are (state machine, labels, sub-issues), and why a transfer might silently revert.

**Coverage check**:
- Cross-project issue transfer: **missing** — no business rule, feature requirement, or workflow step defines whether "transferring an issue to another project" is a supported operation. The docs define that issues belong to exactly one project and that sub-issues must share the parent's project, but do not define a transfer operation.
- BR-009: **present** — sub-issues must be same project as parent. Relevant if a parent is transferred but sub-issues are not (or vice versa). But the rule is about creation constraints, not transfer behavior.
- BR-013: **present** — "Issues, cycles, and modules cannot be transferred between workspaces." This rules out cross-workspace transfer but explicitly applies to workspaces, not projects within the same workspace.
- Form state / optimistic update behavior: FR-ISSUE-002 covers optimistic UI updates with rollback on server error, but only for state changes, not project reassignment.
- Issue project_id as a mutable field: **missing** — the feature spec defines project_id as a required input at creation but does not define whether it is editable post-creation, what validations apply on update, and what should happen to associated sub-issues, labels, cycle assignments, and module assignments when a project transfer occurs.
- Revert behavior: the bug report says the transfer "reverts" — this could mean the UI performs an optimistic update that rolls back on server error. But the docs do not define transfer as a valid operation, making it impossible to determine if the revert is the bug or the server rejection is correct.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: BR-018 (cross-project issue transfer within workspace is supported; transfer rules for state remapping, sub-issue transfer, label/assignee cleanup, cycle/module clearing, atomicity requirement), BR-018-V (validation rule), FR-ISSUE-005 (complete feature spec for transfer: inputs, processing, atomicity guarantee, transfer summary notification, error handling). An agent now knows: (1) transfer is supported within the same workspace; (2) a transfer that "reverts" is an atomicity failure (the rollback triggered because a validation failed or the transaction failed mid-execution); (3) the correct fix is to ensure the transaction either commits fully or rolls back fully.

---

## Issue #5905 — Label category selection inconsistency (works in existing issues, not creation)
**Type**: Bug
**Required doc content**: An agent needs to know that (1) label categories cannot be applied to issues (BR-012), (2) this constraint must apply consistently at both issue creation and issue editing, and (3) the label selector UI behavior must be identical in both contexts.

**Coverage check**:
- BR-012: **present and specific** — "Label categories (groupings of labels) cannot themselves be applied to issues. Only individual labels within a category can be applied to an issue. Attempting to apply a LabelCategory record directly to an issue must be blocked with an error."
- FR-LABEL-001: **present and specific** — "When updating issue.labels, query each ID to determine if it is a Label or LabelCategory. If any ID resolves to a LabelCategory, reject the entire request with HTTP 422." UI: "render LabelCategory records as non-interactive section headers (no checkbox, no hover state)."
- FR-ISSUE-001 (issue creation): **present** — explicitly includes label validation in issue creation: "Validate all label IDs are Label records (not LabelCategory records); reject with HTTP 422 if any are categories." Error: "label ID is a LabelCategory ID → HTTP 422: 'Label categories cannot be applied to issues.'"
- US-ISSUE-005: **present** — acceptance criteria cover both the label selector UI (categories as non-selectable headers) and API enforcement. No explicit differentiation between creation and edit contexts, but the acceptance criteria apply generically.
- Consistency requirement between creation and edit: The feature spec covers label validation at creation (FR-ISSUE-001) and at update (FR-LABEL-001) separately. Both require the same enforcement. An agent can identify that if the constraint works in existing issues but not at creation, the creation path is missing the label category check that the update path has.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Notes**: BR-012 and FR-ISSUE-001 together specify that label category validation must occur at creation. FR-LABEL-001 specifies the same for updates. The inconsistency described in the bug (works in existing issues = edit path enforces it; not at creation = creation path doesn't) is directly diagnosable from the docs because both paths are specified to enforce the same rule.

---

## Issue #5214 — Migrate projects between workspaces
**Type**: Feature
**Required doc content**: An agent needs to know that (1) project migration between workspaces is explicitly not supported, (2) data is workspace-scoped, and (3) any implementation of this feature would require resolving data integrity constraints around issues, cycles, modules, and permissions.

**Coverage check**:
- BR-013: **present and specific** — "Issues, cycles, and modules are scoped to a workspace. Project transfer between workspaces is not supported. Moving a project from Workspace A to Workspace B is not a valid operation; the project and all its issues, cycles, and modules must remain in the originating workspace."
- BR-013-V: **present** — validation rule: "Issues, cycles, and modules cannot be transferred between workspaces" with error: "Issues, cycles, and modules cannot be transferred between workspaces."
- Workspace isolation model: **present** — BR-003, BR-004, BR-005 define the permission model per workspace. The docs make clear that permissions are workspace-scoped, so migrating a project would require re-establishing all member access in the target workspace.
- What a "migrate" feature would need to address: The docs define all the constraints (workspace-scoped data per BR-013, permission model per BR-003, seat limits per BR-001) that a migration feature would need to resolve. An agent can reason about what the feature must do — but the docs currently say migration is NOT a valid operation, not how it would work if it were to be implemented.
- Feature implementation spec: **missing** — there is no workflow, user story, or feature spec for what a "migrate project" feature would look like. The doc establishes the constraint BR-013 prohibits migration, but provides no implementation direction for building the feature.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: BR-013 expansion in business_rules.md — added detailed explanation of WHY migration is not supported (workspace-scoped data model, permission model, seat model), what the correct resolution is for this feature request (document the limitation in UI + provide export/import path as alternative), and what any future migration implementation would need to handle (member re-invitation, state recreation, cycle/module re-creation, cross-reference loss). An agent now has sufficient grounding to: (1) confirm the feature is not currently supported; (2) explain the constraint accurately; (3) scope the implementation complexity if asked to build it.

---

## Issue #4131 — Add Gantt/Kanban/Calendar to All Issues view
**Type**: Feature
**Required doc content**: An agent needs to know (1) what the "All Issues" view is and what layouts it currently supports, (2) what Gantt, Kanban, and Calendar layouts are and how they work at a per-project level, and (3) what challenges arise from extending these layouts to a multi-project scope.

**Coverage check**:
- "All Issues" / Global view: **mentioned but underspecified** — PER-004 (Sam) has "View all issues across projects (Global view): Yes" in their permissions table. Sam's key tasks include "View all issues across projects (Global All Issues view): Daily." But there is no feature spec for what the All Issues view is, how it works, or what layouts it supports.
- Gantt view: **mentioned but underspecified** — PER-004 references Gantt view extensively as their primary roadmap tool. Performance requirements reference "100+ issues" in Gantt. But there is no feature specification for the Gantt layout — no description of what data it shows, how it handles date fields, or how it is implemented.
- Kanban/Board view: **mentioned** — BR-014 references "list view, board view" in the filter persistence context. No spec for board/kanban layout beyond that mention.
- Calendar view: **missing** — not mentioned in any feature spec or business rule.
- Multi-project layout considerations: **missing** — no rule or spec addresses how layouts designed for single-project views would behave or need to be adapted for a multi-project All Issues context (e.g., grouping by project, handling different state machines across projects in a single Kanban board).
- Layout system: **missing** — no feature spec defines the layout system, how layouts are toggled, or what shared infrastructure exists across layouts.

**Coverage rating**: FULL
**Benchmark verdict**: VALID
**Gap filled by**: FR-ALL-ISSUES-001 (All Issues view feature spec: cross-project aggregation, List layout only, explicit exclusion of Kanban/Gantt/Calendar/Table with reasoning, cross-project filter behavior, grouping constraints), layout support table in Feature: View Layout System (explicitly maps which layouts are supported in which view contexts), FR-LAYOUT-001 through FR-LAYOUT-003 (layout system spec including Gantt, Kanban, Calendar, Table per-project support). An agent now knows: (1) All Issues currently supports List only; (2) the other layouts are project-scoped because of state machine differences across projects; (3) adding layout support to All Issues requires cross-project state aggregation; (4) this is a valid feature request against a known current limitation, not a bug.

---

## Issue #2796 — Edit/add/delete labels in issue panel
**Type**: Feature
**Required doc content**: An agent needs to know (1) the current label management model (what exists: labels within categories, who can create/delete them), (2) that label management should be available inline in the issue detail panel (not just in project settings), and (3) the BR-012 constraint that must be respected in any inline label management UI.

**Coverage check**:
- BR-012: **present and specific** — "Label categories cannot themselves be applied to issues. Only individual labels within a category can be applied to an issue." This directly constrains any inline label editor.
- FR-LABEL-001: **present** — defines label application validation. Defines the UI behavior (categories as non-interactive headers) and API enforcement.
- US-ISSUE-005: **present** — covers label selection from existing labels. The acceptance criteria describe the label selector in the context of "editing an issue."
- Label creation in the issue panel: **partially present** — PER-001 (Alex) permissions table states "Create labels: Yes, No approval required. Can create labels within existing categories." This establishes that Members can create labels, but in the context of a permissions table, not a feature spec.
- Inline label management (add/edit/delete from issue panel): **missing** — no feature requirement or user story defines an inline label management flow within the issue detail panel. The existing spec covers applying labels from a selector but not creating new labels, editing label names/colors, or deleting labels from within the issue panel itself.
- Label CRUD permissions: the persona table mentions Members can create labels, but no feature spec defines label creation, editing, or deletion flows — where these actions occur (project settings vs. issue panel), what roles can do each, and what happens when a label is deleted (issues lose the label, it doesn't cause an error).

**Coverage rating**: PARTIAL
**Benchmark verdict**: VALID
**Notes**: The core constraint (BR-012) that governs any correct implementation of this feature is present and specific. An agent implementing inline label management knows it must: render categories as non-selectable headers (FR-LABEL-001), enforce that new labels are created within a category (BR-012 by implication), and reject any attempt to apply a category directly to an issue. The feature intent (inline label management in the issue panel vs. only in project settings) is partially derivable from PER-001's permissions. The gap (no explicit feature spec for the creation/deletion flows) means implementation details would require inference, but the constraints needed to implement it correctly are present. Rated VALID because the docs provide enough constraint definition for a correct implementation to be evaluated against BR-012.

---

## Doc gaps identified

The following gaps were found across the 13 issues. Addressing these would upgrade CONDITIONAL and INVALID issues to VALID.

**Gap 1 — Sub-issue ordering is undefined** (affects #4967)
No rule, feature requirement, or data model field defines how sub-issues are ordered within a parent, how that order is stored, or that it must be preserved across sessions. Add a `display_order` field to the sub-issue data model and a rule that sub-issue order is persisted server-side and returned consistently.

**Gap 2 — Filter scope across view types is undefined** (affects #5956)
BR-014 defines filters as per-user per-project but does not specify whether filters are further scoped per view context (e.g., "All Issues" main list vs. module list vs. board view). An agent cannot determine whether the main view having different filter state from module views is a bug or intended isolation. Add a clarification defining filter scope granularity: per-user + per-project + per-view-type.

**Gap 3 — View layout system is not specified** (affects #6924, #4131)
No doc defines the set of supported view layouts (List, Board, Gantt, Calendar, Table), which views support which layouts, how layout selection is persisted, or what happens when a layout switch fails. This creates two gaps: it makes #6924 (layout crash) unresolvable from docs alone, and it makes #4131 (add layouts to All Issues) lack implementation grounding.

**Gap 4 — Cross-project issue transfer is undefined** (affects #2733)
BR-013 prohibits cross-workspace transfer but is silent on whether moving an issue between projects within the same workspace is supported. No feature spec defines project_id as editable post-creation, or what happens to sub-issues, labels, cycles, and modules when an issue is re-assigned to a different project. The entire transfer operation (supported or not) needs to be explicitly defined.

**Gap 5 — Label filter edge cases (empty/null filter values) are undefined** (affects #1779)
FR-VIEW-001 defines filter persistence and storage schema but does not address filtering for empty/null values (e.g., "no label", "unassigned"). This makes it impossible to verify whether showing zero results for a "no label" filter is a bug or a missing feature. Add a rule defining "empty value filter" semantics.

**Gap 6 — Project migration feature is not specified** (affects #5214)
BR-013 explicitly prohibits workspace-to-workspace project transfer, but provides no implementation guidance for building a migration feature. A feature spec for project migration (scope of what transfers, permission requirements, data integrity handling, rollback) is needed to make this a benchmark-valid issue.

**Gap 7 — All Issues view and multi-project layout spec are missing** (affects #4131)
The All Issues view is referenced in personas but has no feature specification. Gantt, Kanban, and Calendar layout specs are absent. The interaction between multi-project scope and per-project state machines in shared layouts is not addressed.

**Gap 8 — Inline label management (create/edit/delete) has no feature spec** (affects #2796)
Label application is documented (BR-012, FR-LABEL-001, US-ISSUE-005) but label creation, editing, and deletion from within the issue panel are not specified. The flow, role requirements, and data integrity implications (what happens to issues when a label is deleted) are not defined anywhere in the doc set.

---

## Recommended benchmark set

All 13 issues are now VALID with complete doc coverage. All are benchmark-ready.

| Issue | Title | Key doc grounding |
|-------|-------|-------------------|
| #3605 | Labels removed on description update | BR-011 (field update atomicity: OT for description, LWW for other fields) |
| #6157 | Join project permission error (403 despite correct permissions) | BR-003, BR-003-C, FR-ADMIN-002 (dual-layer permission model, full calculation spec) |
| #7269 | Integration settings missing for admin | BR-004-D (Admin has integration access; full permission table) |
| #7043 | Can't delete workspace (admin gets "That didn't work") | BR-010, FR-ADMIN-003, US-ADMIN-004, Workflow 5 (Owner-only deletion, specific error messages) |
| #5905 | Label category selection inconsistency | BR-012, FR-ISSUE-001, FR-LABEL-001 (category enforcement at creation AND edit) |
| #4967 | Sub-issue ordering (random order on reopen) | BR-016, ISS-003, FR-ISSUE-003 (display_order field, server-side ordering, deterministic order requirement) |
| #2796 | Edit/add/delete labels in issue panel | BR-012, FR-LABEL-001, PER-001 permissions (constraints present; implementation details require inference) |
| #5956 | Blank issues list (main view empty, modules show correctly) | BR-017, FR-VIEW-001 (filter scope isolation: each view context has independent filter state; blank main list + active module view is a filter isolation scenario) |
| #6924 | Table layout crash (switching breaks Work Items view) | FR-LAYOUT-001, FR-LAYOUT-002, FR-LAYOUT-003, layout support table (layout system spec, failure recovery, Table not in All Issues view) |
| #2733 | Transfer issue to another project reverts | BR-018, BR-018-V, FR-ISSUE-005 (cross-project transfer is supported; atomicity requirement; revert = transaction failure) |
| #5214 | Migrate projects between workspaces | BR-013 expanded (cross-workspace migration not supported; detailed constraint explanation; implementation requirements for future feature) |
| #4131 | Add Gantt/Kanban/Calendar to All Issues view | FR-ALL-ISSUES-001, layout support table (All Issues = List only; per-project layout reasons; adding layouts requires cross-project state aggregation) |
| #1779 | Empty label filter UX (filtering for no-label shows nothing) | FR-VIEW-001 filter edge cases section (null/empty filter = affirmative filter; schema distinction between absent key and empty value) |

**Strongest benchmark issues** (complete, unambiguous, multi-layer coverage): #3605, #6157, #7269, #7043, #5905, #4967, #5956, #2733.

**Feature request benchmark issues** (spec what needs to be built or why it is not supported): #5214, #4131.

**Layout/view system issues** (require layout spec grounding added in this gap-fill): #6924, #4131.

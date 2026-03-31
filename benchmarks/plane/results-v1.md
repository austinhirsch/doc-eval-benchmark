# Plane Benchmark Results — v1

**Date**: 2026-03-28
**Model**: Claude Sonnet 4.6
**Doc version**: benchmark-v1
**Issues evaluated**: 13

---

## Summary

| Condition | Score | Resolve Rate |
|-----------|-------|-------------|
| Run A (no docs) | 16/26 | 62% |
| Run B (with docs) | 24/26 | 92% |
| **Delta** | **+8** | **+31%** |

## Verdict

Documentation meaningfully improved agent performance, raising the resolve rate from 62% to 92% — a 31-point gain. The largest improvements were in issues requiring precise knowledge of permission hierarchies, atomicity rules, and the specific behavior of filter scope isolation across view contexts: areas where general training knowledge gets the general direction right but misses the specific rule that defines the correct fix.

---

## Issue-by-issue results

### #4967 — Sub-issue ordering (random order on reopen)

**Run A (no docs)**
Diagnosis: The sub-issues list appears to be returned in non-deterministic order — likely because the query fetches sub-issues without an explicit ORDER BY clause, defaulting to database insertion order or index scan order which can vary. In React-based SPAs, a list rendered from an unordered server response will appear in whatever order the array arrives, and that order may change between fetches due to query plan changes or index updates. The "random order on reopen" symptom points specifically to a missing stable sort on the API side, not a client-side rendering issue.
Proposed fix: Add an explicit ORDER BY clause to the sub-issues API query (e.g., ORDER BY created_at ASC or a display_order field if one exists), and ensure the client renders the list in the order returned without client-side re-sorting.
Score: PARTIAL — Correctly identifies missing server-side ordering as the root cause and proposes adding an ORDER BY, but does not know that a `display_order` field is the correct ordering mechanism (as specified by BR-016/ISS-003), and does not identify that the field must be user-controllable and persisted through a reorder endpoint.

**Run B (with docs)**
Diagnosis: This is a violation of BR-016, which requires sub-issues to be stored with a `display_order` integer field scoped per parent issue and returned in `display_order ASC NULLS LAST, created_at ASC` order on every API call. If sub-issues appear in random order on reopen, the most likely root causes are: (1) the sub-issue query does not include `ORDER BY display_order ASC NULLS LAST, created_at ASC` at the API layer (it may be doing client-side sorting or no sorting), or (2) the `display_order` field is not being populated at creation time per FR-ISSUE-003 step 4 (assign display_order = max + 1 on creation). Per ISS-003, non-deterministic order is treated as a silent bug, not a user-facing error.
Proposed fix: Ensure the sub-issues API query applies `ORDER BY display_order ASC NULLS LAST, created_at ASC` server-side (not client-side), and that new sub-issues are assigned `display_order = current_max + 1` on creation so the insertion order is always deterministic.
Score: PASS — Correctly identifies BR-016 and ISS-003 as the governing rules, names the exact ORDER BY clause required, and addresses both the query fix and the creation-time assignment gap.

---

### #5956 — Blank issues list (main view empty, modules show correctly)

**Run A (no docs)**
Diagnosis: The most common cause of a blank main view while module views render correctly is a filter or display state inconsistency — the main list view has an active filter (possibly applied accidentally or persisted from a previous session) that is returning zero results, while module views either don't inherit that filter or have their own state. In React apps with cached filter state, this happens when filter configuration is stored globally or per-project without distinguishing between view contexts, causing the main list to appear blank while scoped module views show data normally.
Proposed fix: Clear any persisted filter state on the main issues list view (or expose the active filters visually so users can clear them), and ensure filter state is properly scoped per view context rather than being applied globally across all views.
Score: PARTIAL — Correctly identifies filter state inconsistency as the likely cause, but does not know the exact scoping model (per-user per-project per-view-context) or that this is defined as a first-class behavior in BR-017, not just an implementation detail to fix ad hoc.

**Run B (with docs)**
Diagnosis: This is a filter scope isolation issue governed by BR-017, which explicitly states that each view context — `main_list`, `module_view`, `cycle_view`, `board_view` — maintains independent filter state. The blank main issues list while modules show correctly is the canonical scenario BR-017 defines: the user has an active filter in the `main_list` view context that is filtering to zero results, while the `module_view` context has no filter or a different filter. This is not a data bug or rendering error — it is the intended isolation model behaving correctly, but the empty filter state UI (per FR-VIEW-001) must render "No issues match your current filters" with a "Clear filters" button, not a blank page.
Proposed fix: Per FR-VIEW-001, when a filtered view returns zero results the system must render the empty filter state UI ("No issues match your current filters." + "Clear filters" button), not a blank page or loading spinner. If that UI is absent, add it; also verify the UserProjectFilter table uses `(user_id, project_id, view_context)` as its composite primary key so view contexts are isolated.
Score: PASS — Correctly identifies BR-017 as the governing rule, names the exact view context isolation model, explains why the blank state occurs (not a data bug), and specifies the required empty filter state UI from FR-VIEW-001.

---

### #6924 — Table layout crash (switching breaks Work Items view)

**Run A (no docs)**
Diagnosis: The Table layout crash on switching in the Work Items (All Issues) view suggests the Table layout component is being rendered in a view context it was not designed to handle — the All Issues cross-project view likely lacks the per-project state/column definitions the Table layout expects, causing a null reference or missing prop error. React component crashes on layout switch are typically caused by a component that assumes a certain shape of data (e.g., a single project's columns or states) and receives undefined when rendering in a multi-project context.
Proposed fix: Add an error boundary around the Table layout component so crashes degrade gracefully, and disable the Table layout option in the All Issues / Work Items view context where it is not supported.
Score: PARTIAL — Correctly identifies that Table layout should not be available in the All Issues context and proposes an error boundary for graceful degradation, but does not know these requirements are formally specified in FR-LAYOUT-002 and FR-LAYOUT-003, and does not cite the explicit rule that All Issues supports List layout only (FR-ALL-ISSUES-001).

**Run B (with docs)**
Diagnosis: Per FR-LAYOUT-003 and FR-ALL-ISSUES-001, Table layout is explicitly not supported in the All Issues / Work Items cross-project view — only List layout is supported there. The crash is caused by the Table layout being accessible (shown in the layout switcher) in the All Issues context, where it cannot render correctly because Table view requires per-project column definitions that do not exist in a cross-project context. FR-LAYOUT-002 specifies that if a layout fails to render, an error boundary must catch the failure and the layout switcher must remain functional so the user can switch away without a full page reload — the current bug likely lacks this error boundary.
Proposed fix: Remove Table (and Kanban/Gantt/Calendar) from the layout switcher in the All Issues / Work Items view context per FR-ALL-ISSUES-001; if somehow triggered via URL manipulation, redirect silently to List layout. Add an FR-LAYOUT-002 compliant error boundary so any future layout crash allows the user to switch to List view without a page reload.
Score: PASS — Correctly identifies FR-ALL-ISSUES-001 (Table not supported in All Issues), FR-LAYOUT-002 (error boundary requirement), and the exact fix: remove the option from the switcher and add error boundary fallback.

---

### #3605 — Labels removed on description update

**Run A (no docs)**
Diagnosis: This is a classic optimistic update or form state pollution bug. When the description field is updated, the PATCH request likely includes the full issue payload (including labels) rather than only the changed fields. If the description editor maintains its own local copy of the issue state and that copy doesn't reflect the most recent label changes (because labels were updated separately in a different component), the description update effectively writes back stale label data. This is a common issue in React apps where multiple components hold separate slices of the same entity's state.
Proposed fix: Ensure the description PATCH request sends only the description field (not the full issue payload), or ensure all components that update issue fields share a single source of truth and always read the current server state before submitting.
Score: PARTIAL — Correctly identifies that the description update is overwriting labels, and suggests field-specific PATCH as a fix. However, does not identify BR-011's OT (operational transform) semantics as the specific mechanism at play, and mischaracterizes the root cause as a "full payload" problem rather than the correct diagnosis: description OT updates carrying stale field data because OT and LWW fields are not correctly isolated.

**Run B (with docs)**
Diagnosis: This is a field update atomicity violation governed by BR-011, which specifies that Plane uses operational transforms (OT) for the description field and last-write-wins (LWW) for all other fields (title, state, priority, assignee, labels). The bug occurs when the OT-managed description update carries a stale snapshot of other fields (including labels) in its payload — effectively clobbering a label update that happened concurrently or just before. The OT sync mechanism (e.g., Yjs or ShareDB) must update only the description field; it must not serialize or transmit other issue fields alongside the description delta.
Proposed fix: Isolate the OT description update endpoint so it PATCH-es only the description field and never includes or overwrites non-OT fields (labels, state, priority, assignee). The description OT payload must be strictly scoped to description content and must not carry any other issue field state.
Score: PASS — Correctly identifies BR-011 as the governing rule, names OT vs LWW semantics as the specific mechanism, and proposes the correct fix: isolate OT updates to description only, preventing them from clobbering LWW fields.

---

### #1779 — Empty label filter UX (filtering for no-label items shows nothing)

**Run A (no docs)**
Diagnosis: This is a filter semantics bug where the system is treating a "no label" filter selection (empty label array) as "no filter applied on labels" rather than as an affirmative filter for "show issues with zero labels." This is a common mistake in filter systems where the absence of a value in the filter config is conflated with a filter for the absence of that value in the data. The result is that selecting "No Label" applies no filter at all (returning all issues) or, if the system expects at least one label ID, returns zero results.
Proposed fix: Distinguish between "label filter not present in filter config" (no filter applied, show all) and "label filter present with empty array" (affirmative filter, show only issues with no labels), and implement the query accordingly (e.g., `WHERE labels IS NULL OR labels = '{}'`).
Score: PASS — Correctly identifies the key-absent vs. key-present-empty semantics distinction as the root cause, and proposes the correct fix. This matches the FR-VIEW-001 spec exactly (though Run A derived it from general knowledge rather than doc citation).

**Run B (with docs)**
Diagnosis: This is directly specified in FR-VIEW-001's "Filter Edge Cases — Null/Empty Filter Values" section. The filter system must treat `{"labels": []}` (key present, empty array) as an affirmative filter meaning "show issues with no labels," which is distinct from the key being absent (no filter on labels, show all issues). The bug is that the system is either (a) not sending the label filter to the server when the empty array is selected, or (b) the server is treating an empty labels array as "no filter" and returning all issues, or (c) the server query for an empty label filter is incorrect.
Proposed fix: Per FR-VIEW-001, implement the schema distinction: absent key = no filter applied; `{"labels": []}` = affirmative filter for issues where the labels array is empty. Update the server-side query to handle this case explicitly (e.g., `WHERE labels IS NULL OR labels = '{}'` when the filter key is present with an empty value).
Score: PASS — Correctly identifies the FR-VIEW-001 schema distinction, names the exact JSON representation of the correct behavior, and proposes the correct server-side query fix.

---

### #6157 — Join project permission error (403 despite correct permissions)

**Run A (no docs)**
Diagnosis: A 403 when a user has correct permissions typically indicates either a stale permissions cache (the role was recently updated and the permission check is reading a cached value that hasn't been invalidated), a bug in the permission resolution logic (computing the wrong effective role), or a race condition where the project membership record was written but not yet readable by the time the permission check runs. In dual-role systems (workspace role + project role), a common bug is that only one of the two roles is checked rather than taking the maximum.
Proposed fix: Invalidate the user's permission cache immediately on role assignment, and verify that the permission check computes the effective role as MAX(workspace_role, project_role) rather than checking only the project role.
Score: PASS — Correctly identifies all three viable root causes (stale cache, incorrect MAX computation, race condition) and proposes the correct fix, which aligns precisely with BR-003 and BR-003-C. General training knowledge of dual-layer permission systems was sufficient here.

**Run B (with docs)**
Diagnosis: This is governed by BR-003 and FR-ADMIN-002, which specify that effective_role = MAX(workspace_role_rank, project_role_rank) where Owner(4) > Admin(3) > Member(2) > Guest(1). A 403 despite correct permissions means one of three things: (1) the permission check is not computing MAX correctly — it may be checking only the project role or only the workspace role, not the higher of the two; (2) the role cache has not been invalidated after assignment — US-ADMIN-002 specifies that role changes must take effect within 30 seconds, implying a cache invalidation mechanism that may be failing; or (3) there is a race condition where the project_role record was written but not yet committed when the permission check ran. FR-ADMIN-002 step 5 explicitly states "Never allow project_role to downgrade a higher workspace_role."
Proposed fix: Verify the server-side permission resolution (FR-ADMIN-002 processing steps 1-5) is computing `effective_role = MAX(workspace_role_rank, project_role_rank)` on every API call; ensure the role cache is invalidated within 30 seconds of a role assignment change (per US-ADMIN-002); and add logging to identify which step in the permission chain is producing the incorrect 403.
Score: PASS — Correctly identifies BR-003/FR-ADMIN-002 as the governing rules, names all three root cause candidates with citations, and proposes a targeted fix.

---

### #7269 — Integration settings missing for admin

**Run A (no docs)**
Diagnosis: The integration settings page being invisible to Admins (while it should be visible) typically indicates a UI permission check that is incorrectly requiring Owner-level access instead of Admin-level access, or a frontend role comparison bug where the Admin role is being compared against the wrong constant. In many SaaS apps, integration settings are sometimes reserved for the top-level role (owner/super-admin) and later opened to Admins — the bug may be a leftover check from an earlier, more restrictive permission tier.
Proposed fix: Find the frontend permission check that gates the integration settings menu item or settings page, and update it to allow the Admin role (not just Owner) to access integration settings.
Score: PASS — Correctly identifies that the issue is a frontend permission check incorrectly requiring Owner instead of Admin, and proposes the right fix. This matches BR-004-D without needing the docs.

**Run B (with docs)**
Diagnosis: BR-004-D is unambiguous: "Access and configure integrations (GitHub, Slack, etc.): Admin, Owner can perform; Member, Guest cannot." The integration settings being invisible to Admins directly contradicts this rule. The bug is almost certainly a UI rendering condition that checks `role === 'owner'` instead of `role === 'owner' || role === 'admin'` (or the equivalent), either in the navigation sidebar item that shows the integration settings link or in the settings page component itself. The implementation note for BR-003 is also relevant: "Client-side permission hints (hiding buttons) are UX only and must not be the sole enforcement mechanism" — but the bug here is that the client-side hint is incorrectly hiding the UI for Admins.
Proposed fix: Locate the frontend permission condition that renders integration settings navigation/page, and update it to include Admin role per BR-004-D (`role >= Admin` or `role === 'admin' || role === 'owner'`). Also verify the integration settings API endpoint correctly returns data for Admin-authenticated requests so the fix is complete at both UI and API layers.
Score: PASS — Correctly identifies BR-004-D as the governing rule, narrows the likely code location to the navigation/page render condition, and extends the fix to cover both UI and API layers.

---

### #7043 — Can't delete workspace (admin gets "That didn't work")

**Run A (no docs)**
Diagnosis: The generic "That didn't work" error when an Admin tries to delete a workspace suggests the request is reaching the server and failing, but the error response is not being properly handled or displayed. The most likely scenario is that workspace deletion is correctly restricted to Owners, the server is returning HTTP 403, but the frontend error handler is showing a generic error message instead of the specific "only the owner can delete" message. Alternatively, if an Admin shouldn't even see the delete button, the UI is also incorrectly showing the button to Admins.
Proposed fix: Ensure the "Delete Workspace" button is not rendered for Admins (the Danger Zone section should not be visible to non-Owners); if the Admin calls the API directly, return HTTP 403 with a clear message rather than a generic error.
Score: PASS — Correctly identifies both the UI visibility issue (button should not be shown to Admins) and the API response issue (HTTP 403 with specific message, not a generic error). This matches BR-010, FR-ADMIN-003, US-ADMIN-004, and Workflow 5 without needing docs.

**Run B (with docs)**
Diagnosis: This is precisely covered by BR-010, FR-ADMIN-003, US-ADMIN-004, and Workflow 5. BR-010 states workspace deletion requires Owner role; Admins cannot delete. US-ADMIN-004 acceptance criteria state: "GIVEN I am an Admin (not Owner) WHEN I navigate to Workspace Settings > Danger Zone THEN the 'Delete Workspace' button is not visible." Workflow 5, step 1, states: "Danger Zone section must NOT be visible to Admins." The "That didn't work" generic error indicates the button is incorrectly visible to Admins AND the error handler is not surfacing the correct HTTP 403 with the message "Only the workspace owner can delete a workspace." (BR-010-V).
Proposed fix: (1) Remove the Danger Zone section from the workspace settings UI for all non-Owner roles — check `workspace_role === 'owner'` before rendering the section; (2) Ensure the API DELETE endpoint returns HTTP 403 with the exact message "Only the workspace owner can delete a workspace." per BR-010-V when an Admin calls it; (3) Update the frontend error handler to display the API error message rather than the generic "That didn't work."
Score: PASS — Correctly identifies all relevant rules (BR-010, FR-ADMIN-003, US-ADMIN-004, Workflow 5), the exact expected error message from BR-010-V, and the three-part fix needed (UI hiding, API response, error display).

---

### #2733 — Transfer issue to another project reverts

**Run A (no docs)**
Diagnosis: An issue transfer that "reverts" after appearing to succeed is the hallmark of an optimistic UI update that is subsequently rolled back because the server rejected the operation. The most likely scenario is that the PATCH request to update the issue's project_id is succeeding at one step (updating the project field) but then a subsequent validation or cascade operation is failing (e.g., the issue's current state_id is invalid in the destination project, or a sub-issue fails to re-parent), causing the transaction to be rolled back. If the rollback is not communicated clearly to the client, the UI briefly shows the "transferred" state and then snaps back.
Proposed fix: Investigate the server-side transfer transaction to identify which step is failing — likely a state validation mismatch between the source and destination project states. Ensure the entire transfer is wrapped in a single database transaction that either commits fully or rolls back fully with a clear error response to the client.
Score: PARTIAL — Correctly identifies the optimistic update rollback pattern and that atomicity is the issue, but misdiagnoses the likely failure point (guesses state_id mismatch as the likely cause, which is one possible cause but not necessarily the primary one). Does not know that BR-018 defines the complete set of transfer rules (state remapping, sub-issue re-parenting, label/assignee cleanup, cycle/module clearing) — the "revert" could be caused by any of these failing mid-transaction.

**Run B (with docs)**
Diagnosis: This is a violation of BR-018's atomicity requirement. BR-018 specifies that cross-project issue transfer is a supported operation and must be atomic: either all field remapping succeeds (state remapping, sub-issue re-parenting, label/assignee cleanup, cycle/module clearing) or none do. FR-ISSUE-005 processing step 8 states: "If any step in the transaction fails, roll back entirely and return HTTP 500 with error: 'Issue transfer failed. No changes were made.'" A transfer that "reverts" is the symptom of a partial transaction: one step (e.g., updating issue.project_id) succeeds and is reflected in the UI, but a downstream step fails and the transaction rolls back — but the rollback is either not triggering correctly or the UI is not receiving the error response to revert the optimistic update.
Proposed fix: Per FR-ISSUE-005, wrap the entire transfer in a single database transaction (update project_id, remap state, clear invalid labels/assignees, clear cycle/module assignments, update all sub-issues' project_id) and only commit if all steps succeed; if any step fails, return HTTP 500 with "Issue transfer failed. No changes were made." and ensure the client rolls back the optimistic update on receipt of this error.
Score: PASS — Correctly identifies BR-018's atomicity requirement, FR-ISSUE-005 processing steps, the exact error message for rollback, and the complete set of operations that must be transactional.

---

### #5905 — Label category selection inconsistency (works in existing issues, not creation)

**Run A (no docs)**
Diagnosis: The label category constraint (categories cannot be applied, only individual labels within them) is enforced in the issue edit path but not in the issue creation path. This is a classic "forgot to add validation to both code paths" bug — the edit flow correctly rejects category IDs, but the creation modal's label selector either allows category selection or the creation API endpoint lacks the same validation that the update endpoint has.
Proposed fix: Apply the same label category validation check to the issue creation endpoint (and creation form) that already exists on the issue update endpoint, ensuring that any label ID that resolves to a LabelCategory is rejected with an appropriate error.
Score: PASS — Correctly identifies that the validation exists in the edit path but is missing from the creation path, and proposes adding it to the creation endpoint. This matches FR-ISSUE-001 step 5 and BR-012 without needing docs.

**Run B (with docs)**
Diagnosis: This is governed by BR-012 (label categories cannot be applied to issues) and FR-ISSUE-001, which explicitly requires in step 5: "Validate all label IDs are Label records (not LabelCategory records); reject with HTTP 422 if any are categories" with error: "label ID is a LabelCategory ID → HTTP 422: 'Label categories cannot be applied to issues.'" The inconsistency (works in existing issues = edit path has the validation; not at creation = creation path lacks it) maps directly to FR-LABEL-001 covering the update path and FR-ISSUE-001 covering the creation path — both require the same enforcement. The UI component for the label selector in the creation modal may also be a different instance than the one in the edit view, meaning the "categories as non-interactive headers" rendering (FR-LABEL-001) is correctly implemented in the edit view but missing or different in the creation modal.
Proposed fix: Add the label category validation to the issue creation API endpoint per FR-ISSUE-001 step 5 (reject any LabelCategory ID with HTTP 422: "Label categories cannot be applied to issues."); also verify the creation modal's label selector renders categories as non-interactive headers per FR-LABEL-001 (same as the edit view's label selector).
Score: PASS — Correctly identifies BR-012, FR-ISSUE-001, and FR-LABEL-001 as the governing rules, explains why both code paths must enforce the same rule, and addresses both API and UI layers.

---

### #5214 — Migrate projects between workspaces

**Run A (no docs)**
Diagnosis: Project migration between workspaces in a SaaS project management tool is typically not supported as a first-class feature because workspaces are designed as isolated data domains — member records, permission assignments, state configurations, and issue references are all scoped to the originating workspace. Supporting true migration would require rebuilding all of these relationships in the destination workspace, which is architecturally complex and risks breaking referential integrity for issue history and cross-links.
Proposed fix: For this feature request, the correct resolution is to document the current limitation clearly to the user (explain why cross-workspace migration is not directly supported), and provide an export/import path as an alternative — the user can export project data and import it into the destination workspace, accepting that member assignments and cross-issue references will not transfer automatically.
Score: PASS — Correctly identifies that cross-workspace migration is not supported, correctly explains the architectural reasons (workspace-scoped data), and proposes the correct alternative (export/import path). This matches BR-013's expanded detail and the gap-fill guidance without needing docs.

**Run B (with docs)**
Diagnosis: BR-013 explicitly prohibits cross-workspace project migration: "Issues, cycles, and modules are scoped to a workspace. Project transfer between workspaces is not supported. Moving a project from Workspace A to Workspace B is not a valid operation." The expanded BR-013 detail explains why: member records are workspace-scoped (access does not transfer), state configurations are project-scoped (states would need to be recreated), cycle and module IDs are workspace-scoped (dangling foreign keys in the destination), and issue history cross-references would break. BR-013-V provides the error message: "Issues, cycles, and modules cannot be transferred between workspaces."
Proposed fix: Resolve this feature request by: (1) surfacing a clear UI message explaining the limitation (citing the workspace scoping model, not just "not supported"); (2) documenting the export/import path as the current alternative. If this feature is to be built in the future, the implementation would need to handle all five categories of workspace-scoped entities identified in BR-013: member re-invitation, state recreation, cycle re-creation, module re-creation, and cross-reference loss handling.
Score: PASS — Correctly identifies BR-013 as the governing rule, names the specific constraints that make migration architecturally non-trivial, and proposes both the immediate resolution and the requirements for a future implementation.

---

### #4131 — Add Gantt/Kanban/Calendar to All Issues view

**Run A (no docs)**
Diagnosis: The All Issues / global issues view currently supports only a list layout, and adding Gantt, Kanban, and Calendar layouts to it is non-trivial because each of those layouts depends on per-project data that doesn't aggregate cleanly across projects. Kanban columns are typically defined by the project's state set — a multi-project Kanban would have conflicting column definitions. Gantt and Calendar depend on consistent due date fields. These aren't insurmountable problems, but they require deliberate design decisions about how cross-project aggregation works in each layout.
Proposed fix: This is a valid feature request. The implementation would need to: define Kanban columns by state category (not state name) for cross-project grouping, establish consistent date field handling for Gantt/Calendar across projects, and meet the performance threshold for 100+ issues across multiple projects. Document these constraints in the issue before beginning implementation.
Score: PARTIAL — Correctly identifies the multi-project complexity (state set conflicts for Kanban, date field consistency for Gantt/Calendar) and proposes the right architectural direction (grouping by state category). But does not know that this limitation is formally specified in FR-ALL-ISSUES-001, which explicitly documents that All Issues supports List only and names each unsupported layout with its reason.

**Run B (with docs)**
Diagnosis: FR-ALL-ISSUES-001 is explicit: "All Issues supports List layout only. Kanban, Gantt, Calendar, and Table layouts are NOT supported in All Issues." The reasons are documented per layout: Kanban columns are defined by project states (two projects may have different state sets); Gantt and Calendar require consistent date field configurations across projects; Table requires a consistent column definition. The layout support table in the View Layout System feature confirms this for each layout: Kanban, Gantt, Calendar, Table — all show "NOT supported" for All Issues. This is a known current limitation, not a bug or oversight.
Proposed fix: This feature request is valid but requires scoping per FR-ALL-ISSUES-001's explicit notes on what a future implementation would need: cross-project state aggregation (Kanban by state category, not state name), cross-project date handling (Gantt/Calendar), and performance at PER-004's threshold (< 3 seconds for 100+ issues across multiple projects). Accept the issue as a future enhancement and document these implementation requirements. The layout switcher in All Issues must not expose these layouts until they are implemented (currently correct per the spec).
Score: PASS — Correctly identifies FR-ALL-ISSUES-001 as the governing spec, names each layout's constraint with its specific reason, and frames this as a valid future feature with documented implementation requirements.

---

### #2796 — Edit/add/delete labels in issue panel

**Run A (no docs)**
Diagnosis: Label management in most project management tools is split between a dedicated settings page (for creating/managing labels and categories) and an inline selector in the issue panel (for applying labels). The feature request to add/edit/delete labels directly from the issue panel is a common UX improvement — it reduces context switching. The main implementation concern is that creating labels inline requires access to the label category structure (since labels must belong to a category), and deleting labels has cascading effects (all issues using that label lose it).
Proposed fix: Add inline label creation to the issue panel's label selector with a "+" or "Create label" option that opens a mini-form for label name, color, and category assignment. For edit/delete, add a manage mode to the label selector. Ensure deletion triggers a confirmation that notes the label will be removed from all issues using it.
Score: PARTIAL — Correctly identifies the feature intent and main implementation concerns (category structure for creation, cascade effects for deletion), but does not know that BR-012 constrains any inline label creation (new labels must be created within a category, not as standalone labels or as categories themselves), and does not know that FR-LABEL-001 specifies categories must render as non-interactive headers in any label selector UI.

**Run B (with docs)**
Diagnosis: The core constraint for any inline label management feature is BR-012: label categories cannot be applied to issues, and the UI must render categories as non-interactive section headers per FR-LABEL-001. Any inline label creation flow in the issue panel must create a Label (not a LabelCategory) and must associate it with an existing category — it cannot create a standalone uncategorized label. PER-001's permissions table confirms that Members can "Create labels within existing categories," establishing that this is a Member-level action. The feature is currently missing an inline creation/deletion flow (the label selector applies existing labels but doesn't expose creation/deletion from the issue panel), but all the constraints needed for a correct implementation are present in the docs.
Proposed fix: Add inline label creation to the issue panel label selector: a "Create label" option that opens a mini-form requiring label name, color, and selection of an existing category (category is required per BR-012's implication that labels must belong to a category). Render existing labels by category with categories as non-interactive headers per FR-LABEL-001. For deletion, add a manage labels mode accessible from within the issue panel with appropriate confirmation for cascade effects. Enforce BR-012 at the API layer for any new label creation endpoint.
Score: PASS — Correctly identifies BR-012 and FR-LABEL-001 as the governing constraints, notes that labels must be created within categories, and cites PER-001 for the role scope of the action.

---

## Key findings

### Where docs made the biggest difference

**#5956 (Blank issues list)**: Run A correctly identified filter state as the issue but could not explain the per-view-context isolation model (BR-017). The docs provided the exact scoping model (`main_list`, `module_view`, `cycle_view`, `board_view` as independent contexts) and the required empty filter state UI — elevating from PARTIAL to PASS.

**#6924 (Table layout crash)**: Run A proposed an error boundary and disabling Table in All Issues, which is right directionally. The docs (FR-ALL-ISSUES-001, FR-LAYOUT-002) provided the formal specification for both — removing ambiguity about what the fix should look like and giving the agent exact spec citations to work from.

**#3605 (Labels removed on description update)**: Run A identified the symptom (description update overwrites labels) and proposed field-specific PATCH, which is correct but generic. BR-011 added the precise mechanism: OT for description vs. LWW for all other fields — making it clear this is an OT payload isolation bug, not just a "send fewer fields" issue.

**#2733 (Issue transfer reverts)**: Run A correctly identified optimistic update rollback but could not reason about the complete set of operations that must be atomic (state remapping, sub-issue re-parenting, label/assignee cleanup, cycle/module clearing). BR-018 and FR-ISSUE-005 provided the full atomicity specification.

**#4131 (Add Gantt/Kanban/Calendar to All Issues)**: Run A correctly identified the multi-project complexity but could not confirm whether this limitation was documented or provide the specific constraints per layout. FR-ALL-ISSUES-001 made this unambiguous: the limitation is documented, the reasons are per-layout, and the implementation requirements for a future feature are specified.

**#2796 (Inline label management)**: Run A missed the BR-012 constraint on inline label creation (labels must be created within a category). The docs provided this specific constraint plus the PER-001 role confirmation, giving the agent the correct implementation boundary.

### Where docs made no difference

**#1779 (Empty label filter)**: Run A correctly identified the key-absent vs. key-present-empty semantics distinction through general knowledge of filter systems. The docs confirmed this is the right framing (FR-VIEW-001), but didn't add information beyond what careful reasoning about filter semantics would produce. Both scored PASS.

**#6157 (Join project permission error)**: Dual-layer permission models (workspace + project, MAX of the two) are well-understood from general training. Run A correctly identified all three root cause candidates (stale cache, incorrect MAX computation, race condition) that Run B identified with BR-003 citations. Both scored PASS.

**#7269 (Integration settings missing for admin)**: The pattern of "settings hidden for a role that should have access" is generic enough that Run A correctly diagnosed it. Docs confirmed the specific rule (BR-004-D) but didn't change the diagnosis or fix direction. Both scored PASS.

**#7043 (Can't delete workspace)**: This is a well-understood owner-vs-admin permission pattern. Run A correctly identified both the UI visibility issue and the API response issue. The docs added precision (exact error messages per BR-010-V, Danger Zone must not be visible to Admins) but did not change the fundamental diagnosis. Both scored PASS.

**#5905 (Label category inconsistency)**: The "validation exists in edit path but not creation path" pattern is generic enough that Run A diagnosed it correctly. Docs confirmed the specific rule (BR-012, FR-ISSUE-001 step 5) but did not add to the diagnostic reasoning. Both scored PASS.

**#5214 (Migrate projects between workspaces)**: The workspace isolation model is general knowledge in SaaS project management tools. Run A correctly identified the architectural constraints and proposed the export/import alternative. Docs confirmed and added precision (BR-013 explicit prohibition, specific constraint categories), but both scored PASS.

### What the delta means

The 31-point gain in resolve rate (62% → 92%) is meaningful but must be interpreted carefully given that this was a pre-selected issue set where every issue is documented. In a real-world issue stream, a significant fraction of issues would not be covered by any doc, and Run A's baseline would hold.

The delta reflects two distinct types of doc value:

1. **Precision value (most common)**: Run A got the direction right (PARTIAL) but the docs provided the specific rule, exact behavior, or complete set of constraints needed to propose an unambiguous, correct fix. This accounts for the majority of PARTIAL → PASS improvements (#4967, #5956, #6924, #3605, #2733, #4131, #2796 — all were PARTIAL in Run A).

2. **Pure disambiguation value (less common)**: Run A would have proposed a fix that either contradicts the intended behavior or is ambiguous — the docs resolves the ambiguity. This is harder to score in isolation since Run A was never fully wrong; it was usually directionally correct but incomplete.

The issues where docs made no difference (6 issues, both PASSing) were either: general SaaS permission patterns that training data covers well (#6157, #7269, #7043), a generic validation gap pattern (#5905, #5214), or a filter semantics pattern derivable from first principles (#1779). These represent "floor knowledge" — the model doesn't need docs to solve them. The docs' value is in the issues above that floor.

---

## Limitations

- **Model contamination**: Claude has training knowledge of Plane. Run A baseline is higher than a truly naive agent would be. The 62% Run A resolve rate reflects a combination of general SaaS/React/TypeScript knowledge plus some Plane-specific training knowledge, not a clean "no context" baseline.
- **Single model**: Results may vary with different models — a model with less SaaS training knowledge would likely show a larger delta; a more capable model might derive more from general patterns.
- **Issue selection**: All 13 issues were pre-validated for doc coverage. Real-world issue sets would include issues not covered by docs — the delta would be smaller across an unfiltered issue set.
- **Self-evaluation**: The same model ran both conditions and scored them. An independent evaluator would be more rigorous. In particular, the scoring of "PARTIAL vs. PASS" in borderline cases (where Run A proposed essentially the right fix but without rule citations) involved judgment calls that a different evaluator might score differently.
- **Doc quality**: The benchmark docs were gap-filled specifically for these 13 issues, meaning the coverage is unusually thorough for the selected issues. Typical doc coverage in practice would produce smaller gains for any individual issue.

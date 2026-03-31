# Plane — Benchmark Issues

## How issues were selected

These 13 issues were drawn from Plane's public GitHub repository. Selection criteria:

- **Resolved** — each issue was closed, giving a clear ground truth for what a correct resolution looks like
- **Mixed types** — 10 bugs, 3 features, covering the range of work a contributor would encounter
- **Business context required** — none of these can be resolved correctly by reading code alone; they require understanding Plane's permission model, state machine design, workspace/project scope rules, or real-time sync behavior
- **Last 2 years** — all issues were opened or closed within the past two years, reflecting the current architecture

---

## Selected issues

| Issue # | Title | Type | Business context required | URL |
|---------|-------|------|--------------------------|-----|
| #4967 | Sub-issue ordering (random order on reopen) | Bug | Issue hierarchy and persistence | https://github.com/makeplane/plane/issues/4967 |
| #5956 | Blank issues list (main view empty, modules show correctly) | Bug | Views, filtering, layout state | https://github.com/makeplane/plane/issues/5956 |
| #6924 | Table layout crash (switching breaks Work Items view) | Bug | Layout rendering, state recovery | https://github.com/makeplane/plane/issues/6924 |
| #3605 | Labels removed on description update | Bug | Field update atomicity, form state | https://github.com/makeplane/plane/issues/3605 |
| #1779 | Empty label filter UX (filtering for no-label items shows nothing) | Bug | Filter edge cases, empty state | https://github.com/makeplane/plane/issues/1779 |
| #6157 | Join project permission error (403 despite correct permissions) | Bug | Project membership roles, permission checks | https://github.com/makeplane/plane/issues/6157 |
| #7269 | Integration settings missing for admin | Bug | Role-based UI visibility, permission scoping | https://github.com/makeplane/plane/issues/7269 |
| #7043 | Can't delete workspace (admin gets "That didn't work") | Bug | Workspace lifecycle, admin privileges | https://github.com/makeplane/plane/issues/7043 |
| #2733 | Transfer issue to another project reverts | Bug | Issue state, project context, form binding | https://github.com/makeplane/plane/issues/2733 |
| #5905 | Label category selection inconsistency (works in existing issues, not creation) | Bug | Label data model, validation logic | https://github.com/makeplane/plane/issues/5905 |
| #5214 | Migrate projects between workspaces | Feature | Workspace isolation, permissions, data ownership | https://github.com/makeplane/plane/issues/5214 |
| #4131 | Add Gantt/Kanban/Calendar to All Issues view | Feature | Multi-project scope, view composition | https://github.com/makeplane/plane/issues/4131 |
| #2796 | Edit/add/delete labels in issue panel | Feature | UX flows, component composability | https://github.com/makeplane/plane/issues/2796 |

---

## Why these issues require doc-standards context

These issues are not resolvable by reading code alone. Each one touches a domain where intended behavior is defined by product decisions, not just implementation logic:

**Permission model understanding** — Issues like #6157 (403 on join) and #7269 (missing admin UI) require knowing that Plane uses a dual-level permission matrix (workspace + project), and that the higher of the two roles wins. Without this, a developer might "fix" a permission check by loosening it globally, breaking the intended scoping behavior.

**State machine logic** — Sub-issue ordering (#4967) and issue transfer (#2733) involve how issues move through states and contexts. Plane uses controlled state transitions, not free-form status fields. A fix that works around the state machine instead of respecting it will regress under normal workflow conditions.

**Multi-view architecture** — Issues like #5956 (blank main view) and #6924 (table layout crash) stem from how Plane's filtering and layout state propagates across views. Filters are cached globally and apply across layouts. Without understanding this, a developer might treat these as isolated rendering bugs rather than filter state consistency bugs.

**Workspace vs project scope distinction** — Feature #5214 (migrate projects between workspaces) and bug #7043 (can't delete workspace) require understanding that workspaces and projects are distinct isolation boundaries with different permission requirements. The Workspace Owner role has privileges that Admins do not, and workspace lifecycle operations are gated accordingly.

**Real-time sync behavior** — Bug #3605 (labels removed on description update) is caused by field update atomicity requirements in Plane's real-time collaboration layer. Two fields being updated simultaneously can result in one overwriting the other. Understanding this requires knowing the system is designed for atomicity and that concurrent updates are a known edge case, not a generic form bug.

An AI agent without documentation would need to reverse-engineer all of this from the codebase — a process that's slow, error-prone, and likely to produce fixes that pass the immediate test but break adjacent behavior. With doc-standards personas, business rules, and workflows in context, the agent understands the intended behavior before reading a single line of code.

---

## Scoring protocol for Plane

**Bugs** — A correct resolution must satisfy:
- The original reproducer no longer triggers after the fix
- Adjacent workflows (same permission level, same view type, same state machine path) remain unaffected
- The fix operates within the intended permission model and state machine boundaries — not around them

**Features** — A correct resolution must satisfy:
- The implementation matches the workflow documented in Plane's user flows (triage → backlog → cycle, hierarchical work model, multi-view planning)
- The feature respects the permission model — new UI or API surfaces are gated to the correct role
- The feature does not expose workspace-scoped data at the project scope or vice versa

**Both** — Across all issue types:
- TypeScript types remain consistent; no new `any` casts introduced to work around type boundaries
- No regressions in issues that share a permission level, view type, or state transition path with the resolved issue
- Real-time sync behavior is preserved — fixes to field update logic must not introduce new atomicity violations

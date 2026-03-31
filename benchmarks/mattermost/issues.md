# Mattermost — Benchmark Issues

## How issues were selected

These 15 issues were drawn from Mattermost's public GitHub repository. Selection criteria:

- **Resolved** — each issue was closed, giving a clear ground truth for what a correct resolution looks like
- **Mixed types** — 14 bugs, 1 feature, covering the range of work a contributor would encounter
- **Business context required** — none of these can be resolved correctly by reading code alone; they require understanding Mattermost's role hierarchy, channel state machine, permission scheme inheritance, retention policies, or upgrade path behavior
- **Last 3 years** — all issues were opened or closed within the past three years, reflecting the current architecture

---

## Selected issues

| Issue # | Title | Type | Business context required | URL |
|---------|-------|------|--------------------------|-----|
| #34837 | Channel URL not preserved when editing existing channel | Bug | Channel identity vs display name (BR-007) | https://github.com/mattermost/mattermost/issues/34837 |
| #34158 | API returns timestamp -1 (Dec 31 1969) for channel membership | Bug | System role API contracts, timestamp schema | https://github.com/mattermost/mattermost/issues/34158 |
| #34084 | Archived channel visibility regression during upgrade migration | Bug | Channel visibility hierarchy, access control (BR-009) | https://github.com/mattermost/mattermost/issues/34084 |
| #33981 | Group mention auto-joins user to channel (should not) | Bug | Permission boundaries, mention ≠ membership (BR-013) | https://github.com/mattermost/mattermost/issues/33981 |
| #35436 | Allow users to follow a thread without replying | Feature | Notification management, observer workflow (BR-014) | https://github.com/mattermost/mattermost/issues/35436 |
| #35169 | scheduledposts.type NULL value causes server crash | Bug | Schema validation, optional vs required fields | https://github.com/mattermost/mattermost/issues/35169 |
| #31024 | @channel permission revocation ignores role hierarchy | Bug | Cascading permission schemes, role hierarchy (BR-003, BR-006) | https://github.com/mattermost/mattermost/issues/31024 |
| #29930 | Non-admin members can remove channel admins | Bug | Role protection boundaries (BR-003, BR-004) | https://github.com/mattermost/mattermost/issues/29930 |
| #29771 | Valid public channel access blocked by permission check regression | Bug | Permission validation logic, channel access tiers | https://github.com/mattermost/mattermost/issues/29771 |
| #34589 | Recent mentions search performance degrades under certain role configs | Bug | Role-based query strategy, index behavior | https://github.com/mattermost/mattermost/issues/34589 |
| #28179 | Archiving Town Square prevents all users from logging in | Bug | No channel should be a system dependency (BR-008) | https://github.com/mattermost/mattermost/issues/28179 |
| #33838 | DM-to-channel conversion crashes on reload for non-participants | Bug | Component lifecycle, missing user context | https://github.com/mattermost/mattermost/issues/33838 |
| #34361 | Reply cursor focus broken in thread sidebar | Bug | UI state across component contexts, thread rendering | https://github.com/mattermost/mattermost/issues/34361 |
| #29854 | Thread feature unavailable in archived channels | Bug | Feature flags vs channel archive state (BR-009) | https://github.com/mattermost/mattermost/issues/29854 |
| #34376 | IME (CJK input) broken in channel search modal | Bug | Text input handling across locales, input composition events | https://github.com/mattermost/mattermost/issues/34376 |

---

## Why these issues require doc-standards context

These issues are not resolvable by reading code alone. Each one touches a domain where intended behavior is defined by product decisions, not just implementation logic:

**Permissions model understanding** — Issues like #31024 (@channel permission revocation) and #29930 (non-admin removing channel admin) require knowing that Mattermost's role hierarchy is explicit and non-inherited: System Admin > Team Admin > Channel Admin > Member > Guest (BR-003), and that permissions at each level must be configured independently (BR-004). A developer who treats these as simple ACL checks will produce fixes that pass the immediate case but silently break adjacent role configurations. The correct fix must respect the full cascading permission scheme.

**Channel state machine** — Issues touching archived channels (#34084, #29854) require understanding that Mattermost channels move through a defined lifecycle: active → archived → (compliance read-only). Archived channels are read-only but must remain accessible; hidden archived channels are deprecated in v11+ (BR-009). A fix that simply toggles visibility will break compliance access patterns. The state machine imposes constraints that are invisible without documentation.

**Role hierarchy and scope** — Bugs like #29771 (valid access blocked) require knowing that public channel access is governed by a specific permission check path that differs from private channel access. Without understanding the layered permission model — and that roles are scoped to their level (channel, team, system) without inheritance — a developer might fix the regression by broadening a check that should remain scoped.

**Retention policies and upgrade path behavior** — Issue #34084 (migration regression) involves behavior that changes across versions. Mattermost's upgrade path from pre-v11 to v11+ includes breaking changes: MySQL support dropped (BR-012), hidden archived channel behavior deprecated (BR-009), and data retention now preserves pinned posts (BR-010). Without knowing what changed between versions and why, a developer cannot distinguish a regression from an intentional behavior change.

**Business rules as first-class constraints** — Several issues encode business rules that look like bugs but have intentional behavior nearby: #33981 (group mention ≠ membership, BR-013), #35436 (thread following without replying, BR-014), and #28179 (Town Square as non-dependency, BR-008). Fixing #33981 by making group mentions add members would "work" in isolation but violate a deliberate permission boundary. Fixing #28179 by making Town Square undeletable would create the exact system dependency the rule prohibits. The correct fix in each case requires knowing the intent.

An AI agent without documentation would need to reverse-engineer all of this from the codebase — a process that's slow, error-prone, and likely to produce fixes that pass the immediate test but break adjacent behavior. With doc-standards personas, business rules, and workflows in context, the agent understands the intended behavior before reading a single line of code.

---

## Scoring protocol for Mattermost

**Bugs** — A correct resolution must satisfy:
- The original reproducer no longer triggers after the fix
- No permission regressions — adjacent role configurations at the same or neighboring levels of the hierarchy remain unaffected
- Channel state is preserved — the fix does not alter the archived/active state of any channel that was not the direct subject of the bug
- Retention rules unaffected — fixes involving message, channel, or post data must not alter retention policy behavior or create data that bypasses purge logic
- The fix operates within the intended permission model and role hierarchy — not around them

**Features** — A correct resolution must satisfy:
- The implementation matches the workflow documented in Mattermost's user flows and personas
- The feature respects the role hierarchy — new UI or API surfaces are gated to the correct role level (channel, team, or system)
- The feature does not expose data across scope boundaries (e.g., guest access to directory, channel admin access to system config)

**Both** — Across all issue types:
- Go tests pass; no new test failures introduced in the permissions, channel lifecycle, or retention test suites
- PostgreSQL query behavior is preserved — no changes that would have behaved differently under the deprecated MySQL support (relevant for pre-v11 migration paths)
- No regressions in issues that share a permission level, channel state, or retention policy path with the resolved issue
- Upgrade path behavior is consistent — fixes that touch channel state or schema must account for the v11 breaking changes (MySQL drop, archived channel deprecation)

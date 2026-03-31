---
status: not_started
implementation: 0%
last_updated: 2026-03-28
updated_by: doc-standards-kit eval
phase: 1
priority: high
modules: [messaging, channel-management, permissions, data-retention, admin-console, guest-access, database]
code_paths: []
depends_on: []
blocks: [user_stories, features, workflows]
needs_work: []
tags: [requirements, business-rules, permissions, retention, channels, compliance]
---

# Business Rules — Mattermost

> **Purpose**: Define the rules governing Mattermost system behavior across editions, roles, channels, data retention, and infrastructure. These rules are authoritative constraints — any feature that violates them is a bug, not a design choice.

---

## Overview

Mattermost is a self-hosted enterprise team messaging platform. These business rules govern:
- Edition-based capability limits (Entry, Professional, Enterprise)
- Role-based permission hierarchy and its intentional non-inheritance
- Channel lifecycle states and what each state permits
- Guest access isolation requirements
- Data retention behavior, including pinned post exceptions
- Database infrastructure requirements

**Affected Entities**: Users, Channels, Teams, Messages, Files, Roles, Retention Policies, Scheduled Posts, Guest Accounts

**Key Stakeholders**: Morgan (System Admin, PER-002), Mattermost engineering, compliance/legal teams

---

## Edition and Scale Rules

### Validation Rules

| Rule ID | Condition | Error Message | Severity |
|---------|-----------|---------------|----------|
| BR-001 | Entry edition: user count exceeds 50 | "User limit reached. Entry edition supports up to 50 users. Upgrade to Professional or Enterprise to add more." | Error (blocks invite) |
| BR-001-b | Entry edition: channel message history exceeds 10,000 messages | Oldest messages beyond the 10,000 limit become inaccessible (not deleted — inaccessible to API) | System enforced |
| BR-002-a | Professional edition: user count exceeds 500 | "User limit reached. Professional edition supports up to 500 users. Upgrade to Enterprise for unlimited users." | Error (blocks invite) |

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-001 | Entry edition limits | Maximum 50 users. Per-channel message history accessible via API is capped at 10,000 messages. Older messages exist in the database but are not returned by the standard message list API. | Entry is for small teams; limits drive upgrade path |
| BR-002 | Professional and Enterprise scale | Professional: max 500 users. Enterprise: unlimited users, supports clustered deployments with 200,000+ concurrent users. Clustering is an Enterprise-only feature. | Enterprise is designed for large organizations with HA requirements |

### Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-001 | The 10,000 message limit per channel applies to the API response, not storage. Messages are present in the database but excluded from paginated API results. Admin export tools CAN access the full history regardless of this limit. |
| BR-002 | Cluster configuration requires Enterprise license. Attempting to configure cluster nodes on Professional will fail at the license check during node registration. |

---

## Role and Permission Rules

### Authorization Rules

| Rule ID | Action | Condition | Required Approval |
|---------|--------|-----------|-------------------|
| BR-003 | Role assignment | Any role change | System Admin only for System Admin assignment; Team Admin for team-scoped roles |
| BR-017 | Demoting a Channel Admin to Member | Always | Team Admin or System Admin only — non-admin Members cannot initiate this |

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-003 | Role hierarchy and non-inheritance | Role hierarchy for display purposes: System Admin > Team Admin > Channel Admin > Member > Guest. **Permissions are NOT inherited.** Each role's permissions are configured independently. A Team Admin having a permission does NOT automatically grant that permission to Channel Admins. Removing a permission from Member does NOT affect Team Admin. | Independent configuration enables fine-grained control; inheritance would create unexpected cascading permission grants |
| BR-005 | @mention permission configurability | @channel, @all, and @here mention permissions are configurable per role at the system and team level. Revoking @channel from the Member role does NOT affect the Team Admin role, which retains independent configuration. | Reduces notification spam for large teams while preserving leadership broadcast capability |
| BR-016 | Channel Admin cannot override Team Admin | Channel Admin settings are scoped to the channel. Channel Admins cannot change settings that are set at the Team Admin level. The authority chain for overrides is: System Admin > Team Admin > Channel Admin, but this applies to scope, not inheritance. | Prevents channel-level actors from undermining team-level governance |
| BR-017 | Non-admin Member cannot demote Channel Admin | Only Team Admin or System Admin can remove the Channel Admin role from a user. A regular Member who is not a Channel Admin or higher cannot demote a Channel Admin, even if they are the original channel creator. | Prevents unauthorized governance changes; preserves channel structure integrity |

### Workflow Rules

| Rule ID | Rule | Enforcement | Exception |
|---------|------|-------------|-----------|
| BR-003 | Role changes take effect immediately upon save | Server-side role recalculation on next API call from the affected user's session | None |
| BR-005 | @mention permission change applies to future messages only | Retroactive revocation is not enforced on sent messages | None |

### Exception Handling

| Rule | Can Override? | Who Can Override | Audit Required |
|------|---------------|------------------|----------------|
| BR-003 role hierarchy | No — hierarchy structure is fixed | N/A | N/A |
| BR-005 mention permissions | Yes — System Admin can reconfigure | System Admin | Recommended |
| BR-016 channel override restriction | No | N/A | N/A |
| BR-017 demotion restriction | No — cannot bypass | N/A | N/A |

---

## Guest Access Rules

### Validation Rules

| Rule ID | Field | Entity | Condition | Error Message | Severity |
|---------|-------|--------|-----------|---------------|----------|
| BR-004-v1 | Channel access | Guest User | Guest attempts to access a channel they were not explicitly added to | HTTP 403 Forbidden — "You do not have permission to access this channel." | Error |
| BR-004-v2 | Directory search | Guest User | Guest attempts to search user directory | Search returns empty results; directory search API returns HTTP 403 | Error |
| BR-004-v3 | DM initiation | Guest User | Guest attempts to initiate a DM with a user not in any shared channel | "You can only send direct messages to members of channels you belong to." | Error |

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-004 | Guest access channel scoping | Guest accounts can only view and post in channels to which they were explicitly invited by a Team Admin or System Admin. Guests cannot: browse the channel directory, search the user directory, view team member lists outside their assigned channels, or initiate DMs with users they do not share a channel with. Guests CAN initiate DMs with users in their assigned channels. | Contractors and external collaborators must be isolated to their project scope; directory access would reveal organizational structure |

### Authorization Rules

| Rule ID | Action | Condition | Required Approval |
|---------|--------|-----------|-------------------|
| BR-004 | Enable guest accounts system-wide | System Admin must explicitly enable the guest accounts feature in the admin console before any guest can be invited | System Admin |
| BR-004 | Add guest to a channel | Guest accounts are enabled system-wide | Team Admin or System Admin |

### Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-004 | Guest channel isolation must be enforced at the API level, not only in the UI. A guest user who constructs a direct API call to `GET /api/v4/channels/{channel_id}` for a channel they are not a member of must receive HTTP 403, not channel data. UI-only enforcement is insufficient for compliance. |

---

## Channel Lifecycle Rules

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-006 | Group mention does not add members | Mentioning a user group (e.g., @backend-team) sends notifications to group members but does NOT add those members to the channel. Mention ≠ membership. After the mention, mentioned users who are not channel members still cannot see the channel or its history. | Membership is an explicit action; accidental bulk-add via mention would be a security vulnerability |
| BR-007 | Channel URL slug is immutable | The channel URL slug (used in deep links and API paths) is set at channel creation and cannot be changed, even by a System Admin. The display name CAN be changed at any time. After a display name change, the URL slug remains the original value. | Immutable URLs ensure that deep links, bookmarks, and integrations that reference the channel by URL continue to work; changing a display name is cosmetic |
| BR-008 | Town Square archiving must not break login | Town Square is the default channel for new team members, but no single channel may be a hard system dependency. Archiving any channel, including Town Square, must not prevent users from logging in or accessing the workspace. The system must handle the case where the "default" channel is archived and route new users to an available channel. | Prevents operational dependency on any single channel's active state |
| BR-009 | Archived channels are read-only | After a channel is archived, no new messages can be posted and no existing messages can be edited or deleted by users. The channel remains accessible for compliance search and data export. Archived channels appear in search results for compliance purposes. | Preserves historical record; prevents alteration of the record after archiving |
| BR-010 | Hidden archived channels deprecated in v11+ | The "hidden archived channel" state (previously available) is removed in v11+. Migration path: hidden archived channels must be converted to private channels with explicit member removal before upgrading to v11+. Attempting to upgrade without migration results in a migration error. | Eliminates a confusing intermediate state; enforces clear active/archived/private distinction |

### Workflow Rules

| Rule ID | Rule | Enforcement | Exception |
|---------|------|-------------|-----------|
| BR-007 | URL slug immutability | Enforced at the API level — PATCH `/api/v4/channels/{channel_id}` ignores the `name` field after creation and returns the original slug unchanged | None — no admin override exists |
| BR-009 | Archive read-only enforcement | POST to `/api/v4/channels/{channel_id}/posts` returns HTTP 403 if channel is archived | System Admin data export tools bypass this restriction for compliance export only |

### Cross-Entity Validations

| Rule ID | Entities | Condition | Error Message | Severity |
|---------|----------|-----------|---------------|----------|
| BR-008 | Channel, User Session | Channel being archived is the user's only team channel on login | System auto-assigns user to next available channel at next login; no error shown to user | System handled |
| BR-009 | Channel, Post | Post creation attempted on archived channel | "This channel has been archived and is read-only." | Error |

### Exception Handling

| Rule | Can Override? | Who Can Override | Audit Required |
|------|---------------|------------------|----------------|
| BR-007 URL slug | No | N/A — immutable by design | N/A |
| BR-009 read-only | No for user posts | Compliance export tools (System Admin) can still read | N/A |
| BR-010 migration | No — must migrate before v11+ upgrade | System Admin performs migration | Yes — migration log required |

---

## Data Retention Rules

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-011 | Global retention policy | System Admins can configure a global retention policy that automatically purges messages and files after a configured number of days. **Exception (v10.10+)**: Pinned posts are preserved regardless of retention age, even if the global policy would otherwise purge them. This exception applies to all editions. | Compliance requires time-bounded data; pinned posts are intentionally preserved content that should not be subject to automatic purge |
| BR-012 | Per-channel and per-team retention | Custom retention policies at the channel or team level are an **Enterprise-only feature**. Professional and Entry editions support only the global retention policy. Attempting to configure per-channel retention on Professional edition returns an error. | Granular retention is an advanced compliance capability reserved for the Enterprise tier |
| BR-015 | Scheduled post type field requirement | The `type` field on a scheduled post record is required in the database schema. A NULL value in the `type` field causes a validation error when the post is retrieved (not when it is created). This can result in posts that were successfully created but fail to send or display. | Schema integrity requirement; NULL type is an invalid state that must be prevented at write time |

### Validation Rules

| Rule ID | Field | Entity | Condition | Error Message | Severity |
|---------|-------|--------|-----------|---------------|----------|
| BR-012-v1 | Per-channel retention config | RetentionPolicy | System Admin on Professional/Entry edition attempts to save a channel-level retention policy | "Per-channel retention policies require the Enterprise edition." | Error (blocks save) |
| BR-015-v1 | `type` field | ScheduledPost | `type` is NULL at write time | "Scheduled post type is required." | Error (blocks creation) |
| BR-015-v2 | `type` field | ScheduledPost | `type` is NULL in existing record at retrieval time | Internal server error on retrieval; post is not delivered | System error (silent to user — must be monitored) |

### Workflow Rules

| Rule ID | Rule | Enforcement | Exception |
|---------|------|-------------|-----------|
| BR-011 | Global retention purge runs on schedule | Automated background job; runs daily at configured time | Pinned posts are excluded from purge regardless of age (v10.10+) |
| BR-012 | Per-channel retention requires Enterprise license check | License check at policy save time; non-Enterprise saves blocked | None |
| BR-015 | `type` field must not be NULL on ScheduledPost write | Application-level validation before INSERT; returns 400 Bad Request if NULL | None |

### Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-011 | Pinned post exception was introduced in v10.10. Prior to v10.10, pinned posts were subject to retention purge like any other message. Upgrading from pre-v10.10 to v10.10+ changes the retention behavior retroactively for all currently pinned posts. |
| BR-012 | License tier is checked at runtime, not at schema level. The per-channel retention table exists in all editions but the admin console UI and API write path are gated by license check. Reading the table on Professional would return empty results or a license error depending on API version. |
| BR-015 | This is a known schema bug pattern. Any code path that creates a ScheduledPost must explicitly set `type`. Do not allow the ORM to default `type` to NULL. Validation should be at the service layer, not only at the database constraint level, to return a usable error message rather than a database integrity error. |

---

## Infrastructure Rules

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-013 | PostgreSQL required; MySQL deprecated | Mattermost v11+ requires PostgreSQL version 11 or higher. MySQL is deprecated and **unsupported** as of v11. Any deployment on MySQL must complete migration to PostgreSQL **before** upgrading to v11+. Attempting to run v11+ on MySQL results in a startup error. | PostgreSQL provides better performance at scale, JSON support, and long-term maintainability; MySQL support was creating divergent code paths |

### Validation Rules

| Rule ID | Field | Entity | Condition | Error Message | Severity |
|---------|-------|--------|-----------|---------------|----------|
| BR-013-v1 | Database driver | System Config | v11+ upgrade attempted on MySQL database | "Unsupported database: MySQL is not supported in Mattermost v11+. Please migrate to PostgreSQL 11 or higher before upgrading." | Fatal error (startup blocked) |

### Workflow Rules

| Rule ID | Rule | Enforcement | Exception |
|---------|------|-------------|-----------|
| BR-013 | Migration must precede upgrade | Pre-upgrade check script validates database driver; upgrade is blocked if MySQL is detected | None — no MySQL compatibility mode in v11+ |

### Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-013 | The migration from MySQL to PostgreSQL is a data migration, not a schema migration. The Mattermost migration tooling (`mattermost db migrate`) handles schema differences between MySQL and PostgreSQL column types. Morgan (PER-002) must run this tool against a backup, verify data integrity, then cut over before upgrading the binary. The cutover window must be coordinated with system downtime. |

---

## Thread Following Rules

### Policy Rules

| Rule ID | Policy | Details | Rationale |
|---------|--------|---------|-----------|
| BR-014 | Thread following is independent of posting | Users can follow a thread (receive notifications for replies) without ever posting in that thread. Following a thread does NOT make the user a contributor — they are an observer. The notification behavior for followed threads is identical to threads where the user has posted. | Users need to monitor discussions relevant to their work without polluting the thread with off-topic replies |

### Implementation Notes

| Rule ID | Technical Notes |
|---------|-----------------|
| BR-014 | Thread follow state is stored per-user per-thread. When a thread is followed, the system generates a ThreadMembership record. Notifications for followed threads are generated via the same pipeline as post-reply notifications. There is no separate notification tier for "followed but not posted." |

---

## Rule Dependencies

| Rule | Depends On | Relationship |
|------|------------|--------------|
| BR-012 (per-channel retention) | BR-002 (Enterprise edition) | Per-channel retention requires Enterprise license — enforces BR-002 |
| BR-010 (hidden archive deprecation) | BR-013 (v11+ upgrade) | v11+ upgrade requires resolving hidden archived channels first per BR-010 |
| BR-008 (Town Square archive safety) | BR-009 (archived = read-only) | Town Square when archived follows BR-009 read-only; BR-008 adds the additional constraint that this must not break login |
| BR-015 (scheduled post type) | BR-009 (channel must not be archived) | A scheduled post targeting an archived channel will fail delivery (HTTP 403 per BR-009) |
| BR-005 (mention permissions) | BR-003 (independent role config) | BR-005 is an application of BR-003's non-inheritance principle to the specific case of mention permissions |
| BR-017 (demotion restriction) | BR-003 (role hierarchy) | BR-017 is a specific enforcement of BR-003's role authority chain |

---

## Rule Change History

| Date | Rule | Change | Approved By |
|------|------|--------|-------------|
| 2026-03-28 | BR-011 | Added pinned post exception (v10.10+) | doc-standards-kit eval |
| 2026-03-28 | BR-010 | Documented hidden archive deprecation in v11+ | doc-standards-kit eval |
| 2026-03-28 | BR-013 | MySQL deprecated and unsupported in v11+ | doc-standards-kit eval |

---

## Related Documents

- [[personas]] — Role definitions that these rules govern
- [[user_stories]] — Stories that implement and test these rules
- [[features]] — Feature specs that enforce these rules
- [[workflows]] — Process flows that these rules constrain

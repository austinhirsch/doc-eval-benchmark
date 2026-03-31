---
status: not_started
implementation: 0%
last_updated: 2026-03-28
updated_by: doc-standards-kit eval
phase: 1
priority: high
modules: [messaging, channel-management, permissions, guest-access, data-retention, search, notifications, threads, scheduled-posts, admin-console]
code_paths: []
depends_on: [personas, business_rules, user_stories]
blocks: []
needs_work: []
tags: [feature, specification, messaging, channels, permissions, retention, admin]
---

# Feature Specifications — Mattermost

> **Purpose**: Detailed functional requirements, state machines, API contracts, permission matrices, and data models for Mattermost's core feature areas.

---

## Feature: Messaging

### Summary

Mattermost's messaging system handles 1:1 direct messages, group DMs, channel messages, and thread replies. All message types share a common post data model. The system provides real-time delivery via WebSocket with REST API fallback. Message delivery is optimistic on the client side — the message appears immediately and is rolled back only if the server returns a non-2xx response.

Channel messages and thread replies are the highest-frequency operations in the system. Every performance decision must account for Jamie's thresholds (PER-001): message delivery confirmation <200ms, no silent delivery failures.

### Key Capabilities

- **Real-time delivery**: WebSocket push to all channel members within 500ms of POST confirmation
- **Optimistic UI**: Message appears in sender's view before server confirmation; rolled back on error
- **Markdown rendering**: Client-side rendering of bold, italic, code blocks, tables, links
- **@mention handling**: Individual, group, @channel, @all, @here — each governed by BR-005
- **Message threading**: Any message can become a thread root; thread replies are linked via root_id
- **Scheduled posts**: Write now, deliver later — governed by BR-015 (type field required)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-MSG-001 | Send a Message to a Channel | P1 |
| US-MSG-002 | Search Message History | P1 |
| US-MSG-003 | Schedule a Post for Future Delivery | P2 |
| US-THR-001 | Follow a Thread Without Replying | P2 |

---

## Functional Requirements

### FR-MSG-001: Post Creation

**Description**: The system must accept a new post from an authenticated user who is a member of the target channel, persist it, and broadcast it to all channel members via WebSocket.

**Trigger**: User submits message (Enter key or Send button click) in the compose area

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| channel_id | string (UUID) | Yes | Must be a channel the user is a member of |
| message | string | Yes (unless has_files=true) | 1–16,384 characters |
| root_id | string (UUID) | No | If set, must be a valid post ID in the same channel; makes this a thread reply |
| type | string | Conditional | Required for ScheduledPost; see FR-MSG-004. For regular posts, defaults to empty string |
| metadata.files | array | No | File IDs previously uploaded via /api/v4/files |

**Processing**:
1. Authenticate user session
2. Check channel membership: user must be a member of channel_id; return HTTP 403 if not
3. Check channel state: if channel is archived, return HTTP 403 (BR-009)
4. Check post permissions: if channel_id is a DM with a deactivated user, return HTTP 400
5. Validate message length: 1–16,384 characters; return HTTP 400 if violated
6. Validate root_id (if set): must exist in same channel; return HTTP 400 if not
7. Process @mentions: resolve individual, group, @channel, @all, @here per BR-005 role config
8. Persist post record with created_at timestamp (UTC)
9. Broadcast WebSocket event `posted` to all channel members
10. Trigger notification pipeline for mentions, followers, and DM recipients

**Outputs**:
| Output | Type | Description |
|--------|------|-------------|
| post | Post object | Full post record including generated ID and server timestamps |
| HTTP status | 201 Created | On success |

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| User not a member of channel | 403 | `{ "id": "api.post.create_post.forbidden.app_error" }` |
| Channel is archived | 403 | `{ "id": "api.post.create_post.archived_channel.app_error" }` |
| Message too long | 400 | `{ "id": "api.post.create_post.msg_too_long.app_error" }` |
| Invalid root_id | 400 | `{ "id": "api.post.create_post.invalid_root_id.app_error" }` |
| User deactivated | 401 | Session expiry response |

---

### FR-MSG-002: @Mention Processing

**Description**: Process @individual, @user-group, @channel, @all, and @here mentions in posts. Send notifications to mentioned users based on their role and the channel's mention permission configuration.

**Trigger**: Post creation (FR-MSG-001, step 7)

**Processing**:
1. Parse post body for @mention patterns
2. For @individual mentions: resolve username to user ID; if user is a channel member, queue notification
3. For @user-group mentions: resolve group to member list; notify all group members who are channel members; **do NOT add non-member group members to the channel** (BR-006)
4. For @channel, @all, @here: check if the post author's role has permission to use this mention type in this channel (BR-005); if permission is revoked, treat as plain text — no error, no notification
5. Queue notifications for all eligible recipients via notification pipeline

**Error Handling**:
| Condition | Response |
|-----------|----------|
| @channel used by Member with permission revoked (BR-005) | Mention treated as plain text; no notification sent; no error returned to user |
| @user-group mention where group member is not a channel member | Notification NOT sent; member NOT added to channel (BR-006); no error |
| @mention of a deactivated user | Mention treated as plain text; no notification |

---

### FR-MSG-003: Search

**Description**: Full-text search across message history for all channels the requesting user is a member of.

**Trigger**: User submits a search query

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| terms | string | Yes | 1–512 characters |
| is_or_search | boolean | No | Default false (AND search) |
| include_deleted_channels | boolean | No | Default false; true returns results from archived channels (only for the requester's previously-joined channels) |
| time_zone_offset | int | No | UTC offset in seconds for date filters |
| page | int | No | Default 0 |
| per_page | int | No | Default 60, max 200 |

**Processing**:
1. Authenticate user
2. Build channel scope: all channels the user is currently a member of + optionally archived channels per include_deleted_channels flag
3. Apply Entry edition message history limit if applicable (BR-001: effectively limits search depth per channel)
4. Submit query to search backend (Bleve or Elasticsearch)
5. Filter results to the user's channel scope (server-side, not search-engine-side — prevents information disclosure)
6. Return paginated results with match highlights

**Outputs**:
| Output | Type | Description |
|--------|------|-------------|
| posts | Post[] | Matched posts with highlight metadata |
| order | string[] | Post IDs in relevance order |
| HTTP status | 200 | Always 200 even for zero results (never 404 for "not found") |

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Search service unavailable | 503 | `{ "id": "api.post.search_posts.search.app_error" }` |
| Zero results | 200 | Empty posts object and order array |

---

### FR-MSG-004: Scheduled Post Creation

**Description**: Accept a post for future delivery and store it in the ScheduledPost table. Deliver the post at the scheduled time via background worker.

**Trigger**: User submits a scheduled post via the "Schedule message" action

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| channel_id | string (UUID) | Yes | User must be a channel member at schedule time |
| message | string | Yes | 1–16,384 characters |
| scheduled_at | int64 (Unix ms) | Yes | Must be in the future (>= now + 1 minute) |
| type | string | **Yes** | Must not be NULL or empty string (BR-015); value: `"send_draft"` |

**Processing**:
1. Validate all inputs including non-NULL type field (BR-015)
2. Check channel membership at schedule time (does NOT guarantee membership at delivery time)
3. Persist ScheduledPost record with scheduled_at (UTC)
4. Return confirmation with scheduled delivery time displayed in user's timezone

**Background delivery worker**:
1. Polls ScheduledPost table for records where scheduled_at <= now AND status = "pending"
2. For each due post: attempt to create post via FR-MSG-001
3. On success: update ScheduledPost status to "delivered", set actual_delivery_time
4. On failure (HTTP 403 — channel archived, user deactivated, etc.): update status to "failed", set error_reason, notify the original author

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Missing or NULL type field | 400 | `{ "id": "api.scheduled_post.create.type_required.app_error", "message": "Scheduled post type is required." }` (BR-015) |
| scheduled_at in the past | 400 | `{ "id": "api.scheduled_post.create.past_time.app_error" }` |
| Delivery fails (channel archived) | N/A (background) | Author notification: "Your scheduled message could not be delivered — the channel is archived." |
| Delivery fails (user deactivated) | N/A (background) | Not applicable (deactivated users' sessions terminated) |

---

## Data Model

### Primary Entities

| Entity | Role in Feature |
|--------|-----------------|
| Post | Core message record for all channel messages, DMs, thread replies |
| Channel | Target of all posts; state (active/archived) gates posting |
| ChannelMember | User's membership in a channel; required for posting |
| ThreadMembership | User's follow/reply state for a thread |
| ScheduledPost | Pending post awaiting delivery |

### Key Fields

| Entity | Field | Usage in Feature |
|--------|-------|------------------|
| Post | root_id | NULL for channel messages; set to parent post ID for thread replies |
| Post | type | Empty string for standard posts; "send_draft" for scheduled; must not be NULL in ScheduledPost |
| Post | delete_at | 0 for active posts; non-zero for soft-deleted |
| Channel | delete_at | 0 for active; non-zero for archived (BR-009) |
| ScheduledPost | type | Required; NULL type causes validation error on retrieval (BR-015) |
| ScheduledPost | scheduled_at | UTC Unix milliseconds; delivery worker compares to server clock |
| ThreadMembership | following | Boolean; true when user explicitly follows thread (BR-014) |
| ThreadMembership | has_replied | Boolean; true when user has posted in thread; independent of following |

### Relationships

```
Post ──root_id──▶ Post (parent thread)
Channel ──1:N──▶ Post
User ──N:M──▶ Channel (via ChannelMember)
Post ──1:N──▶ ThreadMembership
User ──1:N──▶ ThreadMembership
User ──1:N──▶ ScheduledPost
```

---

## State Machine: Channel

```
                   ┌──────────────────────────────────────┐
                   │                                      │
                   ▼           Team Admin /               │
             ┌──────────┐      System Admin               │
             │  ACTIVE  │──────────────────▶ ┌──────────────┐
             │          │    Archive action   │  ARCHIVED   │
             └──────────┘                    │  (read-only) │
                   │                         └──────────────┘
                   │                               │
                   │ (v10.x only)                  │ (BR-009: read-only;
                   │ Team Admin hides              │  accessible for
                   ▼                               │  compliance search)
         ┌──────────────────┐                      │
         │ HIDDEN ARCHIVED  │                      │
         │  (deprecated     │──────────────────────┘
         │   v11+ removes)  │  Migration to private channel
         └──────────────────┘  required before v11+ upgrade (BR-010)
```

Transitions:
- ACTIVE → ARCHIVED: Team Admin or System Admin; triggers read-only enforcement on all client posts; must not break login (BR-008)
- ARCHIVED → ACTIVE (unarchive): System Admin only; restores posting capability
- HIDDEN ARCHIVED → removed in v11+; must convert to private channel (BR-010) before upgrade
- No transition from ARCHIVED bypasses read-only; even System Admin cannot post to archived channel via normal API

---

## State Machine: ScheduledPost

```
┌─────────┐   schedule time arrives    ┌─────────────┐
│ PENDING │──────────────────────────▶ │  DELIVERING │
└─────────┘                            └──────┬──────┘
     │                                        │
     │ user cancels                    ┌──────┴──────┐
     ▼                                 │             │
┌──────────┐                     ┌─────────┐ ┌─────────────┐
│CANCELLED │                     │DELIVERED│ │   FAILED    │
└──────────┘                     └─────────┘ └─────────────┘
                                               (author notified;
                                                error_reason set)
```

---

## Security and Permissions: Messaging

### Role Access to Post Creation

| Role | Post to Public Channel | Post to Private Channel | Post to Archived Channel | Schedule Post |
|------|----------------------|------------------------|--------------------------|---------------|
| System Admin | Yes | Yes (if member) | No (BR-009) | Yes |
| Team Admin | Yes | Yes (if member) | No (BR-009) | Yes |
| Channel Admin | Yes | Yes (if member) | No (BR-009) | Yes |
| Member | Yes (if member) | Yes (if member) | No (BR-009) | Yes |
| Guest | Yes (assigned channels only, BR-004) | Yes (if explicitly assigned) | No (BR-009) | Yes (assigned channels) |
| Bot/Integration | Yes (if member) | Yes (if member) | No (HTTP 403) | Via API only |

### @Mention Permissions

| Mention Type | Default Permission | Configurable Per Role | Non-Inheritance (BR-003/BR-005) |
|---|---|---|---|
| @individual | All roles | No | N/A |
| @user-group | All roles | No | N/A |
| @channel | Member: Yes (default) | Yes — System/Team Admin can revoke from Member | Revoking from Member does NOT affect Team Admin |
| @all | Member: Yes (default) | Yes — System/Team Admin can revoke from Member | Same as @channel |
| @here | Member: Yes (default) | Yes — System/Team Admin can revoke from Member | Same as @channel |

---

## Performance Requirements: Messaging

| Metric | Requirement | Persona SLA Source |
|--------|-------------|-------------------|
| Message delivery confirmation (optimistic insert) | <200ms | PER-001 (Jamie) frustration threshold |
| WebSocket broadcast to channel members | <500ms | PER-001 |
| Channel switch (load channel view) | <500ms | PER-001 |
| Search results (first page) | <2 seconds | PER-001 |
| Scheduled post delivery accuracy | Within 60 seconds of scheduled_at | US-MSG-003 |

---

## Feature: Channel Management

### Summary

Channel management covers the full lifecycle of a Mattermost channel: creation, configuration, membership management, and archiving. Riley (PER-003) is the primary actor. The most critical constraint is BR-007 (URL slug immutability) which must be communicated clearly at creation time, and BR-008/BR-009 which govern archive safety.

### Key Capabilities

- **Channel creation**: Public and private, with auto-generated immutable URL slug
- **Membership management**: Invite team members and guests; multi-select invite; role assignment within channel
- **Channel configuration**: Display name (mutable), purpose, header, notification preferences
- **Archiving**: Soft-delete with read-only preservation; no login disruption (BR-008)
- **Role management within channel**: Promote/demote Channel Admin (BR-017 restriction)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-CHN-001 | Create a Channel | P1 |
| US-CHN-002 | Invite Members to a Channel | P1 |
| US-CHN-003 | Archive a Channel | P2 |

---

## Functional Requirements

### FR-CHN-001: Channel Creation

**Description**: Accept channel creation request from an authorized user, generate an immutable URL slug, persist the channel, and add the creator as Channel Admin.

**Trigger**: User submits the Create Channel form

**Inputs**:
| Input | Type | Required | Validation |
|-------|------|----------|------------|
| team_id | string (UUID) | Yes | User must be a member of this team |
| display_name | string | Yes | 1–64 characters, must contain at least one alphanumeric |
| name (URL slug) | string | Auto-generated | Lowercase, alphanumeric + hyphens only, 1–64 chars, unique per team |
| type | enum: O (public) or P (private) | Yes | |
| purpose | string | No | Max 250 characters |
| header | string | No | Max 1,024 characters |

**URL slug auto-generation rule**: `display_name.toLowerCase().replace(/[^a-z0-9-]/g, '-').replace(/-+/g, '-').trim('-').substring(0, 64)`

**Processing**:
1. Validate inputs
2. Check team membership of requester
3. Generate URL slug from display_name if not provided
4. Check slug uniqueness within the team (per-team, not global)
5. Persist Channel record with name=generated_slug, display_name=display_name
6. Create ChannelMember record for creator with SchemeAdmin=true (Channel Admin)
7. Broadcast sidebar_update WebSocket event to team members (public channels only)

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Duplicate slug in team | 400 | `{ "id": "store.sql_channel.save_channel.exists.app_error", "message": "A channel with this URL already exists." }` |
| Invalid characters after normalization (empty slug) | 400 | `{ "id": "model.channel.is_valid.2_chars.app_error" }` |

---

### FR-CHN-002: Channel Update (Display Name, Purpose, Header)

**Description**: Allow authorized users to update a channel's display name, purpose, and header. The URL slug (name field) is immutable — any attempt to change it via PATCH is silently ignored; the original slug is returned in the response.

**Trigger**: User submits the Edit Channel form

**Critical behavior** (BR-007): A PATCH to `/api/v4/channels/{channel_id}` that includes a `name` field:
- Does NOT update the channel's URL slug
- Does NOT return an error
- Returns the channel object with the original, unchanged `name` field
- The `display_name` field IS updated if included

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Non-admin member attempts to edit channel | 403 | `{ "id": "api.context.permissions.app_error" }` |

---

### FR-CHN-003: Archive Channel

**Description**: Soft-delete a channel, making it read-only and removing it from active sidebars, while preserving all content for compliance search.

**Trigger**: Team Admin or System Admin submits archive action

**Processing**:
1. Validate requester has Team Admin or System Admin role
2. Set Channel.DeleteAt = current Unix timestamp (soft delete, not hard delete)
3. Broadcast `channel_deleted` WebSocket event to all channel members
4. Remove channel from all member sidebars (client-side on receipt of WebSocket event)
5. Preserve all posts, files, and pins (content is NOT deleted)
6. If the archived channel was the user's "last viewed" channel, route user to the next available channel on next login (BR-008)

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Non-admin member attempts to archive | 403 | `{ "id": "api.context.permissions.app_error" }` |
| Channel already archived | 400 | `{ "id": "api.channel.delete_channel.deleted.app_error" }` |

---

### FR-CHN-004: Channel Role Management (Promote/Demote Channel Admin)

**Description**: Team Admin or System Admin can promote a Member to Channel Admin or demote a Channel Admin to Member. Non-admin Members cannot modify Channel Admin status.

**Trigger**: Admin selects "Make Channel Admin" or "Remove Channel Admin" from member options

**Critical constraint** (BR-017): The API endpoint `PUT /api/v4/channels/{channel_id}/members/{user_id}/schemeRoles` with `{ "scheme_admin": false }` returns HTTP 403 if the requester's role is Member (not Channel Admin, Team Admin, or System Admin).

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Non-admin Member attempts to demote Channel Admin | 403 | `{ "id": "api.context.permissions.app_error" }` |

---

## State Machine: Channel Membership

```
                                          ┌──────────────────┐
                                          │   NOT A MEMBER   │
                                          └────────┬─────────┘
                                                   │
                             Invited by Team Admin │
                             or joins public channel│
                                                   ▼
                                          ┌──────────────────┐
                  Promoted by         ┌──▶│     MEMBER       │◀──┐
                  Team Admin          │   └────────┬─────────┘   │
                                      │            │              │
                                      │    Promoted│by Team Admin │ Demoted by
                                      │    (BR-017)│              │ Team Admin
                                      │            ▼              │ (BR-017)
┌───────────────────┐                 │   ┌──────────────────┐   │
│   TEAM ADMIN      │                 │   │  CHANNEL ADMIN   │───┘
│ (Team-scoped,     │                 │   └──────────────────┘
│  can override     │                 │
│  channel settings,│                 │   Removed from channel
│  BR-016 applies)  │                 └───────────────────────▶ NOT A MEMBER
└───────────────────┘
```

---

## Security and Permissions: Channel Management

### Role Access

| Role | Create Channel | Invite to Channel | Archive Channel | Change Display Name | Change URL Slug | Promote/Demote Channel Admin |
|------|---------------|-------------------|-----------------|--------------------|-----------------|-----------------------------|
| System Admin | Yes | Yes (any) | Yes (any) | Yes | No (BR-007) | Yes |
| Team Admin | Yes | Yes (team) | Yes (team) | Yes | No (BR-007) | Yes (BR-017) |
| Channel Admin | Yes | Yes (own channel) | No | Yes (own channel) | No (BR-007) | No (BR-017) — cannot promote/demote |
| Member | Yes (default) | Yes (private channel if member) | No | No | No (BR-007) | No (BR-017) |
| Guest | No (BR-004) | No | No | No | No | No |

---

## Feature: Guest Access

### Summary

Guest accounts provide externally-isolated collaboration. Drew (PER-004) is the primary persona. Guest isolation is a hard security requirement — violations are security incidents, not UX issues. All enforcement must occur at the API layer, not UI-only.

### Key Capabilities

- **Channel-scoped visibility**: Guests see only explicitly assigned channels (BR-004)
- **No directory access**: User directory search returns HTTP 403 for guests (BR-004)
- **Restricted DM initiation**: DMs only with users who share a channel with the guest (BR-004)
- **Guest badge**: Visual indicator in member lists and DM headers
- **System Admin enable gate**: Guest accounts require explicit activation by Morgan (BR-004)

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-GST-001 | Onboard a Guest to Specific Channels | P1 |

---

## Functional Requirements

### FR-GST-001: Guest Account Enforcement

**Description**: Enforce guest access restrictions at the API layer for every request from a Guest-role session.

**Enforcement points** (all must be API-enforced, not UI-only):

| API Endpoint | Guest Behavior | HTTP Status on Violation |
|---|---|---|
| GET /api/v4/channels/{id} | 403 if guest not a member | 403 |
| GET /api/v4/users?in_team=... (directory) | Empty result set | 403 |
| POST /api/v4/direct_channels | 403 if target user not in shared channel | 403 |
| GET /api/v4/channels?team_id=... | Returns only guest's assigned channels | 200 with filtered list |
| POST /api/v4/channels/{id}/posts | 403 if guest not a member | 403 |

**Processing for directory search attempt** (BR-004):
1. Detect requesting user is Guest role
2. Return HTTP 403 with `{ "id": "api.user.get_users.permission.app_error" }`
3. Log the attempt for audit trail

**Processing for DM initiation to non-shared user** (BR-004):
1. Detect requesting user is Guest role
2. Retrieve target user ID
3. Check if target user and guest share at least one channel
4. If no shared channel: return HTTP 403 with `{ "id": "api.direct_channel.create_direct_channel.guest_restricted.app_error", "message": "You can only send direct messages to members of channels you belong to." }`

---

## Feature: Data Retention

### Summary

Mattermost's retention system automatically purges messages and files based on configured time windows. Morgan (PER-002) configures policies in the admin console. The pinned post exception (BR-011, v10.10+) and the Enterprise-only per-channel restriction (BR-012) are the two most critical behavioral boundaries an agent must know before touching any retention-related code.

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-RET-001 | Configure Global Data Retention Policy | P1 |

---

## Functional Requirements

### FR-RET-001: Global Retention Policy Enforcement

**Description**: Automatically purge messages and files older than the configured retention period. Exempt pinned posts (BR-011, v10.10+).

**Trigger**: Background job (scheduled, daily by default)

**Processing**:
1. Retrieve global retention policy (days for messages, days for files)
2. Calculate cutoff timestamp: `now - (retention_days * 86400)`
3. Query Posts table: `WHERE create_at < cutoff AND type NOT IN ('system_*') AND is_pinned = false`
4. **Pinned post exemption** (BR-011): Exclude all posts where `is_pinned = true` regardless of age
5. Soft-delete eligible posts (set delete_at = now)
6. Query FileInfo table: delete file records and storage objects for posts being purged
7. Write purge audit log entry: timestamp, messages_deleted count, files_deleted count, pinned_posts_preserved count

**Error Handling**:
| Condition | Response |
|-----------|----------|
| Database error during purge | Log error, halt purge, alert System Admin via system log |
| Storage deletion error (file already missing) | Log warning, continue purge, include in error count |

---

### FR-RET-002: Per-Channel Retention (Enterprise Only)

**Description**: Allow a custom retention policy for a specific channel or team that overrides the global policy for that scope.

**License check** (BR-012): At save time AND at purge time, verify Enterprise license. Non-Enterprise access returns HTTP 501.

**Precedence rule**: Channel-specific policy > Team-specific policy > Global policy. A channel with a 30-day policy purges at 30 days even if the global policy is 365 days.

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Non-Enterprise license | 501 | `{ "id": "ent.data_retention.custom_policy.license_missing.app_error", "message": "Per-channel retention policies require the Enterprise edition." }` |

---

## Feature: Administration and Compliance

### Summary

The admin console is Morgan's (PER-002) primary operational tool. It must load in <3 seconds, handle bulk operations in <30 seconds, and provide an auditable log of all configuration changes. LDAP sync, user management, and compliance export are the three highest-stakes functions.

### User Stories Addressed

| Story ID | Title | Priority |
|----------|-------|----------|
| US-ADM-001 | Manage User Accounts in Bulk | P1 |
| US-RET-001 | Configure Global Data Retention Policy | P1 |

---

## Functional Requirements

### FR-ADM-001: Bulk User Deactivation

**Description**: Deactivate multiple user accounts in a single operation, terminate their active sessions, and log the action.

**Trigger**: System Admin selects multiple users and clicks "Deactivate Selected"

**Processing**:
1. Validate all user IDs are valid and not the requesting admin's own account (HTTP 400 if self-deactivation attempted)
2. For each user: set Users.DeleteAt = current timestamp (soft delete), revoke all active sessions
3. Broadcast `user_updated` WebSocket event to invalidate active sessions (users receive HTTP 401 on next API call)
4. Write audit log entry per user: admin_user_id, action="deactivate", target_user_id, timestamp
5. Return batch result: list of successes and failures (already-deactivated users counted as "skipped", not error)

**Error Handling**:
| Condition | HTTP Status | Response |
|-----------|-------------|----------|
| Self-deactivation | 400 | `{ "id": "api.user.update_active.not_enable.app_error", "message": "You cannot deactivate your own account." }` |
| Already-deactivated user in batch | Skipped | Included in summary as "already inactive" |
| Batch exceeds 100 users | 400 | `{ "message": "Maximum 100 users per bulk operation." }` |

---

### FR-ADM-002: LDAP Synchronization

**Description**: Synchronize user accounts with the organization's LDAP/Active Directory server. Must complete in <5 minutes for deployments up to Enterprise scale (BR-002).

**Trigger**: Scheduled (configurable interval) or manual trigger by System Admin

**Processing**:
1. Connect to LDAP server using configured bind credentials
2. Query LDAP for all users in the configured base DN and filter
3. For each LDAP user: create Mattermost account if not exists; update attributes (email, name, department) if changed
4. Handle deactivation based on configuration: if "Sync deactivations from LDAP" is enabled, deactivate Mattermost accounts not present in LDAP result
5. Write sync log: start time, end time, users created, users updated, users deactivated, errors

**Critical behavior**: Manual deactivation by System Admin takes precedence over LDAP sync. A manually deactivated user is NOT re-activated by LDAP sync regardless of their LDAP status. (Sync log records the skip.)

**Error Handling**:
| Condition | Response |
|-----------|----------|
| LDAP server unreachable | Log error, abort sync, alert System Admin |
| Individual user sync failure | Log error for that user, continue sync for remaining users |
| Sync duration exceeds 5 minutes | Log warning; for large deployments, optimize filter and batch size |

---

### FR-ADM-003: Compliance Data Export

**Description**: Export all messages and files within a specified date range and channel scope for compliance and legal purposes. System Admin only.

**Inputs**:
| Input | Type | Required | Description |
|-------|------|----------|-------------|
| start_time | Unix timestamp | Yes | Export start date/time (UTC) |
| end_time | Unix timestamp | Yes | Export end date/time (UTC) |
| channel_ids | string[] | No | If empty, export all channels including archived |
| export_format | enum | Yes | CSV or JSON or Actiance XML |

**Critical behaviors**:
- Archived channels ARE included in compliance export (BR-009: accessible for compliance search)
- Pinned and unpinned posts are both included in export (retention purge is separate from compliance export)
- Export must complete for the full date range even if it spans the Entry edition 10,000-message-per-channel view limit (BR-001: admin export bypasses this limit)

**Performance requirement**: Export of 90 days of data for a team of 100 users must complete within 10 minutes (Morgan's time constraint per PER-002 persona).

---

## Infrastructure Requirement: Database

### FR-INF-001: PostgreSQL Version Enforcement

**Description**: Validate the database driver and version at application startup. Block startup if MySQL is detected.

**Trigger**: Application startup, before any other initialization

**Processing**:
1. Read database driver configuration
2. If driver is "mysql": log fatal error, exit with code 1, display startup error
3. If driver is "postgres": check version (`SELECT version()`)
4. If PostgreSQL version < 11: log fatal error, exit with code 1
5. If PostgreSQL version >= 11: proceed with startup

**Error Messages** (BR-013):
- MySQL detected: `"FATAL: Unsupported database driver 'mysql'. Mattermost v11+ requires PostgreSQL 11 or higher. Please migrate to PostgreSQL before upgrading."`
- PostgreSQL < 11: `"FATAL: PostgreSQL version {version} is below the minimum required version 11. Please upgrade PostgreSQL before running Mattermost v11+."`

---

## Performance Requirements

| Feature | Metric | Requirement | Source |
|---------|--------|-------------|--------|
| Messaging | Message delivery confirmation | <200ms (p95) | PER-001 frustration threshold |
| Messaging | Channel switch | <500ms | PER-001 |
| Search | First-page results | <2 seconds | PER-001 |
| Channel creation | API round-trip + sidebar update | <5 seconds | PER-003 frustration threshold |
| Member invite (single) | Confirmation + sidebar update | <15 seconds | PER-003 |
| Admin console | Initial load | <3 seconds | PER-002 frustration threshold |
| Bulk user deactivation | Complete for up to 100 users | <30 seconds | PER-002 |
| LDAP sync | Complete for up to Enterprise scale | <5 minutes | PER-002 |
| Guest initial login | Login + channel load | <10 seconds | PER-004 frustration threshold |
| Compliance export | 90 days, 100-user team | <10 minutes | PER-002 |

---

## Related Documents

- [[personas]] — Persona definitions, RBAC tables, and frustration thresholds
- [[business_rules]] — BR-001 through BR-017 enforced throughout these specs
- [[user_stories]] — Stories this feature set implements
- [[workflows]] — Operational workflows these features support

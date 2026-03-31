---
status: not_started
implementation: 0%
last_updated: 2026-03-28
updated_by: doc-standards-kit eval
phase: 1
priority: high
modules: [messaging, channel-management, guest-access, data-retention, admin-console, compliance]
code_paths: []
depends_on: [personas, business_rules]
blocks: [user_stories]
needs_work: []
tags: [requirements, workflow, messaging, channel-lifecycle, guest-onboarding, incident-response, compliance, upgrade]
---

# Workflows — Mattermost

> **Purpose**: Document end-to-end operational workflows that define how Mattermost is actually used across its primary personas, from trigger to completion.

---

## Workflow 1: Daily Messaging

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Jamie (PER-001) starts the workday and opens Mattermost |
| **End State** | Jamie has read all relevant messages, replied to what needed a reply, and has no unresolved @mentions |
| **Frequency** | Every workday (roughly 250 times/year per active user) |
| **Duration** | 5–10 minutes for morning catch-up; ongoing during work hours |
| **Business Value** | This is the core use case — async team communication replacing email. If this workflow is slow, painful, or unreliable, the platform fails for its primary user. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jamie | Reads, replies, searches, follows threads | [[personas#PER-001]] |
| Morgan | Passive (system admin responsible for search index uptime) | [[personas#PER-002]] |
| Riley | Creates channels that Jamie reads in | [[personas#PER-003]] |

### Process Diagram

```
    [JAMIE]               [MATTERMOST SYSTEM]          [TEAMMATES]
       │                         │                          │
       │  Open app               │                          │
       ▼                         │                          │
  ┌─────────┐                    │                          │
  │ Scan    │                    │                          │
  │ Unread  │──────────────────▶ │                          │
  │ Sidebar │   Load unread      │                          │
  └────┬────┘   counts + previews│                          │
       │                         ▼                          │
       │                   ┌───────────┐                    │
       │                   │ Deliver   │                    │
       │                   │ unread    │                    │
       │                   │ via WS    │                    │
       │◀──────────────────└───────────┘                    │
       │                         │                          │
       ▼                         │                          │
  ┌─────────┐                    │                          │
  │ Read    │                    │                          │
  │ Channels│                    │                          │
  └────┬────┘                    │                          │
       │                         │                          │
       │  Reply in thread        │                          │
       ▼                         │                          │
  ┌─────────┐  POST /posts       │                          │
  │ Post    │──────────────────▶ │                          │
  │ Reply   │  (optimistic       │                          │
  └────┬────┘   insert)          │ WebSocket `posted`       │
       │                         │──────────────────────────▶
       │                         │    Teammates see reply   │
       │  Search for past        │                          │
       ▼  decision               │                          │
  ┌─────────┐  GET /posts/search │                          │
  │ Search  │──────────────────▶ │                          │
  │ History │                    │ <2 second SLA            │
  └────┬────┘◀──────────────────  │                          │
       │     Relevant results     │                          │
       │                         │                          │
       │  Follow thread          │                          │
       ▼  (BR-014)               │                          │
  ┌─────────┐  POST /threads/    │                          │
  │ Follow  │  {id}/following    │                          │
  │ Thread  │──────────────────▶ │                          │
  └─────────┘                    │                          │
```

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Jamie | Opens Mattermost at start of day | Load sidebar with unread indicators per channel | Slack | If unread count is stale or wrong, Jamie misses messages |
| 2 | Jamie | Scans channel list for red dots / unread counts | Real-time unread state; accurate mention badges | Slack | False-positive unread badges desensitize Jamie to notifications |
| 3 | Jamie | Opens highest-priority channel (#incidents or @mention first) | Channel switch in <500ms | Slack | Slow channel switch breaks scanning flow |
| 4 | Jamie | Reads thread in context | Thread view without full page navigation | Slack | Threads that open in a separate panel cut Jamie's context |
| 5 | Jamie | Replies to a thread | POST /posts with root_id; optimistic insert; <200ms confirmation | Slack | Silent delivery failure means reply was never sent |
| 6 | Jamie | Searches for past decision | Full-text search across all member channels; <2s results | Slack | Search returning stale results → ask human instead |
| 7 | Jamie | Follows a thread without replying (BR-014) | ThreadMembership creation; notifications for future replies | Manual check | Without follow, Jamie either misses updates or adds noise with "+1" |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is this message a reply to an existing discussion? | Does a thread already exist on this topic? | Reply in-thread with root_id set | Post new top-level message |
| Does Jamie need to @mention a team vs. a channel? | Is the @channel permission active for Jamie's Member role? (BR-005) | Use @channel for broad broadcast | Use specific @mentions if @channel is revoked |
| Should Jamie follow this thread? | Will the thread outcome affect Jamie's work? | Follow without replying (BR-014) | Ignore and check later manually |

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Jamie | Teammates | Reply posted | WebSocket broadcast within 500ms | If WebSocket is down, teammates don't see reply in real time |
| System search | Jamie | Search results returned | API response within 2s | If search index is stale, Jamie gets wrong results and asks human |
| System notification | Jamie | Followed thread gets a new reply | Push notification | If notifications are misconfigured, Jamie misses thread updates |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-005]] | @channel/@all/@here permissions are role-configurable | Jamie's @channel attempt may silently become plain text if revoked by Morgan |
| [[business_rules#BR-006]] | Group mention does not add members | @backend-team mention notifies but doesn't add anyone to channel; Jamie's assumption may be wrong |
| [[business_rules#BR-009]] | Archived channels are read-only | Jamie cannot reply in an archived channel — input is disabled; HTTP 403 on API |
| [[business_rules#BR-014]] | Thread following ≠ posting | Jamie can follow without polluting the thread |
| [[business_rules#BR-015]] | Scheduled post type is required | If Jamie schedules a message, the type field must not be NULL — prevented at write time |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Message delivery failure | Server returns non-2xx on POST /posts | UI rolls back optimistic insert; shows "Failed to send. Retry?" | Jamie retries; if persistent, Morgan investigates |
| Search service unavailable | GET /posts/search returns 503 | UI shows "Search is temporarily unavailable. Try again." | Morgan checks search index health in admin console |
| WebSocket connection lost | Network interruption | Client reconnects automatically; unread count recalculated on reconnect | Automatic |
| Notification not received | Push notification pipeline failure | Jamie manually checks unread indicators | Morgan monitors notification delivery logs |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Message delivery confirmation | Varies by infra | <200ms (p95) | Server-side post creation latency |
| Channel switch time | Varies | <500ms | Client-side channel load measurement |
| Search response time | Varies | <2 seconds | API response time for /posts/search |
| Unread accuracy | — | 100% (no false positives) | User-reported false notifications |

### System Requirements Derived

| Requirement | Priority | User Story |
|-------------|----------|------------|
| Message delivery confirmation <200ms | Critical | [[user_stories#US-MSG-001]] |
| Channel switch <500ms | Critical | [[user_stories#US-MSG-001]] |
| Full-text search <2 seconds | Critical | [[user_stories#US-MSG-002]] |
| Thread follow without posting | High | [[user_stories#US-THR-001]] |
| Scheduled post delivery within 60s | High | [[user_stories#US-MSG-003]] |

---

## Workflow 2: Channel Lifecycle

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Riley (PER-003) identifies a need for a new communication space (new project, new topic, or team restructuring) |
| **End State** | Channel created, members invited, team is communicating, and old channels are archived when work concludes |
| **Frequency** | Channel creation: weekly. Channel archiving: monthly (project end). |
| **Duration** | Creation + invite: 2–5 minutes. Archive: <2 minutes. Full channel lifespan: days to months. |
| **Business Value** | Channel structure IS the organizational structure of team communication. Poor channel management creates noise, siloes, and information loss. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Riley | Creates, configures, and archives channels; manages membership | [[personas#PER-003]] |
| Jamie | Receives channel invite; uses the channel | [[personas#PER-001]] |
| Drew | Invited as Guest to specific channels only (if applicable) | [[personas#PER-004]] |
| Morgan | Enables guest accounts; provides compliance access to archived channels | [[personas#PER-002]] |

### Process Diagram

```
    [RILEY]              [SYSTEM]             [JAMIE/DREW]          [MORGAN]
       │                    │                      │                    │
       │ Project kicks off  │                      │                    │
       ▼                    │                      │                    │
  ┌─────────┐               │                      │                    │
  │ Create  │──────────────▶│                      │                    │
  │ Channel │  POST /channels│                      │                    │
  └────┬────┘               │                      │                    │
       │                     ▼                     │                    │
       │               ┌───────────┐               │                    │
       │               │ Generate  │               │                    │
       │               │ immutable │               │                    │
       │               │ URL slug  │               │                    │
       │               │ (BR-007)  │               │                    │
       │               └────┬──────┘               │                    │
       │                    │ sidebar_update WS     │                    │
       │◀───────────────────┘                      │                    │
       │ Channel in sidebar <5s                    │                    │
       │                    │                      │                    │
       ▼                    │                      │                    │
  ┌─────────┐               │                      │                    │
  │ Invite  │──────────────▶│                      │                    │
  │ Members │  POST /members│                      │                    │
  └────┬────┘  (batch)      │                      │                    │
       │                     │  WebSocket           │                    │
       │                     │  sidebar_update ────▶│                    │
       │                     │  <15s                │                    │
       │ Confirmation        │                      │                    │
       │◀────────────────────┘                      │                    │
       │                    │                      │                    │
       │  [PROJECT ACTIVE — weeks or months]       │                    │
       │                    │                      │                    │
       │ Project ends       │                      │                    │
       ▼                    │                      │                    │
  ┌─────────┐               │                      │                    │
  │ Archive │──────────────▶│                      │                    │
  │ Channel │  DELETE       │                      │                    │
  └────┬────┘  /channels/id │                      │                    │
       │                     │ channel_deleted WS   │                    │
       │                     │─────────────────────▶│                    │
       │                     │  Channel removed     │                    │
       │                     │  from sidebar        │                    │
       │                     │                      │                    │
       │                     │  Compliance search ─────────────────────▶│
       │                     │  still available     │  BR-009: can       │
       │                     │  for archived channel│  search archived   │
```

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Riley | Decides on channel name and visibility (public/private) | URL slug auto-generation; immutability warning shown before submit (BR-007) | Slack | Choosing wrong name at creation is permanent (BR-007) |
| 2 | Riley | Creates channel | POST /api/v4/channels; response <5s including sidebar update | Slack (with seat cost) | No seat cost anxiety in self-hosted; but creation must still be fast |
| 3 | Riley | Invites team members (up to 10 at once, batch) | POST batch members; WebSocket sidebar update per invitee | Slack | Silent invite failure means member doesn't know they were added |
| 4 | Riley | Optionally invites Drew as Guest | Guest invite flow (requires Morgan to have enabled guest accounts, BR-004) | Email | Guest isolation must be enforced at API level |
| 5 | Riley | Sets channel purpose and header | PATCH /api/v4/channels/{id} (display_name and purpose only; URL slug immutable per BR-007) | Slack | |
| 6 | Riley | Pins kickoff document or key messages | POST /api/v4/channels/{id}/pinned_posts | Slack | Pinned posts preserved from retention purge (BR-011, v10.10+) |
| 7 | Team | Works in the channel (weeks/months) | All messaging features | — | — |
| 8 | Riley | Archives channel when project ends | DELETE /api/v4/channels/{id} (soft delete); channel becomes read-only (BR-009) | Slack | Risk of archive breaking something (BR-008 must hold) |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Public vs. private channel? | Is the topic company-wide or project-specific? | Create as Public (O type) | Create as Private (P type) — only invited members can see it |
| Invite Drew as Guest? | Is this project a contractor engagement? Guest accounts enabled by Morgan? | Invite with Guest role; select specific channels (BR-004) | Do not extend a guest invite |
| Archive or keep active? | Is posting activity in the last 30 days zero? | Archive the channel | Keep active |
| Hidden archived channel exists before v11+ upgrade? | Pre-upgrade check detects hidden archived channels | Run migration to convert to private channel (BR-010) before upgrading | Upgrade is blocked |

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Riley | Team members | Channel created + invite sent | WebSocket sidebar_update event | Silent invite failure = member doesn't see channel |
| Riley | Morgan | Guest account setup needed | Riley requests Morgan enable guest accounts | Delay if Morgan isn't responsive; Drew's start is blocked |
| Riley | Morgan | Channel archived | Archive completed | Morgan must still be able to search archived channels for compliance (BR-009) |
| Riley | Drew | Guest invite accepted | Email registration link | Expired invite link (72h) blocks Drew's onboarding |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-007]] | Channel URL slug immutable after creation | Riley must choose the right name at creation; slug shown as read-only in any subsequent edit |
| [[business_rules#BR-008]] | Archive must not break login | Riley can safely archive Town Square; system handles routing new users |
| [[business_rules#BR-009]] | Archived channels are read-only | Members can read history but cannot post; Morgan can compliance-search |
| [[business_rules#BR-010]] | Hidden archived channels deprecated v11+ | Any existing hidden archived channels must be migrated before v11+ upgrade |
| [[business_rules#BR-011]] | Pinned posts preserved from retention | Riley's pinned kickoff doc survives global retention purge |
| [[business_rules#BR-004]] | Guest access is channel-scoped | Drew only sees the channels Riley explicitly invited them to |
| [[business_rules#BR-017]] | Member cannot demote Channel Admin | Riley's governance over the channel is protected |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Channel creation fails (duplicate slug) | Name collision with existing channel | Riley chooses a different name; auto-suggest alternate slug in UI | Riley |
| Invite fails silently | Network timeout during member add | UI must show error; Riley retries; system must not leave partial state | Riley + system |
| Archive breaks member login (BR-008 violation) | Bug — default channel archived AND routing not implemented | Morgan investigates; unarchive via API if needed | Morgan (System Admin) |
| Hidden archived channel blocks v11+ upgrade (BR-010) | Pre-upgrade check detects legacy state | Morgan runs migration tool; converts to private channel | Morgan |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Channel creation time | Varies | <5 seconds | Time from POST submit to sidebar appearance |
| Invite success rate | — | 100% | Track invite API success/failure rate |
| Archive-caused login failures | — | 0 | Monitor login errors correlated with archive events |
| Channels archived at project close | — | 100% within 1 sprint of project end | Manual audit or channel activity monitoring |

---

## Workflow 3: Guest Onboarding

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | A contractor (Drew, PER-004) is brought into a project and needs Mattermost access |
| **End State** | Drew is logged in, sees exactly the assigned project channels, cannot see anything else, and can collaborate in those channels |
| **Frequency** | As needed — typically when a new contractor engagement begins (multiple times per year per team) |
| **Duration** | Morgan enables feature: 5 minutes (one-time). Riley invites: 2 minutes. Drew onboards: <10 minutes from invite to first message. |
| **Business Value** | External collaboration without security regression. Replacing email threads improves project velocity. Guest isolation (BR-004) is the core compliance requirement. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Morgan | Enables guest accounts system-wide (one-time prerequisite) | [[personas#PER-002]] |
| Riley | Invites Drew with Guest role; configures channel access | [[personas#PER-003]] |
| Drew | Registers, logs in, uses assigned channels | [[personas#PER-004]] |

### Process Diagram

```
    [MORGAN]            [RILEY]             [DREW]              [SYSTEM]
       │                   │                  │                     │
       │ Enable guest       │                  │                     │
       │ accounts in       │                  │                     │
       ▼ admin console     │                  │                     │
  ┌─────────┐              │                  │                     │
  │ Enable  │─────────────────────────────────────────────────────▶ │
  │ Guests  │  (one-time)  │                  │    Config saved      │
  └─────────┘              │                  │                     │
       │                    │                  │                     │
       │                    │ Invite Drew       │                     │
       │                    ▼ (Guest role)     │                     │
       │               ┌─────────┐             │                     │
       │               │ Invite  │────────────────────────────────▶  │
       │               │ Guest   │  channel scope set (BR-004)       │
       │               └────┬────┘             │                     │
       │                    │                  │  Invite email        │
       │                    │                  │◀────────────────────  │
       │                    │                  │                     │
       │                    │                  ▼                     │
       │                    │             ┌─────────┐               │
       │                    │             │ Drew    │               │
       │                    │             │ Clicks  │               │
       │                    │             │ Email   │               │
       │                    │             │ Link    │               │
       │                    │             └────┬────┘               │
       │                    │                  │  Register/login     │
       │                    │                  ▼                     │
       │                    │             ┌─────────┐  Load channels  │
       │                    │             │ Login   │────────────────▶│
       │                    │             │ <10s    │◀────────────────│
       │                    │             │         │  Only assigned   │
       │                    │             └────┬────┘  channels shown  │
       │                    │                  │       (BR-004)       │
       │                    │                  │                     │
       │                    │                  ▼                     │
       │                    │             ┌─────────┐               │
       │                    │             │ Drew    │               │
       │                    │             │ Posts   │               │
       │                    │             │ in      │               │
       │                    │             │ project │               │
       │                    │             │ channel │               │
       │                    │             └─────────┘               │
```

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Morgan | Enables guest accounts in Admin Console > Authentication > Guest Access | Toggle in admin console; takes effect immediately | Manual email / not applicable | One-time setup; but Morgan must remember to do this before the first contractor invite |
| 2 | Riley | Opens "Invite People" for the team | Invite dialog with Role selector (Member / Guest) | Email invite | Riley must select "Guest" explicitly — default is Member |
| 3 | Riley | Selects Drew's email, sets role=Guest, selects #project-aurora and #project-aurora-design | Multi-select channel picker appears when Guest role is selected | None | Riley needs visual confirmation of exactly which channels Drew will see |
| 4 | System | Sends invite email to Drew's address | Invite email with registration/login link | — | Invite email must not go to spam; link expires after 72 hours |
| 5 | Drew | Clicks invite link and registers (or logs in if existing account) | Registration flow (first-time) or login (repeat) | — | First-login must complete in <10s; confusing auth flow = blocked Day 1 |
| 6 | System | Loads Drew's workspace | Sidebar shows ONLY #project-aurora and #project-aurora-design | — | No race condition where all channels flash then filter |
| 7 | Drew | Posts first message in #project-aurora | Standard message compose | — | Drew should not be able to see or post in any channel outside their assignment |
| 8 | Riley | Verifies Drew's access in Team Settings > Members | Drew listed as Guest with channel scope shown | — | Riley needs a way to audit Drew's access without logging in as Drew |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Have guest accounts been enabled? | Morgan has toggled guest access in admin console | Proceed with invitation | Riley sees "Guest accounts are not enabled" error; must contact Morgan |
| Is Drew's invite link expired (>72 hours)? | Drew clicks link after 72 hours | Error shown; Riley re-sends invite | Drew registers successfully |
| Does Drew's access look correct? | Riley reviews Guest member list | Onboarding complete | Riley adjusts channel assignments; re-invites if needed |

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Morgan | Riley | Guest accounts enabled (one-time) | Morgan notifies Riley (via Mattermost, email, or verbal) | Riley attempts invite before Morgan enables — fails with confusing error |
| Riley | Drew | Invite email sent | SMTP delivery to Drew's email address | Invite goes to spam; Drew's onboarding is blocked |
| Drew | Riley | Drew is logged in and confirms access | Drew messages Riley in #project-aurora | If Drew cannot see the channel, they email Riley — defeating the purpose |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-004]] | Guest access: specific channels only, no directory, no arbitrary DM | Core constraint of this entire workflow; every step either supports or verifies this rule |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Guest accounts not enabled | Riley invites with Guest role when Morgan hasn't enabled it | UI shows clear error with instruction: "Guest accounts are not enabled. Contact your System Admin." | Morgan enables; Riley retries |
| Invite link expired | Drew clicks link >72 hours after it was sent | "This invite link has expired" page; Riley re-sends | Riley |
| Drew sees channels they shouldn't | BR-004 enforcement bug — API not enforcing channel scope | Security incident. Morgan audits Drew's sessions; deactivates account. Investigation required. | Morgan |
| Drew cannot see assigned channels | Invite flow bug — channel not attached to guest invite | Riley removes and re-invites Drew with explicit channel selection | Riley + support |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Time from invite sent to Drew first message | — | <60 minutes | Timestamp delta between invite email send and first post |
| Guest channel isolation violations | — | 0 | Security audit log; API access attempts to non-assigned channels |
| Invite delivery success rate | — | 99%+ | Email delivery receipts |
| Guest account deactivation at project end | — | 100% within 24h | Audit review of guest accounts vs. active projects |

---

## Workflow 4: Incident Response

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | An automated alert fires (PagerDuty, monitoring tool) and posts to #incidents, OR a team member spots a production issue |
| **End State** | Incident is resolved, timeline is documented in the channel thread, Morgan has exported the log for post-mortem |
| **Frequency** | Variable — critical incidents: monthly. Minor alerts: daily. |
| **Duration** | Acknowledgment: <5 minutes. Resolution: minutes to hours. Post-mortem export: within 24h of resolution. |
| **Business Value** | MTTR (mean time to resolve) is the most business-critical metric affected by this platform. Communication delays in Mattermost directly add to MTTR. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Jamie | On-call responder; reads alert, acknowledges, coordinates in thread | [[personas#PER-001]] |
| Morgan | Exports incident logs after resolution for post-mortem and compliance | [[personas#PER-002]] |
| Riley | May create ad-hoc incident channel for major incidents | [[personas#PER-003]] |
| Bot/Integration | Posts the initial alert from PagerDuty/monitoring to #incidents | [[personas#PER-005]] |

### Process Diagram

```
  [BOT/INTEGRATION]     [JAMIE]            [TEAM]            [MORGAN]
         │                 │                  │                  │
   Alert fires             │                  │                  │
         ▼                 │                  │                  │
    ┌─────────┐            │                  │                  │
    │ POST to │            │                  │                  │
    │#incidents│──────────▶│                  │                  │
    │  webhook │  WS push  │                  │                  │
    └─────────┘            │                  │                  │
                           ▼                  │                  │
                      ┌─────────┐             │                  │
                      │ Sees    │             │                  │
                      │ alert   │             │                  │
                      │ <200ms  │             │                  │
                      └────┬────┘             │                  │
                           │ ACK reply        │                  │
                           ▼ (in thread)      │                  │
                      ┌─────────┐  WS push    │                  │
                      │ Post    │────────────▶│                  │
                      │ ACK     │             │                  │
                      └────┬────┘             │                  │
                           │                  │                  │
                           │  Ongoing thread  │                  │
                           ▼  discussion      │                  │
                      ┌─────────┐  WS push    │                  │
                      │ Thread  │────────────▶│                  │
                      │ updates │             │                  │
                      └────┬────┘             │                  │
                           │  Incident        │                  │
                           │  resolved        │                  │
                           ▼                  │                  │
                      ┌─────────┐             │                  │
                      │ Post    │             │                  │
                      │ "RESOLVED"│            │                  │
                      └─────────┘             │                  │
                                              │                  │
                                              │ Export log       │
                                              │──────────────────▶
                                              │  Compliance      │
                                              │  export +        │
                                              │  audit log       │
```

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Bot | Posts alert to #incidents via incoming webhook | Webhook endpoint accepts POST; message rendered in channel | PagerDuty → Slack | Webhook POST to an archived channel returns HTTP 403 (BR-009) — must ensure #incidents is always active |
| 2 | Jamie | Receives notification (push or desktop) within 5 seconds of alert | Push notification pipeline; mobile and desktop | PagerDuty + Slack | Notification delivered to wrong device or silently dropped = missed acknowledgment |
| 3 | Jamie | Opens #incidents and reads alert | Channel load in <500ms; alert visible without scrolling | Slack | Slow channel load during incident adds to MTTR |
| 4 | Jamie | Posts acknowledgment in thread (root_id = alert message ID) | Thread reply with optimistic insert, <200ms confirmation | Slack | Message delivery failure during incident is unacceptable |
| 5 | Team | Joins thread; multiple team members post updates, share runbook links | Thread follows all active contributors; followers added via BR-014 | Slack | Multiple team members replying creates notification avalanche if @here is over-used |
| 6 | Jamie | Searches for runbook in message history | Full-text search; <2s results | Slack | Search returning stale results during incident forces manual runbook lookup |
| 7 | Jamie | Resolves incident; posts "RESOLVED" to thread | Standard thread reply | Slack | |
| 8 | Morgan | Exports incident channel messages for post-mortem and compliance | Compliance export (date range; includes #incidents) | N/A (new capability) | Export must capture the entire thread including system messages from the bot |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Does this need a dedicated incident channel? | Is this a P1 incident involving multiple teams? | Riley creates #incident-[date] channel; all coordination moves there | Continue in #incidents thread |
| Has Jamie found the runbook via search? | Search returns relevant result in <2s | Jamie uses runbook directly | Jamie asks team, adding to resolution time |
| Should non-responders follow the thread? | Will the incident outcome affect their work? | Follow thread without replying (BR-014) | Ignore; risk of missed context |

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Bot/monitoring system | Jamie (on-call) | Alert fires | WebSocket push + push notification | If push notification fails, Jamie doesn't know about the incident |
| Jamie | Team | ACK posted in thread | WebSocket broadcast | If WebSocket is degraded, team doesn't see the ACK |
| Jamie | Morgan | Incident resolved | Verbal or message to Morgan | Morgan may not know to export until days later; data may age near retention threshold |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-009]] | Archived channels are read-only; HTTP 403 on POST | #incidents must NEVER be archived — bot posts would fail with 403 |
| [[business_rules#BR-014]] | Thread following ≠ posting | Team members can follow the incident thread without cluttering it |
| [[business_rules#BR-015]] | Scheduled post type required | Not directly relevant during incidents; no scheduled posts in this workflow |
| [[business_rules#BR-005]] | @here permissions configurable per role | Overuse of @here in #incidents creates notification fatigue; Morgan can restrict |
| [[business_rules#BR-011]] | Pinned posts preserved from retention | Pinning key incident runbook links preserves them from retention purge |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Bot fails to post alert (channel archived) | #incidents was accidentally archived | Morgan unarchives via System Admin API; bot retries webhook | Morgan (immediate) |
| Jamie's notification is delayed/missing | Push notification pipeline failure | Jamie checks Mattermost directly; Morgan investigates notification service | Morgan |
| Message delivery failure during incident | Server 5xx on POST /posts | Client retries with exponential backoff; Jamie sees "Retry?" option | Automatic retry; Morgan investigates if persistent |
| Search returns stale results for runbook lookup | Search index lag | Jamie uses bookmark or asks team; Morgan triggers re-index after incident | Morgan (post-incident) |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Time to acknowledgment (alert → ACK post) | — | <3 minutes | Timestamp delta: bot post → Jamie's thread reply |
| Message delivery time during incident | — | <200ms | Server-side post creation latency |
| Notification delivery to on-call device | — | <5 seconds | Push notification delivery timestamp |
| Post-mortem export completion | — | Within 24h of incident resolution | Compliance export audit log |

---

## Workflow 5: Compliance Audit

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Legal or compliance team requests a data export for a specific date range (audit, litigation hold, or regulatory inspection) |
| **End State** | Morgan has exported the requested messages and files, delivered the export to the legal team, and the audit log records the export event |
| **Frequency** | Quarterly scheduled audits + ad-hoc requests (~4–8/year) |
| **Duration** | 30 minutes from request to export delivery (90 days of data, 100-user team target: <10 minutes for export generation) |
| **Business Value** | Compliance failures are the most severe consequence of a messaging platform choice. This workflow is the reason the company chose self-hosted Mattermost over SaaS. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Morgan | Configures retention, performs export, delivers to legal team | [[personas#PER-002]] |
| Legal/Auditor | Requests the export; receives the file | External actor |

### Process Diagram

```
    [LEGAL/AUDITOR]       [MORGAN]               [SYSTEM]
           │                  │                      │
    Audit request             │                      │
    (date range +             │                      │
     channel scope)           │                      │
           │                  │                      │
           ▼                  │                      │
      ┌─────────┐             │                      │
      │ Request │────────────▶│                      │
      │ from    │             │                      │
      │ Legal   │             │                      │
      └─────────┘             │                      │
                              ▼                      │
                         ┌─────────┐                 │
                         │ Navigate│                 │
                         │ to      │                 │
                         │ Compliance               │
                         │ Export  │                 │
                         └────┬────┘                 │
                              │                      │
                              │ Set date range +     │
                              │ channel scope        │
                              ▼                      │
                         ┌─────────┐  POST /export   │
                         │ Submit  │────────────────▶│
                         │ Export  │                 │ Generate export
                         └────┬────┘                 │ (includes archived
                              │                      │  channels, BR-009)
                              │  Export ready        │
                              │◀────────────────────  │
                              ▼                      │
                         ┌─────────┐                 │
                         │Download │                 │
                         │ File    │                 │
                         │(CSV/JSON│                 │
                         │/Actiance│                 │
                         └────┬────┘                 │
                              │                      │
                              │ Deliver to legal     │
                              ▼                      │
                         ┌─────────┐                 │
                         │ Audit   │                 │
                         │ log     │                 │
                         │ entry   │                 │
                         └─────────┘                 │
```

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Legal | Requests export with specific parameters | Morgan receives the request (email or verbal) | Slack SaaS export request process | Self-hosted = Morgan fully controls the export; no vendor intermediary |
| 2 | Morgan | Verifies retention policy covers the requested date range | Admin Console > Compliance > Data Retention (BR-011, BR-012) | Admin console | If retention purged messages before the export request, data is gone |
| 3 | Morgan | Navigates to Admin Console > Compliance > Export | Export form with date pickers and channel selector | N/A | Admin console must load in <3s (PER-002 threshold) |
| 4 | Morgan | Sets start_time, end_time, channel scope (or all), export format | Date/time pickers, channel multi-select, format dropdown | — | Ambiguous timezone handling causes export to miss messages near the date boundary |
| 5 | System | Generates export | Background job; queries Posts, FileInfo; includes archived channels per BR-009 | — | Export generation >10 minutes for 90-day/100-user scope = Morgan misses the meeting |
| 6 | Morgan | Downloads export file | File download from admin console | — | Partial or corrupt export file = legal liability; worse than a slow export |
| 7 | Morgan | Delivers export to legal team | External file transfer (not via Mattermost) | — | |
| 8 | System | Writes audit log entry | Compliance audit log records: Morgan's user ID, export parameters, timestamp, file hash | — | Morgan needs this log to demonstrate chain of custody to auditors |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is the requested date range within the retention policy window? | Retention policy is configured; purge has run | Export will capture all messages in that range | Purged messages cannot be recovered; Morgan informs legal team of the retention policy |
| Is per-channel retention required? (BR-012) | Enterprise edition AND specific channel has different retention schedule | Morgan checks channel-specific policy before confirming export completeness | Global policy applies uniformly |
| Is the export format compatible with the auditor's tooling? | Auditor specifies format preference | Select matching format (CSV, JSON, Actiance XML) | Default to CSV |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-009]] | Archived channels accessible for compliance search | Morgan CAN export #project-alpha even after Riley archived it |
| [[business_rules#BR-011]] | Global retention purges messages/files; pinned posts preserved (v10.10+) | Messages older than retention window are gone; pinned posts are still in the database and in export |
| [[business_rules#BR-012]] | Per-channel retention: Enterprise only | On Professional, all channels use global retention — simple export scope. On Enterprise, per-channel policies may mean different channels have different retention windows |
| [[business_rules#BR-001]] | Entry edition: 10,000 message limit per channel for API | Admin export bypasses this limit — Morgan gets the full history regardless of edition |
| [[business_rules#BR-013]] | PostgreSQL required v11+ | Export queries rely on PostgreSQL; Morgan must have completed migration before upgrade |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Requested data was purged by retention policy | Retention period shorter than the audit request date range | Morgan informs legal team; provides retention policy documentation showing data was legitimately purged; cannot recover | Morgan + Legal |
| Export fails or produces corrupt file | System error during export generation | Morgan retries; if persistent, checks server logs; escalates to Mattermost support | Morgan |
| Export takes >10 minutes | Large volume or database performance issue | Morgan runs export during off-hours; delivers next business day | Morgan |
| Auditor requests format Mattermost doesn't support | Auditor needs proprietary format | Morgan exports as Actiance XML (most compatible) and provides format documentation | Morgan + Legal |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Export generation time (90 days, 100 users) | — | <10 minutes | Export job duration in audit log |
| Export delivery accuracy | — | 100% (no missing messages in date range) | Cross-reference message count vs. export count |
| Audit log completeness | — | 100% (every export recorded) | Audit log entries vs. export requests |
| Compliance violation count | — | 0 per year | Legal team report |

---

## Workflow 6: System Upgrade (to v11+)

### Overview

| Property | Value |
|----------|-------|
| **Trigger** | Morgan (PER-002) plans an upgrade to Mattermost v11+ (new major version) |
| **End State** | Mattermost is running on v11+, all data is intact, all permissions are verified, PostgreSQL migration is complete, and no users are experiencing access issues |
| **Frequency** | Major version upgrade: 1–2 times per year |
| **Duration** | Planning: 1 week. Maintenance window: 2–4 hours. Verification: 1–2 hours post-upgrade. |
| **Business Value** | Staying on supported versions ensures security patches apply and compliance tooling remains functional. Failed upgrades can cause hours of downtime. |

### Actors

| Actor | Role in Process | Persona |
|-------|-----------------|---------|
| Morgan | Plans, executes, and verifies the upgrade | [[personas#PER-002]] |
| Jamie | Passive — must experience zero disruption (the "it just worked" test) | [[personas#PER-001]] |

### Detailed Steps

| # | Actor | Action | System Support | Current Tool | Pain Point |
|---|-------|--------|----------------|--------------|------------|
| 1 | Morgan | Reviews v11+ release notes; identifies breaking changes | External documentation | Release notes | BR-013 (PostgreSQL required) and BR-010 (hidden archive deprecation) are the two critical breaking changes |
| 2 | Morgan | Checks current database: is it PostgreSQL? Version >= 11? | `SELECT version()` | DB admin | If MySQL detected at startup of v11+, fatal error; must migrate first (BR-013) |
| 3 | Morgan | If on MySQL: runs `mattermost db migrate` to PostgreSQL | Migration tool included in Mattermost CLI | DB admin + migration scripts | Migration must run against a backup first; cutover requires downtime window |
| 4 | Morgan | Checks for hidden archived channels | Pre-upgrade check tool | Admin console | Hidden archived channels must be converted to private channels before v11+ (BR-010) |
| 5 | Morgan | If hidden archived channels exist: runs `mattermost db migrate hidden-archived` | Migration tool | Admin console | If skipped, upgrade is blocked with explicit error |
| 6 | Morgan | Backs up PostgreSQL database | `pg_dump` | Cron/manual | Without backup, a failed upgrade means data loss |
| 7 | Morgan | Schedules maintenance window (low-traffic time based on usage metrics) | Usage analytics in admin console | Calendar + guesswork | Wrong window choice = disruption to active users |
| 8 | Morgan | Runs upgrade (replaces binary or updates container image) | Mattermost upgrade process | Docker/k8s/binary replacement | Startup fails on wrong database driver (BR-013) |
| 9 | System | Startup validates database driver and version | Startup check per FR-INF-001 | — | If MySQL detected: fatal error logged, process exits with code 1 |
| 10 | Morgan | Verifies post-upgrade: permissions intact, channels accessible, guest accounts working | Admin console checks; test login as each role type | Manual checks | Role permission changes between versions can silently affect Guest isolation (BR-004) |
| 11 | Morgan | Verifies Jamie can log in and message; verifies Drew cannot access unauthorized channels | Test user sessions | Manual | The "it works for users" check is separate from "the server started" check |

### Decision Points

| Decision | Condition | Yes Path | No Path |
|----------|-----------|----------|---------|
| Is the current database MySQL? | `SHOW variables LIKE 'version'` or driver config | Must migrate to PostgreSQL before upgrade (BR-013) | PostgreSQL confirmed; check version |
| Is PostgreSQL version >= 11? | `SELECT version()` | Proceed | Upgrade PostgreSQL first; then upgrade Mattermost |
| Are there hidden archived channels? | Pre-upgrade check tool output | Run `mattermost db migrate hidden-archived`; confirm before proceeding (BR-010) | No hidden archived channels; proceed |
| Did startup succeed? | Mattermost process started + health check returns 200 | Proceed to verification | Check server logs; likely BR-013 or migration issue |

### Handoff Points

| From | To | Trigger | Current Method | Risk |
|------|----|---------|----------------|------|
| Morgan | Users (Jamie, Riley, Drew) | Maintenance window notification | In-app banner + email | Insufficient notice = users in the middle of critical work during downtime |
| Morgan | Legal/compliance | Post-upgrade verification | Morgan notifies compliance that system is back up | Compliance monitoring may need to be paused and re-verified post-upgrade |

### Business Rules Applied

| Rule ID | Rule | Impact on Workflow |
|---------|------|-------------------|
| [[business_rules#BR-013]] | PostgreSQL required v11+; MySQL unsupported | Migration MUST precede upgrade; startup is blocked on MySQL |
| [[business_rules#BR-010]] | Hidden archived channels deprecated v11+ | Pre-upgrade migration MUST convert hidden archived to private channels |
| [[business_rules#BR-008]] | Archive must not break login | Post-upgrade verification must confirm archived Town Square (if applicable) does not block login |
| [[business_rules#BR-004]] | Guest isolation | Post-upgrade verification must confirm Drew still cannot access unauthorized channels |
| [[business_rules#BR-012]] | Per-channel retention: Enterprise only | Post-upgrade verification: if edition changed during upgrade, per-channel retention policies must still be active on Enterprise |

### Exception Handling

| Exception | Trigger | Resolution | Owner |
|-----------|---------|------------|-------|
| Startup blocked — MySQL detected (BR-013) | Attempted v11+ startup on MySQL database | Roll back binary; run MySQL → PostgreSQL migration; retry upgrade | Morgan |
| Upgrade blocked — hidden archived channels (BR-010) | Pre-upgrade check detects legacy channel state | Run `mattermost db migrate hidden-archived`; verify conversion; re-run upgrade | Morgan |
| Startup fails — unknown error | Server log shows error at startup | Restore from backup taken in step 6; investigate before retrying | Morgan |
| Post-upgrade: Guest can access unauthorized channel | BR-004 regression introduced in new version | Block guest account immediately (Morgan deactivates Drew); file bug; block deployment; rollback | Morgan |

### Metrics

| Metric | Current | Target | How Measured |
|--------|---------|--------|--------------|
| Upgrade maintenance window duration | — | <4 hours | Start/end timestamps in maintenance log |
| Post-upgrade verification pass rate | — | 100% (all checks pass before opening to users) | Verification checklist |
| User-reported access issues within 24h of upgrade | — | 0 | Support ticket monitoring |
| Migration errors (MySQL → PostgreSQL) | — | 0 data loss | Row count comparison pre/post migration |

---

## Related Documents

- [[personas]] — Actors in each workflow
- [[business_rules]] — Rules governing each workflow step
- [[user_stories]] — Stories derived from workflow analysis
- [[features]] — Feature specs that implement workflow steps

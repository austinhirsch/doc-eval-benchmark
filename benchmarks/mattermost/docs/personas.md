---
status: not_started
implementation: 0%
last_updated: 2026-03-28
updated_by: doc-standards-kit eval
phase: 1
priority: high
modules: [messaging, channel-management, admin-console, guest-access]
code_paths: []
depends_on: []
blocks: [user_stories]
needs_work: []
tags: [requirements, personas, users]
---

# User Personas — Mattermost

> **Purpose**: Define the primary users of Mattermost, their goals, pain points, usage patterns, and permission boundaries to guide feature development and AI-assisted implementation decisions.

---

## Why Personas Matter

- **Focus development** on real user needs, not assumptions about enterprise messaging
- **Enforce permission boundaries** — every story must be validated against the persona's RBAC level before build
- **Calibrate performance SLAs** per persona, since the same 2-second load is fine for Morgan's weekly admin console but catastrophic for Jamie mid-incident
- **Prevent ghost features** — Drew's guest constraints are easy to violate accidentally; this doc prevents that
- **Align incident response design** — the system's most critical workflow (incident response) requires all 4 personas acting in sequence

---

## Primary Personas

### PER-001: Jamie — Software Engineer (Member)

**ID**: PER-001
**Role**: Software Engineer
**System Role**: Member (default role after team join)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 25–40 |
| Tech Comfort | High |
| System Usage | All day, every workday (primary async communication tool) |
| Primary Device | Desktop (macOS/Linux), mobile for after-hours on-call |

#### Goals

1. **Primary Goal**: Stay in the flow of team communication without switching contexts — read relevant messages, post updates, and find answers without leaving the keyboard
2. **Secondary Goal**: Surface the right information at the right time: threads they should follow, mentions they need to act on, search results that answer questions before asking them
3. **Hidden Goal**: Leave a searchable trace of decisions — architectural choices, incident timelines, and PR discussions need to be findable six months from now when they have no memory of them

#### Pain Points

1. Search that returns stale or irrelevant results forces Jamie to ask a human — defeats the purpose of async communication and slows down the team
2. Notification noise: @channel pings on non-urgent messages train Jamie to ignore notifications, which means real pages get missed during incidents
3. Thread vs. top-level ambiguity — when a conversation spans both, Jamie loses track of where the canonical answer landed

#### Quote

> "If I have to ask someone where the information is, search is broken."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Post message to channel | Dozens/day | Critical | Slack / email |
| Read and reply to threads | Continuously | Critical | Slack |
| Search message history | Multiple/day | High | Slack / Google |
| Mention teammates | Multiple/day | High | Slack |
| Switch between channels | Dozens/day | High | Slack |
| Follow a thread without replying | Several/week | Medium | Slack |
| Schedule a post for off-hours | Occasionally | Low | Slack / calendar |

#### Permissions (RBAC)

Role: **Member**. Per BR-003, permissions are NOT inherited — each is configured independently.

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Post messages to public channels | Yes | No | Can be revoked by Channel Admin |
| Post messages to private channels | Yes (if member) | No | |
| Use @mention for individuals | Yes | No | |
| Use @channel / @all / @here | Configurable | No | BR-005: Team Admin can revoke from Members without affecting Team Admins |
| Create public channels | Yes (default) | No | System Admin can restrict |
| Create private channels | Yes (default) | No | System Admin can restrict |
| Archive channels | No | — | Team Admin or System Admin only |
| Invite users to team | No | — | Team Admin or System Admin only |
| Invite users to private channel | Yes (if already a channel member) | No | |
| Access admin console | No | — | System Admin only |
| Configure retention policies | No | — | System Admin only (BR-012: per-channel retention is Enterprise only) |
| Remove channel admins | No | — | BR-017: only Team Admin or System Admin |
| View guest user directory | No | — | Guests cannot search directory; Members can see team members |
| Follow threads without posting | Yes | No | BR-014 |
| Schedule posts | Yes | No | BR-015: `type` field required in schema |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which channel to post a message in | Dozens/day | Channel purpose, current members, public vs. private | Information siloed, wrong people notified, duplicate discussion threads | Memory + channel list scan |
| Thread reply vs. new top-level message | Multiple/day | Whether the discussion is already in flight, whether the audience is the same | Fragmented conversation; key decisions buried in threads nobody is following | Judgment call |
| Whether to @mention a team vs. a channel | Several/day | Who needs to act vs. who needs to know | Over-notifying causes notification fatigue; under-notifying causes missed SLA | Judgment + habit |
| Follow a thread or ignore | Multiple/day | Whether thread outcome affects Jamie's work | Missing a key decision; being surprised by a change | Scan thread manually |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Direct mention (@jamie) in any channel | Immediate | Could be a question, a review request, or an incident page | Find the mention, understand context, respond within minutes |
| Alert fires in #incidents channel | Immediate (on-call rotation) | It's 2am or mid-sprint; need to assess severity and coordinate | Post acknowledgment, thread the investigation, find runbooks via search |
| Morning start of day | Low–Medium | Catch up on overnight messages, PR comments, async decisions | Know what happened while offline, prioritize what to respond to |
| Searching for a past decision | Situational | About to duplicate work or contradict a previous decision | Find the original message/thread in <2 seconds |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Post a message | <10 seconds | In flow state; interruption = context switch cost | Send must work in <200ms; no spinner for standard messages |
| Switch channels | <1 second | Scanning for updates between code writes | Channel switch must complete in <500ms |
| Search for past message | <2 seconds total | Asking a human is faster if search takes longer | Search results must appear in <2s from keystroke |
| Scan unread messages | 2–5 minutes (morning) | Before standup starts | Unread state must be accurate; false unread = ignored later |
| Reply to incident thread during on-call | <30 seconds | On phone with stakeholder simultaneously | Thread reply must not require navigating away from incident channel |

#### Before & After the App

- **Before**: Jamie opens laptop, sees Slack notifications (pre-migration) or checks phone for on-call alerts from PagerDuty
- **Uses app**: Reads overnight threads, replies to PR review questions, searches for the "where did we land on auth approach" message from last week
- **After**: Opens IDE, begins sprint work; may toggle back to Mattermost tab throughout the day
- **Integration implication**: Mattermost must not require tab switching for sequential read-reply-search; keyboard navigation between channels must be friction-free

#### How They Measure Their Own Success

- **Incident response time** — mean time to acknowledge (MTTA) and mean time to resolve (MTTR) are tracked; communication delays in Mattermost add to MTTR
- **PR cycle time** — waiting for a review comment response that sat in a notification nobody saw adds days to cycle time
- **Information findability** — Jamie's manager does not want to be asked questions that are already answered in Mattermost history

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Sending a message during an incident | 200ms for message delivery confirmation | Posts to Slack instead; incident response delays accumulate |
| Switching channels | 500ms | Reverts to browser tab + bookmark navigation; loses Mattermost context |
| Search results | 2 seconds | Asks a teammate; searchability value is permanently lost for this user |
| Morning unread scan | If unread count is inaccurate (false positives) | Starts ignoring the badge; real mentions get missed |

#### Churn Triggers

- If full-text search returns stale or wrong results consistently, Jamie stops searching and asks humans — degrading team async efficiency
- If message delivery fails silently (no error, no retry indicator), Jamie cannot trust that critical incident updates were received
- If @channel or @all mentions are too noisy and cannot be filtered per channel, Jamie turns off all notifications — making Mattermost useless for on-call

#### Success Metrics

- Mean time from alert → first Mattermost response < 3 minutes
- Search finds any message from the past 90 days in <2 seconds
- Zero silent message delivery failures in a 30-day period

---

### PER-002: Morgan — IT/Security System Administrator

**ID**: PER-002
**Role**: IT / Security System Administrator
**System Role**: System Admin (highest privilege tier per BR-003)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 30–50 |
| Tech Comfort | High (Linux ops, server administration, compliance tooling) |
| System Usage | Admin console weekly for configuration; daily for monitoring and incident response |
| Primary Device | Desktop (primary), secure laptop for remote access |

#### Goals

1. **Primary Goal**: Maintain zero compliance violations and zero data breaches — the platform must be auditable, exportable, and locked down to only what each user role requires
2. **Secondary Goal**: Reduce operational toil — LDAP sync, user provisioning, and retention enforcement should be automated and reliable, not manual
3. **Hidden Goal**: Never be the reason the engineering team's deployment is blocked — platform reliability is Morgan's reputation

#### Pain Points

1. Lack of self-hosted data control was the reason Slack was replaced; any feature that re-introduces uncertainty about where data lives is a regression, not a feature
2. Bulk user operations (deactivation, group assignment) that time out or fail silently create compliance gaps — Morgan needs to know it worked or know it failed, not guess
3. Compliance audit requests arrive on short notice; if data export is unreliable or incomplete, Morgan is personally exposed

#### Quote

> "I need to know exactly what data exists, exactly who can see it, and exactly how long it's kept. Zero ambiguity."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Configure system settings (SMTP, auth, integrations) | Weekly | High | Mattermost admin console |
| Monitor system health and logs | Daily | Critical | Admin console + server logs |
| Manage user accounts (invite, deactivate, role changes) | Weekly | High | Admin console + LDAP sync |
| Set and audit retention policies | Monthly | Critical | Admin console |
| Export data for compliance/legal | As needed (audit requests) | Critical | Admin console + compliance export |
| Audit permission changes | Monthly | High | Admin console audit log |
| Run LDAP sync | Weekly (or on trigger) | High | Admin console |
| Manage guest access configuration | When onboarding contractors | High | Admin console |
| Perform system upgrades | Quarterly | Critical | CLI + admin console |

#### Permissions (RBAC)

Role: **System Admin**. Full system access per BR-003. Permissions are NOT inherited down the hierarchy — Morgan configures each role level independently.

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Access admin console | Yes | No | System Admin only |
| Create/deactivate any user | Yes | No | |
| Assign any role (including System Admin) | Yes | No | Self-assignment of System Admin is possible — requires careful access control |
| Configure global data retention policy | Yes | No | BR-011: purges messages/files after configured days; pinned posts preserved (v10.10+) |
| Configure per-channel/per-team retention | Yes | No | BR-012: Enterprise edition only; unavailable on Professional or below |
| Export all messages for compliance | Yes | No | Must include archived channels (BR-009: read-only, accessible for compliance search) |
| Archive any channel (including Town Square) | Yes | No | BR-008: archiving must not break login for any user |
| Configure LDAP sync | Yes | No | BR-013: PostgreSQL v11+ required; MySQL deprecated and unsupported |
| Enable guest accounts | Yes | No | BR-004: guests get channel-scoped access only |
| Configure @channel/@all/@here permissions per role | Yes | No | BR-005: configuring Member does not affect Team Admin |
| Override channel admin settings | No | — | BR-016: channel admin cannot override team admin; Morgan can override both |
| Demote channel admins | Yes | No | BR-017: only Team Admin or System Admin |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which edition fits company compliance requirements | At procurement | Feature matrix: per-channel retention (Enterprise only per BR-012), user limits (BR-001/BR-002) | Buying wrong edition means paying for upgrade or being out of compliance | Vendor documentation |
| How to configure retention to meet compliance mandate | At setup and when regulations change | Legal hold requirements, data classification, retention schedules | Data purged too early = legal liability; kept too long = privacy violation | Legal + IT review |
| Whether to enable guest access for a contractor engagement | When new contractors are brought on | Project scope, channel isolation requirements per BR-004 | Guests seeing the wrong channels = data breach; overly restrictive = contractor cannot do their job | Case-by-case evaluation |
| When to schedule downtime for upgrades | Quarterly | Usage metrics (low-traffic windows), migration requirements (BR-013: PostgreSQL migration required before v11+ upgrade) | Upgrade during high-traffic = disruption; skipping migration = broken deployment | Calendar + monitoring |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Legal/compliance team requests data export for specific date range | High (deadline-driven) | Audit in progress; auditor waiting for export file | Navigate to compliance export, select date range and channels, download complete export |
| LDAP sync failure alert | High | Users may not be able to log in; new hires blocked | Diagnose sync error in admin console, resolve LDAP config, re-run sync |
| Security team flags suspicious login pattern | Immediate | Potential account compromise | Find user in admin console, review session history, deactivate if necessary |
| New contractor engagement begins | Scheduled | Contractor starts Monday; needs channel access by then | Enable guest account, configure channel access per BR-004, confirm Drew (guest) cannot see unrelated channels |
| Quarterly upgrade window | Planned | v11+ migration requires PostgreSQL check per BR-013 | Back up data, run upgrade, verify permissions, confirm no archived channels broke login (BR-008) |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Admin console initial load | <3 seconds | Morgan opens it when something is wrong; slow load during incident is unacceptable | Admin console must render in <3s even under load |
| Bulk user deactivation (e.g., offboarding a team of 20) | <30 seconds total | Done during offboarding window; HR is waiting for confirmation | Bulk operations must complete in <30s with clear success/failure count |
| LDAP sync | <5 minutes | Triggered during provisioning; new hires waiting | LDAP sync must complete in <5 min for deployments up to Enterprise scale |
| Compliance data export | <10 minutes for up to 90 days of data | Auditor waiting; Morgan cannot leave the meeting | Export pipeline must be reliable; partial/corrupt exports are worse than slow ones |

#### Before & After the App

- **Before**: Morgan reviews server monitoring dashboard (Grafana/Datadog), sees alerts or planned maintenance calendar, opens admin console
- **Uses app**: Configures retention, manages users, exports compliance data, checks LDAP sync status
- **After**: Updates change log, notifies stakeholders (via Mattermost itself, ironically), files compliance documentation
- **Integration implication**: Admin console must export in standard formats (CSV, JSON) compatible with compliance tooling; LDAP must integrate with Active Directory / OpenLDAP

#### How They Measure Their Own Success

- **Zero compliance violations** — no data exported without authorization, no retention policy failures, no audit findings
- **Zero data breaches** — access controls correct at all times; guest isolation verified (BR-004)
- **Uptime SLA met** — typically 99.9% or better; upgrade windows planned and successful

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Admin console load during incident | 3 seconds | Opens SSH to server directly; admin console loses trust |
| Bulk user operations | 30 seconds with clear progress indicator | Runs operations via CLI instead; admin console becomes irrelevant for bulk work |
| LDAP sync | 5 minutes with visible sync log | Disables LDAP, falls back to manual user provisioning — security regression |
| Compliance export | If export is incomplete or format is wrong | Files ticket with Mattermost support and escalates to leadership — career risk |

#### Churn Triggers

- If data export produces incomplete or corrupt files, Morgan cannot fulfill legal obligations — platform gets replaced
- If compliance reporting breaks after an upgrade, Morgan rolls back and freezes the upgrade cycle — security patches stop applying
- If guest access isolation (BR-004) cannot be verified programmatically, Morgan disables guest access entirely — contractor relationships break

#### Success Metrics

- Zero compliance violations in trailing 12 months
- LDAP sync success rate > 99.5% per month
- All compliance export requests fulfilled within the audit deadline with zero redeliveries
- 100% of system upgrades completed within the maintenance window without rollback

---

### PER-003: Riley — Team Lead (Team Admin)

**ID**: PER-003
**Role**: Engineering Team Lead / Department Manager
**System Role**: Team Admin (mid-tier per BR-003; powers are independent of Channel Admin, not hierarchically superior for config)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 28–45 |
| Tech Comfort | Medium–High |
| System Usage | Multiple times daily (channel management + team communication) |
| Primary Device | Desktop (primary), mobile for travel |

#### Goals

1. **Primary Goal**: Structure the team's communication space — right channels for right purposes, right people in each channel, archived when work is done
2. **Secondary Goal**: Reduce noise and channel sprawl — a team with 40 stale channels and no archiving discipline has the same information density problem as a team with no channels at all
3. **Hidden Goal**: Avoid seat-cost anxiety — self-hosted Mattermost means no per-seat cost pressure; Riley wants to be able to add contractors and guests without a budget conversation every time

#### Pain Points

1. Channel creation is fast, but invite flow is slow if doing it for 10 people one by one — Riley needs bulk invite or multi-select
2. Archiving a channel feels risky — Riley has seen cases where archiving something broke things (pre-BR-008); needs to trust that archive is safe
3. When invited members don't see the channel in their sidebar immediately, Riley gets a support ticket — invite must be reliable and visible immediately

#### Quote

> "I just need to create the space, put the right people in it, and know it won't break anything when I clean it up."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Create a new channel (public or private) | Weekly | High | Slack (was paying per seat) |
| Invite team members to channel | Weekly | Critical | Slack |
| Pin important messages (runbooks, decisions) | Multiple/week | High | Slack |
| Archive completed project channels | Monthly | High | Slack (with fear) |
| Promote member to Channel Admin | Occasionally | Medium | Slack |
| Convert a group DM to a channel | Occasionally | Medium | Slack |
| Set channel purpose and header | On channel creation | Medium | Slack |

#### Permissions (RBAC)

Role: **Team Admin**. Per BR-003, Team Admin permissions are independent — not a superset of Channel Admin config.

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Create public channels | Yes | No | |
| Create private channels | Yes | No | |
| Invite users to team | Yes | No | |
| Invite users to any channel | Yes | No | |
| Archive any channel in the team | Yes | No | BR-008: archiving must not break login; BR-009: archived = read-only |
| Delete channels | No | System Admin approval | Deletion is destructive; archive is preferred |
| Pin messages in any channel | Yes | No | BR-011: pinned posts preserved regardless of retention age (v10.10+) |
| Promote member to Channel Admin | Yes | No | |
| Demote Channel Admin to Member | Yes | No | BR-017: non-admin Members cannot do this |
| Remove members from channel | Yes | No | |
| Remove members from team | Yes | No | |
| Access admin console | No | — | System Admin only |
| Configure retention policies | No | — | System Admin only |
| Enable guest accounts | No | — | System Admin only |
| Override Team Admin settings via Channel Admin | No | — | BR-016: Channel Admin cannot override Team Admin settings |
| Use @channel / @all / @here | Yes | No | BR-005: revoking from Member does not affect Team Admin |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Public vs. private channel | On each channel creation | Whether the topic is team-wide or project-specific; BR-007: URL slug is immutable after creation | Wrong choice means either: (a) sensitive info visible to wrong people, or (b) team can't find the channel when they search | Judgment + channel naming conventions |
| When to archive vs. keep active | Monthly | Is the project/topic still active? Is there still posting activity? | Archiving too early = losing access to active context; keeping too long = channel noise | Activity scan + memory |
| Whether to convert a DM to a channel | As needed | Is the conversation growing beyond 2–3 people? Does it need historical searchability? | Not converting = information siloed in DM; converting = organizational overhead | Judgment call |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| New project kicks off | Planned | Kickoff meeting today; team needs a channel by EOD | Create channel, set purpose/header, invite all team members and any guests (Drew) |
| Contractor (Drew) joins the project | Scheduled | Drew starts Monday; needs access to specific channels, not the whole workspace | Riley invites Drew to project channels only; verifies Drew cannot see #engineering or #general |
| Project completes | Low urgency | Sprint retro done; channel is inactive | Archive the project channel; verify existing members can still read history (BR-009) |
| Team member asks "where do I post X?" | Immediate | Channel structure is unclear | Review channel list, possibly rename or repurpose an existing channel |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Channel creation | <5 seconds | Done between meetings; Riley switches away if it's slow | Channel creation must complete (API round-trip + confirmation) in <5s |
| Member invite | <15 seconds per invite | Done while managing kickoff logistics; multi-tasking | Invite must confirm success in <15s; silent failures are unacceptable |
| Archive a channel | <10 seconds | Low-urgency housekeeping; done in batches | Archive must provide immediate confirmation; no ambiguity about whether it succeeded |

#### Before & After the App

- **Before**: Riley reviews the sprint board, sees a new project or milestone starting, opens Mattermost to set up communication infrastructure
- **Uses app**: Creates channels, invites team, pins kickoff doc, verifies Drew's access is scoped correctly
- **After**: Returns to sprint board, posts channel link in project tracker, notifies team in standup
- **Integration implication**: Channel URL (immutable per BR-007) should be shareable; deep links to channels should work for new members after invite

#### How They Measure Their Own Success

- **Zero "where do I post this?" questions** — channel structure is clear and complete
- **Zero information access incidents** — guests (Drew) never accidentally see channels they shouldn't
- **Archive discipline** — channel count stays manageable; completed projects are archived within one sprint of completion

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Channel creation | 5 seconds | Riley starts using DMs instead; channel structure degrades |
| Member invite failure | If invite completes silently but member doesn't appear | Manually re-invites, then files a bug report; loses trust in invite flow |
| Archive causing visible breakage | Zero tolerance | Riley stops archiving entirely; channel sprawl accumulates |

#### Churn Triggers

- If archiving a channel breaks another team member's login or workspace access, Riley will never archive again — creating permanent channel clutter
- If invitations fail silently (no error shown, no delivery confirmation), Riley reverts to posting channel links in email
- If the channel URL is changed after creation (violating BR-007), any shared deep links break — team loses trust in sharing

#### Success Metrics

- Channel creation success rate 100% with <5s completion
- Invite delivery success rate 100% with visible confirmation
- Zero workspace access regressions caused by channel archiving

---

### PER-004: Drew — External Contractor (Guest)

**ID**: PER-004
**Role**: External Contractor / Consultant
**System Role**: Guest (most restricted role per BR-003 and BR-004)

#### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 25–50 |
| Tech Comfort | Medium–High (technical work, but not Mattermost-specific expertise) |
| System Usage | Intermittent — project-specific, not continuous employment |
| Primary Device | Desktop (own equipment or client-provided laptop) |

#### Goals

1. **Primary Goal**: Have enough context to do the work — see project channel history, ask questions, respond to reviews, all within the scope of the channels Riley assigned
2. **Secondary Goal**: Not accidentally cause a security incident — Drew does not want to see data they shouldn't, and doesn't want to be blamed if the access controls are wrong
3. **Hidden Goal**: Onboard quickly and invisibly — contractors who spend half a day figuring out how to access a chat platform are not billing efficiently

#### Pain Points

1. Cannot initiate DMs with people they don't already share a channel with (BR-004) — if Drew needs to ask a sensitive question privately, they may have no way to do so
2. If the invite goes to spam or the login flow is confusing, Drew's first day is blocked entirely — there's no IT helpdesk relationship to call
3. Cannot search the directory (BR-004) — Drew cannot even find the email of someone to ask for help outside Mattermost

#### Quote

> "I just need to see the project channel and reply to things. Don't give me access I don't need, but don't block me from what I do need."

#### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Read messages in assigned project channels | Daily (when on project) | Critical | Email threads (slow) |
| Reply to messages in assigned channels | Daily | Critical | Email threads |
| View file attachments shared in channel | Multiple/day | High | Email attachments |
| Mention teammates in assigned channels | As needed | Medium | Email |
| Initiate DM with channel member | As needed | Medium | Email (when possible) |

#### Permissions (RBAC)

Role: **Guest**. Per BR-004, guest access is strictly channel-scoped. All restrictions are hard limits, not suggestions.

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| View messages in assigned channels | Yes | No (pre-configured by Riley) | Only channels explicitly assigned during invite |
| Post messages in assigned channels | Yes | No | |
| View channel member list for assigned channels | Yes | No | |
| Search message history within assigned channels | Yes | No | |
| View user directory (search all team members) | No | — | BR-004: guests cannot search directory |
| Initiate DM with arbitrary user | No | — | BR-004: can only DM existing channel members |
| Join additional channels | No | — | Must be explicitly invited by Team Admin or System Admin |
| Create channels | No | — | |
| Invite other users | No | — | |
| Use @here / @all / @channel | No | — | Guest role has these revoked by default |
| Access files outside assigned channels | No | — | |
| View channels they are not a member of | No | — | BR-004: this must be enforced at the API level, not just UI |

**RBAC Status**: Complete

#### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Do I have enough context in this channel to do my work? | Daily | Channel history back to project start, current assignments, relevant files | Not enough context = asks repetitive questions; burns team's time | Scrolling channel history; asking Riley directly |
| Who can I DM for a sensitive question? | As needed | Which other users are in my assigned channels (the only people Drew can DM per BR-004) | Asking publicly what should be private embarrasses the team or the client | Reviewing channel member list |

#### Triggers (what causes them to open the app)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Start of engagement (Day 1) | High | Received invite email; needs to log in and orient | Login in <10s, immediately see assigned channels, no access to anything else |
| Notification that a message mentions Drew | Immediate (during work hours) | Teammate asked Drew a question in project channel | See the message, understand context from thread, reply |
| End of day check-in | Low | Wrapping up work; checking if anything came in async | Scan unread messages in the 1–3 assigned channels |

#### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Initial login | <10 seconds for successful auth + channel load | On a call with Riley; being walked through onboarding live | Login + channel load must complete in <10s; confusing auth flows = Drew gives up |
| Verify channel access | First 60 seconds after login | Drew needs to confirm they can see the right channels and cannot see others | Channel list must show only assigned channels immediately post-login; no "loading" state that shows more then filters |

#### Before & After the App

- **Before**: Drew receives a project brief via email, gets an invite to Mattermost from Riley, logs in for the first time
- **Uses app**: Reads project channel history, asks clarifying questions, replies to review feedback
- **After**: Does the work (code, design, writing), posts deliverables back to the channel, moves on when the project ends
- **Integration implication**: Guest invite must work from a standard email client without requiring an existing Mattermost account; first-login experience must be self-explanatory

#### How They Measure Their Own Success

- **Billable hours, not tool proficiency** — Drew measures success by delivering the work, not by learning Mattermost
- **No security incidents attributed to Drew** — if Drew accidentally saw something they shouldn't, it's a problem for both Drew and the client company

#### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Initial login | 10 seconds | Emails Riley asking for help; first hour of engagement is wasted |
| Seeing channels Drew shouldn't see | Zero tolerance | Drew screenshots and reports it; potential security incident and contract termination |
| Missing channels Drew should see | Low tolerance | Asks Riley to re-send invite; delays project start |

#### Churn Triggers

- If Drew can see channels beyond the assigned project channels, Drew (and the client company) will flag a security violation — engagement ends, reputation damage
- If Drew cannot see the channels they need (invite failed silently, per Riley's churn trigger on the other side), project is delayed and Drew looks unreliable
- If the login flow requires IT involvement Drew doesn't have, the onboarding fails entirely

#### Success Metrics

- First login to first message read in assigned channel in <60 seconds (from invite email click)
- Zero unintended channel accesses in the lifetime of guest account
- Guest access revoked automatically or manually within 24 hours of project completion

---

## Secondary Personas

### PER-005: Automated Integration / Bot User

**ID**: PER-005
**Role**: CI/CD system, monitoring tool, or webhook integration
**System Role**: Member or custom bot role (System Admin-configured)

**System Access**: Configured by Morgan; posts to specific channels via incoming webhooks or bot accounts

**Goals**: Post automated alerts, deployment notifications, and monitoring summaries to the right channels without human intervention

**Key Needs**:
- Post to channels without UI interaction (API-only)
- Use structured formatting (markdown tables, attachments)
- Not receive notifications or be treated as a human user in mention counts

**Notes**: Bot accounts follow the same channel membership rules as Member accounts. A bot posting to a channel must be a member of that channel. Webhook posts to an archived channel (BR-009) will return HTTP 403.

---

## Persona Registry

| ID | Name | Role | System Role | Priority | RBAC Status |
|----|------|------|-------------|----------|-------------|
| PER-001 | Jamie | Software Engineer | Member | Critical | Complete |
| PER-002 | Morgan | IT/Security System Admin | System Admin | Critical | Complete |
| PER-003 | Riley | Team Lead | Team Admin | High | Complete |
| PER-004 | Drew | External Contractor | Guest | High | Complete |
| PER-005 | Bot/Integration | Automated System | Member (bot) | Medium | Complete |

---

## Persona Priority Matrix

| ID | Persona | Priority | Reason |
|----|---------|----------|--------|
| PER-001 | Jamie (Member) | Critical | Daily heavy user; churn = platform abandonment |
| PER-002 | Morgan (System Admin) | Critical | Controls deployment, compliance, and upgrade safety |
| PER-003 | Riley (Team Admin) | High | Creates and maintains team communication structure |
| PER-004 | Drew (Guest) | High | Security boundary; guest isolation is a compliance requirement |
| PER-005 | Bot/Integration | Medium | Reliability of automated posts affects team trust in platform |

---

## Using Personas in User Stories

Reference personas by ID when writing user stories:

**Good**: "As **[PER-001] Jamie (Software Engineer, Member)**, I want search results to appear in <2 seconds, so that I can find past decisions without asking teammates."

**Bad**: "As a user, I want to search messages."

---

## Related Documents

- [[user_stories]] — Stories reference these personas
- [[business_rules]] — Role permissions enforced per BR-003 through BR-017
- [[workflows]] — Channel lifecycle, guest onboarding, and incident response workflows

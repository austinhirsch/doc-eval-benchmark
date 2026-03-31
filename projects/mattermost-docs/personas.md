# User Personas: Mattermost (Benchmark Coverage)

> **Scope note**: These personas are scoped to the 7 benchmark areas — plugin authentication, theme configuration, search/mentions, bot messaging, channel management, slash commands, and data import. They do not represent the full Mattermost user population.

---

## Persona Registry

| ID | Name | Role | System Role | Priority | RBAC Status |
|----|------|------|-------------|----------|-------------|
| PER-001 | Alex | End User (Team Member) | Member | Critical | Complete |
| PER-002 | Jordan | System Administrator | System Admin | Critical | Complete |
| PER-003 | Morgan | Plugin Developer | Integration Developer | High | Complete |

---

## PER-001: Alex

**ID**: PER-001
**Role**: Team Member / Knowledge Worker
**System Role**: Member

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 24–40 |
| Tech Comfort | High — power user of SaaS tools; was on Slack for 3 years before the migration |
| System Usage | All day, every weekday. Passive presence (notifications) during evenings and weekends. |
| Primary Device | Desktop (Chrome on macOS, 85% of usage). Mobile (iOS Mattermost app) for notifications and quick replies. |

### Goals

1. **Primary Goal**: Find any message, decision, or file from the last 6 months in under 30 seconds — whether or not Alex remembers which channel it was in.
2. **Secondary Goal**: Customize the workspace appearance to reduce visual fatigue during 8+ hour workdays, within whatever the IT team permits.
3. **Hidden Goal**: Never have to ask a colleague "where did you post that?" — the search should make Alex self-sufficient so they don't interrupt teammates.

### Pain Points

1. Migrated from Slack where search was near-instant. On Mattermost with Postgres FTS, recent @mention searches sometimes spin for 4–6 seconds then return a "request cancelled" state with no results. Alex interprets this as the server being broken, not a query configuration issue.
2. Cannot choose the Dark theme from the Appearance settings when the organization has disabled custom themes — the premade Dark theme option is grayed out even though it is a pre-approved built-in. This happened because the admin disabled "Allow Custom Themes" which incorrectly also blocked premade selections.
3. When running `/mute #project-alpha` for a channel Alex isn't in, receives an error message that differs depending on whether the channel exists but is private vs. simply doesn't exist. Alex uses this difference to infer organizational structure that wasn't meant to be visible.
4. After the company migrated to Mattermost, Alex's notification preferences from Slack don't carry over. Has to manually reconfigure all @mention preferences, keyword notifications, and per-channel notification overrides.

### Quote

> "I used to just hit Command-K in Slack and find anything. Here, I type a name and half the time nothing comes back. My manager says search is working, so I must be doing something wrong — but I'm not. The results are just getting cancelled on the server side."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Search for prior messages, decisions, files | 15–25× / day | Critical | Mattermost search bar; previously Slack |
| Respond to @mention notifications | 20–40× / day | Critical | Notification badge in sidebar |
| Send and receive direct messages | 10–20× / day | Critical | DM section |
| Run slash commands (/mute, /away, /shrug, /expand) | 3–8× / day | Medium | Slash command bar |
| Adjust theme and display preferences | 1–3× / month | Low | Account Settings → Appearance |
| Join or leave channels | 1–5× / week | Medium | Channel browser |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Send messages in joined channels | Yes | No | |
| Read messages in joined channels | Yes | No | |
| Search all messages in joined channels | Yes | No | Private channel results scoped to membership |
| Use slash commands in joined channels | Yes | No | Includes /mute |
| Create public channels | Yes | No | If team-level permission allows |
| Create private channels | Yes | No | If team-level permission allows |
| Archive channels they own | Yes | No | |
| Access private channels without membership | No | — | No access, and cannot enumerate via /mute error messages per BR-006 |
| Select from premade themes | Yes | No | Always available regardless of custom theme admin setting per BR-002 |
| Create custom themes | Conditional | No | Only if admin has enabled "Allow Custom Themes" per BR-002 |
| Modify own notification preferences | Yes | No | |
| Access system console | No | — | Admin only |
| Install plugins | No | — | Admin only |
| Run bulk imports | No | — | Admin only |
| View other users' DMs | No | — | Cannot access DMs they are not party to |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Whether to search globally or by channel | Per search session (~15×/day) | Knowledge of which channel a conversation likely occurred in | If wrong → no results, wasted 30–60 seconds, interrupts a colleague to ask | Guesses based on channel name memory |
| Whether to @mention someone in a channel vs. send a DM | Per conversation (~10× / day) | Whether the topic is relevant to the whole channel or just the individual | Channel mention for a personal topic → public embarrassment; DM when channel would benefit → information silos | Judgment call, no system guidance |
| Whether to /mute a channel or leave it | When notification volume is disruptive | Difference between mute (stays a member, no noise) and leave (loses access entirely) | Leaving a channel unexpectedly → misses decisions that were posted there | Tries /mute; if it fails silently, tries Leave |
| Whether to customize appearance using premade vs. custom theme | When changing themes (~1–3× / month) | Which options are available under the current admin policy | If premade is falsely blocked → can't reduce eye strain, productivity impact over weeks | Tries both options; if blocked, gives up or files help ticket |
| When to escalate a search failure to the IT team | After 3 failed searches on the same query | Whether the failure is user error or system error | Escalating a user error wastes IT time; not escalating a real bug leaves it unfixed | Tries 3 times, then Slacks Jordan |

### Triggers (What Causes Alex to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Red notification badge on channel sidebar (unread @mention) | High — blocked on a response from someone waiting | At desk or on phone | Open channel, read @mention, reply within 60 seconds |
| Colleague sends DM: "did you see the message in #design-review?" | Medium | At desk | Find the message via search in under 30 seconds |
| Joining a new project — need to find background context | Low-medium | Beginning of a sprint or project | Browse and search the project channel history |
| Want to reduce visual fatigue — change to Dark theme | Low | Late afternoon, eyes tired | Open Settings → Appearance → select Dark → theme applies immediately |
| Channel is generating irrelevant notifications — want to mute it | Medium | Notifications are interrupting deep work | Run /mute, confirm success, no more noise from that channel |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Find a specific prior message via search | 30 seconds | On a call and need to reference a decision; colleague is waiting | Search must return results in < 2 seconds. First result page must be scannable in 10 seconds. |
| Respond to an @mention | 60–90 seconds | In a flow state, wants to handle it and return to work | Notification must show enough context to reply without opening the full thread |
| Run /mute on a channel | 10 seconds | Mid-meeting, phone in hand | Command must execute or fail with clear feedback in 1–2 seconds. No silent failures. |
| Change appearance theme | 2–3 minutes | Optional task, low urgency | All available themes — premade and custom — visible in one screen. Selection applies without re-login. |
| Check recent @mentions | 45 seconds | Morning, before standup | @mentions view must load < 2 seconds. Should show last 20 mentions across all channels without additional navigation. |

### Before & After the App

- **Before**: Alex used Slack at a previous employer. Search returned results in under 800ms. Dark mode was a single toggle. Slash commands returned clear error messages. Migrating to Mattermost on a self-hosted instance with a Postgres FTS misconfiguration introduced a search failure mode Alex had never seen before.
- **Uses app**: Checks notifications at the top of each hour, responds to mentions in batches, uses search to retrieve context before meetings. Mutes high-volume channels at the start of each project phase.
- **After**: After search queries complete, expects to scan a result list and click through to the original message with full context. After changing a theme, expects the new appearance immediately without refreshing.
- **Integration implication**: Mattermost's notification system must integrate with mobile push notification services (APNs / FCM). Theme preferences must persist server-side so they follow the user across devices. Search results must be scoped to the user's current team and channel membership without exposing private channel metadata.

### How They Measure Their Own Success

Alex's manager evaluates them on: speed of response in project channels, quality of async written communication, and ability to surface prior decisions during planning meetings. Mattermost is the primary record of all team decisions. Alex's credibility in meetings depends on being able to quickly retrieve what was decided and when.

Alex measures their success on Mattermost usage by: every @mention responded to within 15 minutes during working hours, every search finding the target message within 2 attempts, zero instances of missing a decision because it was posted in a channel they should have been in.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Running a search that should return clear results | 2 seconds before results appear; will accept up to 4 seconds under load | After 3 searches return empty or cancelled results, Alex opens a help ticket for IT (Jordan) |
| Trying to access a theme option that appears available but doesn't respond | 2 attempts to click | Files a Slack message to Jordan: "the dark theme is broken" — Jordan has no idea it's a policy misconfiguration |
| /mute command failing with an unclear error | 1 failed attempt | Gives up, leaves the channel instead of muting it — loses access permanently |
| Waiting for @mentions to load | 3 seconds | Opens browser console to check for network errors; reports to Jordan if sees HTTP 499s |

### Churn Triggers

- If full-text search fails more than twice in one week (returns HTTP 499 or empty results for queries that previously returned results), Alex asks their manager to approve a Slack subscription for the team — "Mattermost search is broken."
- If premade theme selection is blocked by an admin setting, Alex switches to the default theme and stops customizing appearance. Over 4 weeks, reports headache and eye strain, attributes it to monitor brightness. The actual cause (missing dark mode) is never surfaced.
- If /mute returns a different error message for private channels vs. nonexistent channels, Alex starts mapping the organization's channel structure by probing with /mute — not maliciously, but out of curiosity. This is an information disclosure violation.

---

## PER-002: Jordan

**ID**: PER-002
**Role**: System Administrator
**System Role**: System Admin

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 28–45 |
| Tech Comfort | Very high — comfortable in terminal, config files, and database queries; manages Linux servers and Docker containers |
| System Usage | Daily for monitoring (15–30 min). Intensive during incidents (1–4 hours). Scheduled maintenance windows monthly. |
| Primary Device | MacBook Pro (primary). SSH access for server-level operations. Mattermost system console for configuration. |

### Goals

1. **Primary Goal**: Keep the Mattermost instance running reliably for 500+ users with zero security incidents and a message delivery failure rate under 1%.
2. **Secondary Goal**: Understand the full surface area of every permission and configuration decision — no surprises from a setting that does something unexpected.
3. **Hidden Goal**: Be trusted as the single source of truth on "how Mattermost works" within the organization. When a user says something is broken, Jordan wants to be able to reproduce and diagnose it within 30 minutes, not 4 hours.

### Pain Points

1. The "Allow Custom Themes" setting in the system console has a label that says "custom themes" but the actual behavior (when disabled) also blocks premade theme selection. Jordan receives support tickets from users who say "I can't change my theme" — Jordan reads the setting description, expects it only restricts custom creation, sets it to false for brand consistency, and inadvertently breaks premade theme access for all 500 users.
2. When a plugin breaks and emits no error logs, Jordan has no way to distinguish between (a) the plugin's external API returning an error, (b) the authorization header being stripped before reaching the plugin, and (c) the plugin logic itself failing. The three failure modes look identical in the Mattermost logs.
3. Running a data import from a third-party tool's export zip often fails silently if the zip archive contains nested JSONL files. Jordan prepares the zip correctly according to the docs, but the import silently picks a different JSONL file from a subdirectory as the manifest, producing cryptic validation errors.
4. After configuring `RestrictDirectMessage` to `team` for compliance reasons, Jordan expects that all DMs — including from bots — will respect this restriction. System bots that bypass this restriction create policy violations that Jordan didn't know were possible, discovered only during a quarterly audit.

### Quote

> "I can handle complexity. What I can't handle is a setting that says it does one thing and does another. If 'Allow Custom Themes = false' blocked custom themes only, we'd never have a ticket. But it blocks premade themes too — and that's just a bug I have to explain to 500 people."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Review server health metrics and error logs | Daily (15 min) | Critical | Prometheus/Grafana + Mattermost system console |
| Respond to user support tickets | 5–15× / week | Critical | Ticket queue |
| Install, update, or disable plugins | 2–4× / month | High | System Console → Plugin Management |
| Configure team and system settings | 1–5× / week | High | System Console |
| Run data imports from third-party tools | 1–4× / month | Medium-High | Mattermost CLI + zip archive |
| Manage user accounts (provisioning, deprovisioning) | 10–20× / month | High | System Console + AD/LDAP sync |
| Conduct quarterly security review | Quarterly | Critical | System Console + audit logs |
| Test new plugin releases in staging | As needed | High | Staging Mattermost instance |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Access system console | Yes | No | Full configuration surface |
| Enable/disable plugins | Yes | No | Including third-party marketplace plugins |
| Configure "Allow Custom Themes" system setting | Yes | No | Change affects all users immediately |
| Configure "RestrictDirectMessage" team setting | Yes | No | BR-004 governs expected enforcement scope |
| Run data imports (zip/JSONL) | Yes | No | Requires system admin role |
| View all channels (including private) | Yes | No | System admin privilege |
| Manage all users (create, deactivate, change role) | Yes | No | |
| Read other users' DMs | No | — | Even system admin cannot read DMs (privacy boundary) |
| Delete messages in any channel | Yes | No | Must be logged in audit trail |
| Configure bot DM exemption list | Yes | No | BR-004 exemption list management |
| Configure search settings (FTS configuration) | Yes | No | Requires knowledge of Postgres FTS config names |
| Generate compliance exports | Yes | No | Requires Compliance Export plugin |
| Promote users to system admin | Yes | No | High privilege; should be logged |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Whether to approve a plugin install request | 2–4× / month | Plugin's required permissions, its auth method, its external API calls, security track record | Approving a malicious or poorly-written plugin → data breach, DM leakage, unauthorized auth header usage | Reviews plugin source code if open-source; checks Marketplace reviews |
| Whether to enable/disable "Allow Custom Themes" | Rarely (~1× / setup, revisited if tickets arrive) | Exact scope of what the setting restricts | Disabling it blocks premade themes (unexpected) → 500 user tickets | Reads setting description in console — which does not warn about premade theme impact |
| Whether to restrict DMs to team members only | At setup; revisited during compliance reviews | Whether the restriction applies to bots and system actors as well as users | If bots bypass it → compliance violation discovered at audit | Reads RestrictDirectMessage docs |
| Which JSONL file in a zip archive is the import manifest | During import troubleshooting | Whether the importer uses root-level or any-level detection | If wrong file selected → entire import fails with confusing validation errors | Reviews import validation errors; may not realize the wrong file was selected |
| Whether to keep a misbehaving plugin enabled while investigating vs. disabling immediately | During an incident | How many users are affected; whether the bug is in the plugin or in the platform's request pipeline | Keeping enabled during investigation risks continued harm; disabling breaks dependent workflows | Disables immediately if in doubt; re-enables once root cause identified |

### Triggers (What Causes Jordan to Open the App)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| User support ticket: "search is broken, getting 499 errors" | High — P1 during business hours | At desk | Reproduce the issue in the system console, check Postgres FTS config, identify fix within 2 hours |
| Alert: plugin is returning 401 errors on all requests | High — plugin is down | Could be any time, on-call rotation | Log into server, check plugin logs, determine if auth header is being stripped or if plugin's own token is invalid |
| Scheduled import job fails | Medium — import must complete before business day start | Early morning, monitoring alerts | Identify which file the importer selected as the manifest, determine why validation failed |
| User ticket: "I can't select the dark theme anymore" | Medium — affects productivity | During business hours | Reproduce in test account, identify whether admin setting is the cause |
| Quarterly security review cycle | Low urgency, high importance | Scheduled, dedicated 2-hour block | Review DM restriction logs, plugin permissions, bot activity audit |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Diagnose a P1 search outage (HTTP 499s) | 2 hours | SLA commitment to users; business hours | System console must show current Postgres FTS configuration prominently. Error logs must differentiate FTS config issues from server load issues. |
| Trace an authorization failure in a plugin | 30–60 minutes | Plugin is down; users cannot complete workflows that depend on it | Plugin request logs must show whether the Authorization header was present or stripped at each stage of the request pipeline. |
| Validate an import before executing it | 15–30 minutes | Import must complete in a maintenance window | Import validation must clearly state which JSONL file was selected as the manifest and why (must be root-level). |
| Configure theme policy across all users | 10 minutes | Setting change must not surprise users with unintended consequences | System console setting must clearly distinguish "restrict custom theme creation" from "restrict all theme changes." |

### Before & After the App

- **Before**: Jordan managed email servers and a shared file drive for the same 500-person organization. Configuration was mostly INI files with clearly named parameters. Moving to Mattermost introduced a system console with settings that have non-obvious side effects (Allow Custom Themes blocking premade themes is the primary example).
- **Uses app**: Checks system console daily for error rates and active user counts. Opens plugin management 2–4× / month for updates or new installs. Runs import jobs via CLI or the import API, monitors via system console.
- **After**: After each configuration change, Jordan tests the changed setting with a test account to verify the actual behavior matches the documented behavior. This takes 20–30 minutes per change and is the direct result of having been burned by the Allow Custom Themes setting.
- **Integration implication**: Mattermost must provide a searchable, versioned configuration change log visible in the system console. Plugin request pipeline must emit structured logs that include Authorization header presence/absence at each middleware step. Import tool must emit a dry-run report that identifies the manifest file before executing.

### How They Measure Their Own Success

Jordan's CTO evaluates them on: uptime (target 99.9%), P1 incident response time (target: first response within 15 minutes, resolution within 2 hours for issues affecting >50 users), and zero security incidents attributable to misconfiguration.

Jordan measures success on the Mattermost instance by: zero plugin-related security incidents in the last 12 months, message delivery failure rate below 1% (as measured by Prometheus alert), all user support tickets closed within 2 business days, and all import jobs completing without data loss.

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Reproducing a user-reported bug in the system console | 30 minutes before escalating to Mattermost support | Files GitHub issue and notifies the team the feature is effectively broken until patched |
| Plugin failing with no actionable log output | 30 minutes of log analysis with no root cause | Disables the plugin entirely and notifies the plugin developer with a bug report |
| Import validation producing cryptic errors | 2 attempts to identify the root cause | Writes a shell script to pre-validate the zip archive structure manually before each import |
| System console setting doing something different than its label describes | 1 incident | Documents the discrepancy in internal runbooks; requests a bug fix from Mattermost; warns team about the setting |

### Churn Triggers

- If a plugin breaks due to an undocumented authorization header stripping behavior and the fix takes more than one sprint to ship — Jordan recommends the team evaluate whether self-hosted Mattermost is appropriate for their security requirements, or switches the organization to using API tokens exclusively.
- If the import tooling fails silently (selecting the wrong manifest file without indicating which file it chose) more than twice — Jordan writes a custom pre-import validation script and stops using the native import UI.
- If the system console emits no logs during a P1 incident, forcing Jordan to diagnose via database queries directly — Jordan requests the team migrate to Mattermost Cloud, where support can access logs directly.

---

## PER-003: Morgan

**ID**: PER-003
**Role**: Plugin Developer / Integration Engineer
**System Role**: Integration Developer (no admin console access; interacts via API)

### Demographics

| Attribute | Value |
|-----------|-------|
| Age Range | 25–40 |
| Tech Comfort | Expert — writes production Go and JavaScript; was previously building Slack apps; understands OAuth flows, webhook delivery, and HTTP middleware |
| System Usage | Heavy during development (8+ hours/day). Light during maintenance (1–2 hours/week checking error rates). |
| Primary Device | MacBook Pro. Develops in VS Code, tests against a local Mattermost Docker instance, ships to client's self-hosted instance. |

### Goals

1. **Primary Goal**: Build a plugin that handles 100 concurrent users without authorization errors, with all external API calls authenticated correctly through the plugin's own token — not the platform's session token.
2. **Secondary Goal**: Understand exactly where in the Mattermost plugin request pipeline the Authorization header is present, modified, or stripped — so that each external service call can be correctly authenticated.
3. **Hidden Goal**: Write the integration once and have it work across Mattermost versions without breaking due to undocumented platform behavior changes. Morgan's clients pay for reliability; an undocumented breaking change is a client relationship problem, not just a technical problem.

### Pain Points

1. When making a plugin request that includes a custom Authorization header for an external service (e.g., `Authorization: Bearer my-external-api-token`), the header is silently stripped by the Mattermost plugin request middleware. The external API returns a 401 unauthorized. The plugin's logs show a 401 from the external API, but nothing in Mattermost's logs explains why the Authorization header wasn't forwarded. Morgan spends 4–6 hours debugging before discovering that Mattermost unconditionally stripped all Authorization headers from plugin requests.
2. No official documentation exists for the plugin request authorization header lifecycle — which headers are passed through, which are stripped, and under what conditions. Morgan must read the source code to understand behavior that should be documented at the API contract level.
3. When porting a plugin from Slack to Mattermost, the authentication model is fundamentally different. Slack apps authenticate with their own OAuth token; Mattermost plugins must navigate between the user session token (handled by the platform) and external service tokens (handled by the plugin). The boundary is not clearly documented.

### Quote

> "I spent a day and a half debugging what turned out to be a one-line middleware change that stripped the Authorization header. That's a day and a half I billed my client. There was no documentation, no error message, nothing in the logs. Just a 401 from the external API. If this is the plugin API contract, write it down. If it was a bug, say so. Either way, I need to know."

### Key Tasks

| Task | Frequency | Importance | Current Tool |
|------|-----------|------------|--------------|
| Develop new plugin features | Daily during active development | Critical | VS Code, Go compiler, local Mattermost Docker |
| Test plugin against Mattermost's plugin request pipeline | Multiple times / day during development | Critical | Local Mattermost instance + curl / plugin test suite |
| Trace authorization failures in plugin requests | During debugging sessions | Critical | Mattermost server logs, plugin logs, network proxy |
| Review Mattermost plugin API documentation | When implementing new API features | High | docs.mattermost.com |
| Deploy plugin to client's Mattermost instance | 1–2× / sprint | High | Mattermost plugin upload (system admin action by Jordan) |
| Monitor plugin error rates in production | Weekly during maintenance | Medium | Client-provided Grafana dashboard |
| Review Mattermost changelog for breaking changes | Each Mattermost release | High | GitHub releases page |

### Permissions (RBAC)

| Action | Allowed | Approval Required | Notes |
|--------|---------|-------------------|-------|
| Develop and test plugin locally | Yes | No | Uses local Mattermost Docker; no production access |
| Upload plugin to production instance | No | Requires Jordan (system admin) to install | Morgan packages the plugin; Jordan installs it |
| Read plugin API documentation | Yes | No | |
| Create bot accounts via API | Yes (in development) | Jordan approves in production | Bot accounts used for plugin messaging |
| Send messages via bot identity | Yes | No | Bot must have been granted appropriate permissions per BR-004 |
| Read messages in channels the bot has joined | Yes | No | |
| Access other users' session tokens | No | — | Platform boundary; plugin must not read or modify session tokens |
| Pass custom Authorization headers through plugin requests | Yes | No | Headers not used for session auth must pass through unchanged per BR-001 |
| Enumerate private channels user is not a member of | No | — | Plugin API respects membership boundaries |
| Invoke system admin APIs without admin credentials | No | — | Must use user-scoped or bot-scoped API tokens |

**RBAC Status**: Complete

### Decisions This Persona Makes

| Decision | Frequency | Information Needed | Stakes if Wrong | Current Method |
|----------|-----------|-------------------|-----------------|----------------|
| Which auth method to use for external service calls from the plugin | At plugin design time; revisited if auth fails | Whether Mattermost passes through custom Authorization headers or strips them (BR-001 scope) | Wrong choice → external service returns 401; debugging takes hours; client is billed | Reads source code and tests empirically |
| Whether to use the user session token or a dedicated bot token for plugin-to-Mattermost API calls | At plugin design time | The security boundary between session token and plugin token | Using session token in plugin → session leakage if plugin is compromised | Prefers bot token; documents this in plugin README |
| Whether to build a bot account for the plugin or operate as a user context | At plugin design time | Whether the plugin needs to send messages proactively or only respond reactively | Bot identity required for proactive messaging; user context required for reading history | Builds a bot account for all integrations that send proactive messages |
| How to handle rate limiting on the external API | During development | Expected concurrent user load; external API rate limit docs | Insufficient rate limit handling → plugin fails under load; 100-user target is the SLA | Implements exponential backoff with jitter; tests with Locust against staging |
| Whether to surface an auth failure to the end user or handle it silently | During plugin UX design | Whether the auth failure is transient (retry) or permanent (misconfiguration) | Surfacing a 401 to users without context → they blame Mattermost, not the external API | Returns generic error to user; logs detailed error server-side |

### Triggers (What Causes Morgan to Open Mattermost as a Developer)

| Trigger | Urgency | Context | Expected Outcome |
|---------|---------|---------|-----------------|
| Client reports: "the plugin stopped working, all requests fail with auth errors" | High — client SLA | Could be any time | Identify whether authorization header is being stripped at plugin middleware level; determine if Mattermost update changed behavior |
| Mattermost ships a new release — reviewing changelog | Medium | Weekly, during sprint planning | Identify any changes to plugin API, request pipeline, or authorization handling that could break the existing plugin |
| New feature request: plugin needs to call a new external service with its own auth token | Low-medium — sprint scope | During sprint planning | Design the auth flow; verify with documentation that custom Authorization headers will pass through |
| Bot message fails to deliver | High — feature is broken | During development or production | Determine if DM restriction (BR-004) is blocking the bot's message; check if bot is on exemption list |
| Import-related plugin feature: plugin generates a JSONL export for the Mattermost importer | During development of export feature | Understand the required format for root-level manifest positioning per BR-007 | Review import format specification; structure zip archive correctly |

### Time Constraints Per Task

| Task | Time Available | Why Constrained | Implication for UI |
|------|---------------|-----------------|-------------------|
| Plugin request to external service (end-to-end) | < 500ms from user action to response | User sees a spinner if response takes longer than 500ms; UX degrades at 1 second | Authorization header pass-through must add < 1ms overhead. The pipeline cannot introduce retries that extend this window. |
| Diagnosing an authorization failure in a deployed plugin | 30–60 minutes before escalating to Mattermost GitHub | Client is waiting; plugin is down | Plugin request logs must clearly show whether the Authorization header was present at the middleware boundary and at the plugin handler boundary. |
| Reviewing a new Mattermost version for breaking changes | 20–30 minutes per release | Sprint planning depends on this; can't ship new features if the base is broken | Changelog must explicitly list any changes to plugin request pipeline behavior. |

### Before & After the App

- **Before**: Morgan built Slack apps where the authentication model is clearly documented: the app's `xoxb-` bot token goes in the Authorization header of every Slack API call; user-facing tokens are separate and handled by the OAuth flow. The auth boundary was unambiguous.
- **Uses app**: Morgan builds Mattermost plugins that call external services (Jira, GitHub, custom internal APIs). Each external service requires its own auth token delivered in an HTTP Authorization header. Morgan depends on Mattermost's plugin request pipeline to pass this header through unchanged.
- **After**: After a successful plugin request, the external service returns data that the plugin formats and posts to a Mattermost channel via the bot account. The full round-trip must complete in under 500ms.
- **Integration implication**: The Mattermost plugin API must document exactly which HTTP headers are forwarded to plugin handlers and which are stripped, and under which conditions. The authorization header lifecycle (stripped when used for session resolution; passed through otherwise) must be documented at the API contract level, not implied by source code behavior.

### How They Measure Their Own Success

Morgan's clients evaluate the plugin by: uptime (target 99.5% for non-critical integrations, 99.9% for workflow-critical ones), mean time to resolve auth failures (target: < 1 hour from first report), and absence of authorization-related client data leakage incidents.

Morgan measures personal success by: zero undocumented breaking changes encountered in a 6-month window, plugin handling 100 concurrent users without auth errors, and client renewal rate (clients who experience auth failures caused by undocumented platform behavior have a 40% churn rate within 90 days of the incident).

### Frustration Threshold

| Context | Tolerance | What Happens if Exceeded |
|---------|-----------|-------------------------|
| Debugging an auth failure with no log evidence | 2 hours of investigation with no root cause | Files a GitHub issue on the Mattermost repository; notifies client of delay; bills the debug time to Mattermost's undocumented behavior |
| Finding that a documented plugin API behavior changed without a changelog entry | 1 incident | Adds a version-pinning requirement to all client contracts: "plugin only guaranteed on Mattermost vX.Y; upgrade requires re-testing" |
| External service returning 401 because Authorization header was stripped | First incident | Immediately reads plugin_requests.go middleware source to understand stripping logic; files bug report if stripping is unconditional |

### Churn Triggers

- If two undocumented breaking changes occur in the plugin authorization pipeline within a single release cycle — Morgan recommends clients use Mattermost SaaS or migrate to a platform with a more stable plugin API contract.
- If authorization header stripping is not documented at the plugin API contract level within 3 months of a reported bug — Morgan writes an internal compatibility shim and documents the workaround rather than relying on the upstream fix.
- If plugin development requires reading source code to understand basic request pipeline behavior — Morgan's time estimate for new plugin development increases by 30%, and clients receive a "platform documentation surcharge" line item in future contracts.

---

## Persona Priority Matrix

| ID | Persona | Priority | Reason |
|----|---------|----------|--------|
| PER-001 | Alex (End User) | Critical | Highest volume persona. All 7 benchmark areas affect end users directly: search failures, theme bugs, /mute enumeration, DM restrictions, channel access. |
| PER-002 | Jordan (System Admin) | Critical | Configuration persona. All 7 benchmark areas involve an admin decision or admin consequence: plugin policy, theme settings, FTS config, bot exemptions, import management. |
| PER-003 | Morgan (Plugin Developer) | High | Integration persona. Directly affected by plugin authorization pipeline (BR-001) and bot DM restrictions (BR-004). Indirectly affected by import format (BR-007) when building export integrations. |

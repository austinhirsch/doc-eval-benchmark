# User Stories: Mattermost (Benchmark Coverage)

> **Scope note**: These stories cover the 7 benchmark areas. Each story represents a decision a persona must make, not a feature they will use. Every acceptance criterion includes at least one error path with specific error message text. Cross-references to business_rules.md and features.md use consistent IDs.

---

## Overview

**Primary Personas**: PER-001 (Alex, End User), PER-002 (Jordan, System Admin), PER-003 (Morgan, Plugin Developer)

**Related Workflows**: workflows.md#plugin-integration-setup, workflows.md#system-import, workflows.md#user-search-and-theme

---

## US-MM-001: Plugin Authorization Header Pass-Through

**As a** Morgan (Plugin Developer, PER-003)
**Role/Permissions**: Integration Developer — can develop plugins, deploy via Jordan, create bot accounts in development; cannot access system console in production
**I want** every HTTP request I make to a plugin handler to include the Authorization header I set for external service authentication, unchanged, when that header is not a Mattermost session token
**So that** my plugin can successfully authenticate against third-party APIs (Jira, GitHub, custom REST APIs) without me needing to implement a separate header injection workaround at the plugin layer

**Real Why**:
> I'm building a Jira integration plugin. When a user triggers the integration, my plugin calls the Jira REST API with the user's Jira API token in the Authorization header. Mattermost was silently stripping that header. Jira returned 401 unauthorized. My plugin logged the 401 but Mattermost logged nothing — so I had no idea the strip was happening. I spent 6 hours debugging before I read the middleware source code and found the unconditional strip. That's a day I billed my client. The fix is one conditional in the middleware. The documentation should be a paragraph. Neither existed.

**Current Workaround**:
> Pass the external service token in a custom header (`X-External-Auth: Bearer jira-api-token`) and reconstruct an Authorization header inside the plugin handler before making the external API call. This works but requires every plugin to implement a header reconstruction shim and educates developers about a platform quirk rather than fixing the platform.

**Success Metric**:
> Morgan's Jira plugin makes 100 concurrent authenticated requests to the Jira REST API with zero 401 errors attributable to header stripping (baseline: 100% failure rate before fix). Authorization header pass-through adds < 1ms to median plugin request latency. Traceable to PER-003 "How They Measure Their Own Success": plugin handles 100 concurrent users without auth errors.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — external service token passes through correctly
GIVEN I am Morgan, deploying a plugin that calls the Jira REST API
  AND the plugin request includes header "Authorization: Bearer jira-api-token-xyz"
  AND the user's Mattermost session is resolved via a cookie (not via the Authorization header)
WHEN the request is processed by the plugin request middleware
THEN the plugin handler receives the request with header "Authorization: Bearer jira-api-token-xyz" intact
  AND the Jira API call succeeds with HTTP 200
  AND the plugin request log includes: authorization_header_disposition=forwarded

# Session token stripping — Mattermost session token should not reach plugin
GIVEN a request includes header "Authorization: Bearer mattermost-session-token-abc"
  AND this token was used to resolve the current user's Mattermost session
WHEN the request is processed by the plugin request middleware
THEN the plugin handler receives the request WITHOUT the Authorization header
  AND the plugin request log includes: authorization_header_disposition=stripped, reason=session_token_used_for_authentication

# Both cookie session and external auth header present
GIVEN a request includes a session cookie for authentication
  AND the same request includes "Authorization: Bearer external-api-token-123"
  AND the session was resolved via the cookie, not the Authorization header
WHEN the plugin middleware processes the request
THEN the plugin handler receives "Authorization: Bearer external-api-token-123" unchanged
  AND the session is identified correctly (the cookie, not the Authorization header)

# Plugin receives no Authorization header when none was sent
GIVEN a request has no Authorization header
  AND the user session is resolved via cookie
WHEN the plugin middleware processes the request
THEN the plugin handler receives the request with no Authorization header
  AND no header is injected by the middleware
  AND the plugin request log includes: authorization_header_disposition=absent

# Unrecognized auth scheme passes through
GIVEN a request includes "Authorization: ApiKey my-saas-service-key"
  AND this header was not used for session resolution (Mattermost does not support ApiKey scheme)
WHEN the plugin middleware processes the request
THEN the plugin handler receives "Authorization: ApiKey my-saas-service-key" unchanged
  AND the middleware does not modify, redact, or log the key value
```

**Business Rules Applied**:
- BR-001: Authorization headers not used for session resolution MUST pass through unchanged. Authorization headers used for session resolution MUST be stripped.

**How It Looks**:
- **For Morgan (development time)**: In the plugin test suite, Morgan can send a request with a custom Authorization header and assert the plugin handler receives it. The `plugin_test.go` helper exposes the forwarded request headers for inspection.
- **For Morgan (production)**: In plugin server logs, each inbound request includes a structured log line: `"auth_header":"forwarded"` or `"auth_header":"stripped"`. This allows Morgan to confirm the middleware behavior without reading source code.
- **For Jordan (incident diagnosis)**: When a plugin reports external API 401 errors, Jordan queries the plugin request logs for `authorization_header_disposition` and immediately identifies whether the header was stripped.

**Error Paths**:
- **Error: Plugin developer uses a session token as the Authorization header for an external service call**: The token is stripped by the middleware because it was used for session resolution. The external API returns 401. The plugin log shows the 401 from the external service. The Mattermost plugin request log shows `authorization_header_disposition=stripped`. This is correct behavior, not a bug — using a Mattermost session token to authenticate against an external service is a design error in the plugin.
- **Error: Plugin makes a request with no Authorization header and the external API rejects it**: This is not a Mattermost issue. The plugin's own authentication logic must supply the Authorization header. Mattermost passes through what it receives; it does not inject auth headers.

---

## US-MM-002: Premade Theme Selection Under Restricted Settings

**As an** Alex (End User, PER-001)
**Role/Permissions**: Member — can modify own account settings including appearance; cannot access system console
**I want** to be able to select the "Mattermost Dark" premade theme from my Account Settings, regardless of whether the admin has disabled custom themes
**So that** I can reduce screen brightness and eye strain during long work sessions, using an approved built-in theme, without needing to create a custom color scheme

**Real Why**:
> I work 8+ hours a day in Mattermost. The default light theme is hard on my eyes after noon. I tried to switch to the dark premade theme — it's right there in the list — and clicking it did nothing. Then the option appeared grayed out. I filed a ticket saying the dark theme was broken. Jordan spent 30 minutes reproducing it and then realized: he had disabled "Allow Custom Themes" to keep the branding consistent, and that setting also blocked premade themes. He didn't know, I didn't know, and the setting description didn't say anything about premade themes. For 3 weeks, everyone on the team used a theme that hurt their eyes because of a misconfigured setting that wasn't supposed to affect premade themes at all.

**Current Workaround**:
> Use the browser's built-in dark mode override (Firefox's "Force Dark Mode" or Chrome's "Dark Mode for Web Contents") to invert the interface colors. This produces an inverted, low-quality dark mode that breaks Mattermost's color scheme and makes status indicators unreadable.

**Success Metric**:
> Alex can select a premade theme within 30 seconds of opening Account Settings, regardless of the admin's custom theme setting. Theme applies immediately without re-login. Traceable to PER-001 time constraints: theme change task time available 2–3 minutes; success = completed in < 30 seconds.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — premade theme selection when custom themes are disabled
GIVEN I am Alex, logged in to a Mattermost instance where "Allow Custom Themes" = false
WHEN I navigate to Account Settings → Display → Theme
THEN I see the premade theme list: Mattermost Default, Organization, Mattermost Dark, Windows Dark, Solarized Dark
  AND each premade theme option is selectable (not grayed out, not disabled)
  AND I do NOT see the custom theme editor (color pickers, hex input fields, import/export)

# Premade theme applies immediately
GIVEN I am viewing the Theme settings page
  AND "Allow Custom Themes" = false
WHEN I click "Mattermost Dark" from the premade theme list
THEN the interface immediately applies the Mattermost Dark color scheme
  AND I do NOT need to click a separate "Save" button for premade selection
  AND I do NOT need to refresh the page or re-login
  AND on my next login (from any device), the Mattermost Dark theme is applied automatically

# Custom theme editor is hidden when custom themes disabled
GIVEN I am Alex with "Allow Custom Themes" = false
WHEN I open the Theme settings page
THEN I see only the premade theme list
  AND there is NO "Custom Theme" section, color picker, or hex input visible
  AND there is no error message or disabled-state indicator suggesting something is missing

# Custom theme editor is visible when custom themes enabled
GIVEN the admin has set "Allow Custom Themes" = true
WHEN I open the Theme settings page
THEN I see the premade theme list AND the custom theme editor section
  AND I can select a premade theme OR create/edit a custom theme

# Admin disabling custom themes does not revoke a previously set custom theme
GIVEN I previously created and saved a custom theme "Alex's Blue Theme"
  AND the admin then sets "Allow Custom Themes" = false
WHEN I open Mattermost
THEN my custom theme "Alex's Blue Theme" continues to be applied
  AND when I open Theme settings, I see only the premade list (no custom editor)
  AND a note appears: "Your custom theme is active. To change your theme, select a premade option."
```

**Business Rules Applied**:
- BR-002: Premade themes are always selectable regardless of "Allow Custom Themes" setting. The setting restricts custom theme creation only.

**How It Looks**:
- **Theme settings page (custom themes disabled)**: Shows 5 premade theme swatches with labels. Each swatch is a clickable card. The active theme has a checkmark. There is no custom theme section. No grayed-out options. No indication that anything is "disabled" — it simply shows what's available.
- **Theme settings page (custom themes enabled)**: Same 5 premade swatches, plus a "Custom Theme" section below with a color picker and import/export controls.

**Error Paths**:
- **Error: Admin sets "Allow Custom Themes" = false and user tries to access a previously shared custom theme URL**: The URL decoding fails gracefully; user is shown the premade theme list with a message: "Custom themes are not enabled for this server. Select a premade theme."
- **Error: "Organization" premade theme is selected but admin has not configured org branding colors**: Theme applies but renders as the default Mattermost colors. No error state. Admin should configure organization branding if the Organization theme is to look different from default.

---

## US-MM-003: @Mentions and Full-Text Search Return Results Without Cancellation

**As an** Alex (End User, PER-001)
**Role/Permissions**: Member — can search messages in channels they are a member of; cannot search private channels they are not in
**I want** to search for messages containing @mentions or specific terms and receive results within 2 seconds, without the request being cancelled or returning empty results
**So that** I can find the decision that was posted last Tuesday and reference it in today's meeting, without interrupting the colleague who made the decision to ask them to repeat it

**Real Why**:
> I'm in a meeting. Someone asks "when did we decide to use REST instead of GraphQL?" I search "@sarah graphql" in Mattermost. The spinner runs for 4 seconds. Nothing. I try again. Nothing. I say "I can't find it" and everyone wastes 5 minutes reconstructing a decision that was posted 10 days ago. After the meeting I ask Jordan about it. Jordan looks at the server logs. HTTP 499: client closed request. The Postgres search query was running with the `simple` configuration and generating 100,000 result matches for a 3-word query. My browser gave up before the server finished. We've had this problem for 6 months and everyone thought search "just wasn't that good" in Mattermost.

**Current Workaround**:
> Scroll manually through the channel history. Ask the person who made the decision to re-link it. Accept that historical search doesn't work and plan meetings accordingly.

**Success Metric**:
> Search returns the first page of results within 2 seconds for 95% of queries on a Mattermost instance with up to 500,000 posts. Zero HTTP 499 responses for search queries under normal load (< 500 concurrent users). Traceable to PER-001 time constraints: 30 seconds to find a message, of which 2 seconds is search latency; remaining 28 seconds is scanning results.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — search returns results quickly
GIVEN I am Alex in a Mattermost instance with 250,000 posts, Postgres backend, "english" FTS config
WHEN I search for "@sarah graphql"
THEN the search returns the first page of results within 2 seconds
  AND results include posts that mention @sarah and contain the word "graphql" or its stemmed variants
  AND the HTTP response is 200 with a non-empty result set

# Stemmed search — finds morphological variants
GIVEN the post "We decided to run the migration on Sunday" was posted by Sarah
WHEN I search for "running migration"
THEN the result includes Sarah's post
  AND the result does NOT include posts that only contain "run" as part of an unrelated compound word

# Stop word in query — handled gracefully
GIVEN I search for "the decision on graphql"
WHEN the query is processed
THEN stop words ("the", "on") are silently ignored
  AND the search returns results for "decision graphql" using stemming
  AND the result page does NOT show an error for the stop word portions

# @mentions search — Recent Mentions view
GIVEN I have been @mentioned 15 times in the last 7 days across 3 channels
WHEN I click "Recent Mentions" (@ icon in sidebar)
THEN all 15 mentions load within 2 seconds
  AND results are ordered by recency (newest first)
  AND the HTTP status for the underlying search request is 200 (not 499)

# High result volume — no client cancellation
GIVEN a search query that would have generated 100,000 results under the "simple" FTS config
  AND the FTS config is now "english"
WHEN I run the same query
THEN the "english" config's stemming and stop word removal reduces the result set to < 5,000 relevant matches
  AND the first page of results (20 items) is returned within 2 seconds
  AND no HTTP 499 is generated

# Search result count visibility
GIVEN I search for "release notes"
WHEN results appear
THEN the search UI shows an approximate result count ("About N results") if N > 20
  AND I can navigate through pages of results
```

**Business Rules Applied**:
- BR-003: FTS queries must use `english` config (or equivalent language config), never `simple`. Language-aware stemming prevents result set explosion that causes HTTP 499.

**How It Looks**:
- **Search results page**: Left panel shows result list (20 per page). Each result shows: post author, channel name, timestamp, post excerpt with search terms highlighted. Right panel shows the full post in channel context when a result is clicked.
- **Recent Mentions view**: Same layout as search results. Filtered to only @mention events. No search input needed.
- **Load state**: Spinner appears immediately on search submit. Results replace spinner on completion. If 2 seconds pass with no results, a "Still searching..." indicator appears (not a timeout).

**Error Paths**:
- **Error: Search returns zero results for a valid query**: Empty state shows: "No results for '[query]'. Try different words or check your spelling." NOT a generic "search is unavailable" message.
- **Error: Postgres FTS config name is misconfigured (e.g., typo in config setting)**: Server logs the error at ERROR level. Search returns HTTP 500. System console shows a red status for search. Jordan is alerted via the system console health dashboard.
- **Error: Search is run against a private channel the user is not a member of (via direct URL manipulation)**: Results for that channel are silently excluded from the result set. No error message, no indication the channel exists.

---

## US-MM-004: Bot Cannot Bypass Direct Message Restrictions

**As a** Morgan (Plugin Developer, PER-003)
**Role/Permissions**: Integration Developer — creates bot accounts; relies on Jordan to configure bot DM exemptions in production
**I want** my integration's bot account to be subject to the same DM restrictions as regular users by default, so that Jordan can grant explicit DM permission when appropriate, rather than the bot silently bypassing restrictions that Jordan believes are in force
**So that** my plugin can be deployed in compliance-sensitive organizations without creating hidden policy violations, and Jordan can trust that the DM restriction settings shown in the system console accurately represent the bot's actual behavior

**Real Why**:
> My bot integration was sending DMs to users in teams where `RestrictDirectMessage = team`. I didn't know this was a violation — the bot just worked. Jordan did a quarterly compliance audit and found DMs in channels that shouldn't exist under the team's DM policy. When he traced them, they came from my bot. The setting said "restrict to team members" but my bot was sending DMs to users across teams. Jordan had to file a compliance report. Nobody had told him the system bot bypassed the restriction. It wasn't documented anywhere. It was just the behavior.

**Current Workaround**:
> None for Morgan — the bypass was invisible. Jordan manually audits bot DM activity quarterly to verify restriction compliance, accepting that the system console settings may not accurately reflect actual behavior.

**Success Metric**:
> Bot DM creation attempts blocked by team DM restrictions are logged with sufficient detail for Jordan to identify which bot attempted the DM, which user was the target, and which restriction applied. Zero unintended bot DM policy bypass incidents in quarterly audit. Traceable to PER-002 "How They Measure Their Own Success": zero security incidents.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Bot respects team DM restriction by default
GIVEN a team "Engineering" has RestrictDirectMessage = team
  AND a bot "notification-bot" is NOT on the DM exemption list
  AND user "Alice" is a member of team "Engineering"
  AND "notification-bot" is NOT a member of team "Engineering"
WHEN notification-bot attempts to create a DM with Alice
THEN the DM creation fails with permission error
  AND the system log records: bot_id=notification-bot, target_user=alice, team=Engineering, restriction=team, exemption=false, outcome=denied

# Bot on exemption list bypasses restriction
GIVEN the same team "Engineering" with RestrictDirectMessage = team
  AND admin Jordan has added "system-alert-bot" to the DM exemption list
  AND "system-alert-bot" is NOT a member of team "Engineering"
  AND user "Alice" is a member of team "Engineering"
WHEN system-alert-bot attempts to create a DM with Alice
THEN the DM creation succeeds
  AND the system log records: bot_id=system-alert-bot, target_user=alice, team=Engineering, restriction=team, exemption=true, outcome=allowed

# Bot on same team as target — DM always permitted
GIVEN notification-bot is a member of team "Engineering"
  AND user "Alice" is a member of team "Engineering"
  AND RestrictDirectMessage = team
WHEN notification-bot creates a DM with Alice
THEN the DM creation succeeds
  AND no exemption check is required (same-team membership satisfies the restriction)

# Team with no DM restriction — bot DMs always permitted
GIVEN a team "Contractors" has RestrictDirectMessage = any
  AND notification-bot is not a member of "Contractors"
  AND user "Bob" is in "Contractors"
WHEN notification-bot creates a DM with Bob
THEN the DM creation succeeds
  AND the team restriction is not applied

# Exemption list management in system console
GIVEN Jordan is in the System Console → Team Settings → DM Restrictions
WHEN Jordan adds "notification-bot" to the exemption list and saves
THEN notification-bot can create DMs with any user regardless of team DM restrictions
  AND the change is logged in the audit trail: actor=Jordan, action=bot_dm_exemption_added, bot=notification-bot, timestamp=[time]
  AND the change takes effect immediately (no server restart required)
```

**Business Rules Applied**:
- BR-004: System bots subject to `RestrictDirectMessage` settings unless on admin exemption list. BR-004a: Exemption list allows bypass. BR-004b: Same-team membership always permits DM.

**How It Looks**:
- **For Morgan (development)**: When Morgan's bot tries to create a DM and is denied, the API response is HTTP 403 with body: `{"message": "Direct message restricted by team settings. Contact your system administrator to add this bot to the DM exemption list."}`.
- **For Jordan (system console)**: Team settings page includes a "Bot DM Exemptions" section listing current exempt bots with an "Add bot" input. Jordan types the bot username; a typeahead suggests matching bots.

**Error Paths**:
- **Error: Plugin calls CreateDirectChannel with a bot that is blocked by DM restriction**: API returns HTTP 403. Plugin should surface this to the end user as: "Unable to send you a direct message due to your team's communication settings. Contact your administrator." NOT as a generic error.
- **Error: Jordan tries to add a username to the exemption list that is not a bot account**: System console returns: "Only bot accounts can be added to the DM exemption list. [username] is a regular user account."

---

## US-MM-005: Newly Created Channel is Immediately Usable

**As an** Alex (End User, PER-001)
**Role/Permissions**: Member — can create channels if team permissions allow; cannot access system configuration
**I want** to be able to post a message in a channel immediately after I create it, without seeing "Channel not found" errors
**So that** I can start using a new project channel right away instead of waiting an unknown amount of time for it to "become available" on the server

**Real Why**:
> I created a channel for the Q2 planning project. I saw it in my sidebar. I clicked on it. I typed the first message and hit Enter. Error: "Channel not found." The channel was right there in my sidebar. I refreshed the page. It was gone from the sidebar too. I created it again. Same thing. I opened a ticket for Jordan. Jordan spent 45 minutes diagnosing. It turned out we were running Mattermost with read replicas and the newly created channel wasn't in the local cache, so when my next read hit a replica that hadn't caught up yet, it returned "not found." Jordan had to explain database replication lag to me to explain why a channel I just created wasn't found. That's not an acceptable user experience.

**Current Workaround**:
> Wait 30–60 seconds after creating a channel before trying to use it. Jordan has added an internal runbook note: "After channel creation on the prod instance, wait 30 seconds before using the channel."

**Success Metric**:
> Zero "channel not found" errors in the 5-second window immediately following channel creation by the creating user on the creating node. Traceable to PER-001 time constraints: Alex expects channel load < 1 second; "channel not found" error causes frustration threshold exceeded immediately.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Happy path — channel immediately usable after creation (read replica deployment)
GIVEN Mattermost is deployed with a primary database and 2 read replicas
  AND replica replication lag is approximately 200ms under load
  AND the local cache layer is enabled
WHEN I create a channel "q2-planning"
THEN the channel is immediately available for posting without any wait
  AND a message I send in "q2-planning" within 1 second of creation is accepted with HTTP 200
  AND I do NOT see "Channel not found" at any point in the creation-to-first-use flow

# Creating node serves from cache during replication lag
GIVEN "q2-planning" was just created (< 200ms ago)
  AND the read replicas have not yet replicated the channel record
WHEN I click on "q2-planning" in my sidebar
THEN the channel view loads from the local cache on the creating node
  AND the channel is displayed correctly with no error
  AND I can type and send a message

# Cache write failure does not prevent channel creation
GIVEN the local cache is temporarily unavailable (e.g., memory pressure, cache restart)
WHEN I create a channel "q2-planning"
THEN the channel is created successfully in the primary database
  AND the API returns HTTP 201 with the channel data
  AND the server logs record a WARNING: "Cache write failed for channel [id]; channel created in database"
  AND I can use the channel (reads fall back to primary database if cache miss)

# Channel readable on same node after explicit cache miss
GIVEN I created "q2-planning" and the local cache TTL has expired (cache entry evicted)
WHEN I navigate to "q2-planning"
THEN the channel loads from the database (now replicated to all replicas)
  AND no error is shown
  AND the channel data is re-cached for subsequent reads
```

**Business Rules Applied**:
- BR-005: Channel MUST be written to local cache before channel creation returns to caller. Cache write failure must not fail the channel creation.

**How It Looks**:
- **Channel creation flow**: User clicks "+" next to Channels → enters name → clicks "Create Channel" → channel appears in sidebar AND is immediately clickable and postable. No "preparing channel" spinner. No delay.
- **If cache write fails silently**: User experience is unchanged. Channel is created, works correctly. The warning appears only in server logs visible to Jordan.

**Error Paths**:
- **Error: Database write fails (channel not created)**: API returns HTTP 500. No channel appears in sidebar. No cache write attempted. User sees: "There was a problem creating the channel. Please try again."
- **Error: Channel name conflicts with existing channel**: API returns HTTP 400 with body: `{"message": "A channel with that name already exists. Channel names must be unique within a team."}`. No cache write. User must choose a different name.

---

## US-MM-006: /mute Slash Command Error Messages Reveal No Channel Structure

**As an** Alex (End User, PER-001)
**Role/Permissions**: Member — can use slash commands in joined channels; cannot access private channels they are not a member of
**I want** the `/mute` command to return the same error message whether a channel doesn't exist, is private, or I'm not a member of it
**So that** I can mute channels I accidentally navigate to without inadvertently learning which private channels exist in my organization

**Real Why**:
> I started typing channel names into `/mute` to test it after joining a new team. I noticed something: `/mute #project-alpha` returned "You are not a member of this channel." but `/mute #definitely-not-real-123abc` returned "Channel not found." These are different messages. That means if I type a channel name and get the "not a member" message, I know the channel exists — even if it's private. I wasn't doing this maliciously, but I spent 10 minutes mapping out which channels existed before I realized what I was doing. Anyone who noticed this difference could do the same thing systematically.

**Current Workaround**:
> None for the security exposure — it exists regardless of what users do. Jordan is unaware the enumeration is possible.

**Success Metric**:
> Zero distinct error messages for channel-access denial scenarios via `/mute`. The error message does not change based on whether the channel exists, is private, or the user is not a member. Traceable to BR-006: differential messages enable enumeration; uniform message prevents it.

**Priority**: P0 (Critical)

**Acceptance Criteria**:

```gherkin
# Private channel exists, user not a member — uniform error
GIVEN private channel "#exec-planning" exists
  AND I am NOT a member of "#exec-planning"
WHEN I run "/mute #exec-planning"
THEN I receive an ephemeral message: "That channel could not be found, or you don't have permission to access it."
  AND the message is visible only to me (not posted to any channel)

# Channel does not exist — same error message
GIVEN no channel named "#definitely-fake-9999" exists in this team
WHEN I run "/mute #definitely-fake-9999"
THEN I receive the SAME ephemeral message: "That channel could not be found, or you don't have permission to access it."
  AND I CANNOT distinguish this response from the private-channel-exists response

# Archived channel — same error message
GIVEN public channel "#old-project" was archived 3 months ago
WHEN I run "/mute #old-project"
THEN I receive the SAME ephemeral message: "That channel could not be found, or you don't have permission to access it."

# Success case — user is a member and channel exists
GIVEN I am a member of public channel "#general"
  AND "#general" is not currently muted
WHEN I run "/mute #general"
THEN "#general" is muted
  AND I receive: "You will no longer be notified about new messages in #general."
  AND the response is visible only to me

# /mute already muted channel
GIVEN "#general" is already muted
WHEN I run "/mute #general"
THEN I receive: "#general is already muted. Use /unmute to receive notifications again."

# Server-side logging preserves diagnostic detail
GIVEN I run "/mute #exec-planning" and the underlying reason is "not a member"
WHEN the slash command handler processes the request
THEN the server log records at DEBUG level: user=alex, command=/mute, channel=exec-planning, underlying_error=user_not_member, user_facing_message=uniform_access_denial
  AND the server log does NOT expose this detail in the HTTP response
```

**Business Rules Applied**:
- BR-006: Error messages for channel-access denial must be identical regardless of whether the channel exists, is private, or is archived. Server-side logs may record specific details for diagnostic purposes.

**How It Looks**:
- **Success ephemeral**: Green/neutral system message visible only to the user who ran the command: "You will no longer be notified about new messages in #general."
- **Error ephemeral**: Same styling as success, neutral tone: "That channel could not be found, or you don't have permission to access it." No visual distinction between success and error states that would allow inference of channel existence.

**Error Paths**:
- **Error: `/mute` with no argument**: Returns usage help: `/mute [channel-name]` — mutes the specified channel. Mutes the current channel if no name is given." (If no argument provided and the user is in a channel, mutes the current channel as a convenience.)
- **Error: `/mute` argument is a DM or GM thread handle**: Returns: "Direct messages and group messages cannot be muted with /mute. To manage DM notifications, go to Account Settings → Notifications."

---

## US-MM-007: Import from Zip Archive Selects the Correct Manifest

**As a** Jordan (System Administrator, PER-002)
**Role/Permissions**: System Admin — can run data imports; can access system console import management
**I want** the zip import tool to use only the root-level `.jsonl` file as the import manifest, and to tell me clearly which file it selected before the import begins
**So that** I can verify the import will use the correct manifest before any data is written to the database, and understand immediately if the archive structure is wrong

**Real Why**:
> I was running a Mattermost import from a Slack export zip. The zip had a root-level `slack_export.jsonl` and several subdirectories with attachment metadata in `attachments/metadata.jsonl`. The importer picked `attachments/metadata.jsonl` as the manifest. The metadata file had valid JSON — it just had a completely different schema. The validation ran, produced 400 errors that referenced field names that weren't in the Mattermost import schema, and I had no idea what was wrong. I spent 3 hours with the import docs before another admin told me the importer had selected the wrong file. The fix was to know which file the importer is using. This should be the first thing it tells you.

**Current Workaround**:
> Before every import, Jordan manually extracts the zip and inspects the directory structure to verify that only one root-level JSONL exists, and that subdirectory JSONLs have clearly different names. This takes 5–10 minutes per import.

**Success Metric**:
> Import dry-run report clearly states which file was selected as the manifest, including its path within the archive and the entry count. If the wrong file would be selected, the import fails with an error that names the file and explains why it was rejected. Jordan completes an import on first attempt within 30 minutes. Traceable to PER-002 time constraints: import must complete in a maintenance window.

**Priority**: P1 (High)

**Acceptance Criteria**:

```gherkin
# Happy path — single root-level JSONL, import proceeds correctly
GIVEN an archive "import.zip" with structure:
  - import.jsonl (root level, valid Mattermost import manifest, 5,000 entries)
  - attachments/metadata.jsonl (subdirectory, different schema)
  - attachments/file1.png
WHEN I initiate the import in the system console
THEN the import dry-run displays: "Manifest detected: import.jsonl (root level). Entries: 5,000."
  AND the import does NOT attempt to use attachments/metadata.jsonl as a manifest
  AND after I confirm, the import proceeds using import.jsonl

# Subdirectory JSONL is ignored as manifest candidate
GIVEN an archive containing only subdirectory-level JSONLs and no root-level JSONL:
  - attachments/metadata.jsonl
  - users/profile_data.jsonl
WHEN I initiate the import
THEN the import fails immediately with:
  "No import manifest found. The archive must contain a .jsonl file at the root level.
   Found .jsonl files in subdirectories: attachments/metadata.jsonl, users/profile_data.jsonl
   These files cannot be used as the import manifest."
  AND no data is written to the database

# Multiple root-level JSONLs — ambiguous, fail with clear error
GIVEN an archive with:
  - import.jsonl (root level)
  - backup.jsonl (root level)
WHEN I initiate the import
THEN the import fails with:
  "Multiple .jsonl files found at root level: import.jsonl, backup.jsonl.
   Import archives must contain exactly one root-level manifest file.
   Remove or rename extra files and retry."
  AND no data is written to the database

# Malformed zip archive
GIVEN I upload a file that is not a valid zip archive
WHEN the import tool tries to process it
THEN the import fails with: "Could not open the archive. Verify the file is a valid zip archive."
  AND the error appears immediately without processing

# Dry-run validation finds schema errors in root-level manifest
GIVEN a root-level import.jsonl that passes file selection (is root-level)
  BUT contains entries that fail Mattermost import schema validation (e.g., missing required field "type")
WHEN the import runs validation
THEN validation output shows: "Validation failed. 3 errors found:"
  - "Line 47: missing required field 'type'"
  - "Line 891: unknown channel type 'broadcast'"
  - "Line 2044: user email must be a valid email address, got: 'not-an-email'"
  AND the import does NOT execute
  AND no data is written to the database
```

**Business Rules Applied**:
- BR-007: Only root-level `.jsonl` files may be considered as import manifests. Subdirectory `.jsonl` files are excluded regardless of content. Import must fail with a specific, actionable error if no root-level manifest is found.

**How It Looks**:
- **Import initiation screen**: Jordan uploads the zip archive. Before any data is written, the system shows: a file tree diagram of the archive structure, a highlighted indicator on the selected manifest file ("This file will be used as the import manifest"), and an entry count.
- **Validation step**: After manifest selection, a validation step shows a progress bar and produces a list of validation errors or a "Validation passed — ready to import" confirmation.
- **After successful import**: System console shows: import job completed, entries processed (N/N), time taken, any warnings (non-fatal skipped records).

**Error Paths**:
- **Error: Archive is valid but manifest is empty (0 entries)**: "The manifest file (import.jsonl) contains 0 entries. Nothing to import."
- **Error: Archive is larger than the configured maximum import size**: "Import archive exceeds the maximum allowed size of [N GB]. Break the archive into smaller segments and import sequentially."
- **Error: Import is interrupted mid-execution (server restart, timeout)**: Import job shows status "Failed — partial" in the system console. Jordan sees: "Import was interrupted after processing N/M entries. No partial data was committed. The import can be retried from the beginning."

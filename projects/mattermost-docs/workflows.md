# Workflows: Mattermost (Benchmark Coverage)

> **Scope note**: These 3 workflows cover the 7 benchmark areas by tracing end-to-end interaction paths through the features and business rules. Each workflow documents the before-app state, the step-by-step flow with actors and system responses, decision points with both branches, failure paths, and edge cases.

---

## Workflow Index

1. [Plugin Integration Setup](#workflow-1-plugin-integration-setup-morgan) — Morgan's bot plugin, from API token to authenticated external service call
2. [System Import](#workflow-2-system-import-jordan) — Jordan's zip import, from archive preparation to validated execution
3. [User Search and Theme Customization](#workflow-3-user-search-and-theme-customization-alex) — Alex's search session and theme change

---

## Workflow 1: Plugin Integration Setup (Morgan)

### Overview

This workflow traces a plugin developer's experience from initial token creation through first authenticated external service call. It covers the Authorization header lifecycle (BR-001) and bot DM restriction behavior (BR-004), as these are the two points in the plugin setup workflow where undocumented platform behavior has caused production incidents.

**Actors**: Morgan (Plugin Developer, PER-003), Jordan (System Admin, PER-002), Mattermost Platform, External API (Jira in this scenario), Plugin Handler

### Before-Workflow State

Morgan has a working plugin codebase that integrates with a third-party task management API (Jira). The plugin was previously built for Slack, where the authentication model was simple: a single `xoxb-` bot token in the Authorization header of every Slack API call. Morgan is porting the plugin to Mattermost.

The key difference: in Mattermost, the platform handles session authentication separately from plugin authentication. When a user triggers the plugin, the incoming HTTP request may carry the user's Mattermost session token — but the plugin also needs to call Jira with a Jira API token. These are two different tokens for two different purposes.

**Before-app behavior**: Morgan sends a test request with `Authorization: Bearer jira-api-token` to trigger the plugin. The plugin calls Jira. Jira returns 401 Unauthorized. Morgan checks Jira's API logs: the request arrived without an Authorization header. Morgan checks Mattermost's plugin logs: no error. Morgan reads the source code of `app/plugin_requests.go` and finds the unconditional strip. This takes 4–6 hours to diagnose.

**After-fix behavior**: Morgan sends the same request. The plugin receives the Jira token in the Authorization header. Jira returns 200. The workflow below describes the correct behavior.

---

### Happy Path: Morgan sets up and verifies an authenticated plugin integration

**Actors**: Morgan, Jordan, Mattermost Platform, Jira API

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Morgan | Creates a Mattermost bot account in the development instance via the admin API: `POST /api/v4/bots` with `display_name: "Jira Integration Bot"` | System creates bot account, returns `bot_user_id` and `token` | T+0 |
| 2 | Morgan | Stores the Jira API token (`jira-api-token-xyz`) in the plugin's key-value store, associated with the Mattermost user's ID | Mattermost KV store persists the encrypted token | T+5s |
| 3 | Morgan | Runs a test: sends a simulated user-triggered webhook to the plugin endpoint, with `Cookie: MMAUTHTOKEN=mattermost-session-token` (session resolved via cookie) AND `Authorization: Bearer jira-api-token-xyz` (external service token) | Plugin request middleware processes the request | T+10s |
| 4 | System | **[Authorization Header Decision Point]** Middleware evaluates: "Was this Authorization header used to resolve the session?" → Session was resolved via the MMAUTHTOKEN cookie, NOT the Authorization header | Authorization header is NOT stripped; it is forwarded to the plugin handler unchanged | T+10.001s |
| 5 | Morgan's Plugin Handler | Receives request with `Authorization: Bearer jira-api-token-xyz` intact | Plugin logs: `Received auth header: present, forwarded` | T+10.002s |
| 6 | Morgan's Plugin Handler | Calls Jira REST API: `GET /rest/api/3/issue/PROJ-123` with `Authorization: Bearer jira-api-token-xyz` | Jira authenticates the request with the Jira token; returns issue data | T+150ms |
| 7 | Morgan's Plugin Handler | Returns the Jira issue data to the Mattermost user as a formatted message | Mattermost posts the message in the requesting user's channel | T+200ms |
| 8 | Morgan | Verifies the complete round-trip: user trigger → plugin receives auth header → external API authenticated → data returned | End-to-end latency: ~200ms, well within the 500ms budget | T+210ms |

**[Decision Point: Was the Authorization header used for session resolution?]**

- **Yes (session token in Authorization header)**: Header is stripped before forwarding. Plugin handler receives no Authorization header. If the plugin expected a Jira token here, the external API will return 401. Morgan must use a different header delivery method (KV store lookup, `X-Plugin-Auth` custom header) or ensure the Jira token is in the Authorization header while the Mattermost session is provided via a different mechanism (cookie, query parameter).
- **No (session resolved by other means — cookie, query param)**: Header is forwarded unchanged. This is the common case for user-triggered integrations via the web client (which uses a session cookie, not a Bearer token in the Authorization header).

---

### Failure Path 1: Session Token in Authorization Header (Wrong Auth Method)

**Entry point**: Step 3 of happy path. Morgan sends the Mattermost session token as `Authorization: Bearer mattermost-session-token-abc`.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 3a | Morgan | Sends request with `Authorization: Bearer mattermost-session-token-abc` | Session IS resolved via this Authorization header | T+10s |
| 4a | System | Middleware evaluates: "Was this Authorization header used to resolve the session?" → Yes | Authorization header IS stripped before forwarding | T+10.001s |
| 5a | Morgan's Plugin Handler | Receives request WITHOUT an Authorization header | Plugin attempts to call Jira without an auth header | T+10.002s |
| 6a | Jira API | Receives request with no Authorization header | Returns HTTP 401 Unauthorized | T+160ms |
| 7a | Morgan's Plugin Handler | Logs: `External API error: 401 Unauthorized from Jira` | Mattermost logs: `plugin_request_auth_disposition=stripped, reason=session_token_used_for_authentication` | T+161ms |
| 8a | Morgan | Reads plugin log, sees Jira 401. Reads Mattermost plugin request log, sees `auth_disposition=stripped` | Understands: the Authorization header was the session token; it was correctly stripped; must use KV store to deliver Jira token separately | T+161ms + 5 min diagnosis |

**Resolution**: Morgan stores the Jira token in the Mattermost plugin KV store. When the plugin handler is called, it retrieves the Jira token from the KV store and adds it to the outgoing Jira API request. The Mattermost session token never touches the Jira call.

---

### Failure Path 2: Bot DM Attempt Blocked by Team Restriction

**Context**: After the plugin is deployed to Jordan's production instance, Morgan's bot tries to send a DM to a user who is on a team where `RestrictDirectMessage = team`. The bot is not a member of that team.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Morgan's Bot | Plugin triggers: `POST /api/v4/channels/direct` to create a DM with user Alice | Mattermost evaluates the DM creation: bot identity, target user, team membership, restriction setting | T+0 |
| 2 | System | **[DM Restriction Decision Point]** Checks: bot `jira-integration-bot` is not on the exemption list AND is not on team "Engineering" AND team "Engineering" has `RestrictDirectMessage = team` | DM creation is denied | T+0.005s |
| 3 | System | Returns HTTP 403: `{"message": "Direct message restricted by team settings. Contact your system administrator to add this bot to the DM exemption list."}` | System log records: bot_id=jira-integration-bot, target_user=alice, team=Engineering, restriction=team, exemption=false, outcome=denied | T+0.006s |
| 4 | Morgan's Plugin | Receives HTTP 403, logs the error, returns user-facing message: "Unable to send you a DM due to your team's settings. Contact Jordan (admin) if you need DM notifications enabled for this bot." | — | T+0.007s |
| 5 | Morgan | Contacts Jordan with the specific error. Jordan opens System Console → Team Settings → DM Exemptions for team "Engineering" | — | T+5 min |
| 6 | Jordan | Types `jira-integration-bot` in the "Add bot to DM exemption list" field, saves | System adds bot to exemption list. Audit log: actor=Jordan, action=bot_dm_exemption_added, bot=jira-integration-bot, team=Engineering | T+6 min |
| 7 | Morgan's Bot | Retries DM creation with user Alice | Exemption check passes; DM channel created successfully | T+7 min |

**[Decision Point: Is the bot on the exemption list?]**

- **Yes**: DM creation proceeds regardless of team membership or DM restriction setting.
- **No**: Bot must be on the same team as the target user to send DMs when `RestrictDirectMessage = team`.

---

## Workflow 2: System Import (Jordan)

### Overview

This workflow traces a system administrator's bulk data import from a third-party tool, covering manifest detection (BR-007) and the validation gate that prevents partial imports. Two common failure paths are documented: nested JSONL manifest confusion and schema validation failure.

**Actors**: Jordan (System Admin, PER-002), Mattermost Import System, Database

### Before-Workflow State

Jordan's organization has exported their historical Slack workspace data using a Slack export tool. The Slack exporter produced a zip archive containing:
- `slack_export.jsonl` (root level — actual Mattermost-format manifest)
- `attachments/` (directory containing uploaded files)
- `attachments/file_metadata.jsonl` (attachment metadata in a different schema)
- `channels/` (directory)
- `channels/history.jsonl` (channel history dump in a different schema)

Jordan needs to import this data into the Mattermost instance during a scheduled maintenance window starting at 2:00 AM on Sunday. The import must complete before 4:00 AM when the instance comes back online.

**Before-fix behavior (the bug)**: The importer scans the zip for any `.jsonl` file and finds `attachments/file_metadata.jsonl` first (alphabetical path order). It selects this as the manifest. Validation runs against `file_metadata.jsonl` using the Mattermost import schema. Everything fails: field names don't match, required fields are missing. Jordan gets 400 validation errors with no indication that the wrong file was selected. Jordan re-reads the import docs, confirms the archive structure looks correct, tries again. Same result. Spends 3 hours before another admin suggests checking which file was actually selected.

**After-fix behavior**: The importer selects only root-level `.jsonl` files. `slack_export.jsonl` is selected. Dry-run report names the file. Jordan confirms. Import proceeds.

---

### Happy Path: Jordan imports Slack export data using the correct manifest

**Actors**: Jordan, Mattermost Import System, Database

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Jordan | Opens System Console → Bulk Import → New Import | Import UI shows: upload zone, options for dry-run validation, import concurrency | T+0 |
| 2 | Jordan | Uploads `slack_mattermost_export.zip` (350MB) | System receives the archive; immediately begins manifest detection | T+0 → T+3s (upload) |
| 3 | System | **[Manifest Detection]** Reads the zip central directory (no full extraction). Identifies all `.jsonl` files by path. Filters to root-level only (path depth = 1). Finds: `slack_export.jsonl` (root). Ignores: `attachments/file_metadata.jsonl`, `channels/history.jsonl` (subdirectory) | Detection complete in < 1 second | T+4s |
| 4 | System | Displays dry-run summary to Jordan: "Manifest detected: `slack_export.jsonl` (root level). Scanning entries..." | Jordan sees the filename — can verify it's the correct file | T+4s |
| 5 | System | Validates manifest: reads `slack_export.jsonl` line by line, validates each entry against the import schema | Validation progress bar: 0% → 100% (takes ~25 seconds for 50,000 entries) | T+4s → T+29s |
| 6 | System | Validation complete: "Validation passed. 50,000 entries valid. 3 warnings (non-fatal): [list]" | Shows: channel count, user count, post count, attachment count. Estimated import time: ~18 minutes. | T+29s |
| 7 | Jordan | Reviews the summary, reads the 3 warnings, decides they are acceptable, clicks "Begin Import" | — | T+35s |
| 8 | System | Begins import execution. Writes to database in batches of 500 entries. Import progress visible in real-time: "15,000/50,000 entries processed (30%)." | — | T+35s → T+18min |
| 9 | System | Import complete: "Import finished. 50,000 entries processed. 3 skipped (see warnings). Time: 17m 42s." | Jordan verifies: posts visible in Mattermost, user accounts imported, channels created | T+18min |

---

### Failure Path 1: No Root-Level JSONL Found

**Entry point**: Step 3 above. Jordan uploads an archive where all `.jsonl` files are in subdirectories.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 3a | System | Reads zip central directory. Identifies `.jsonl` files: `attachments/file_metadata.jsonl`, `channels/history.jsonl`. Filters to root-level. Result: none. | — | T+4s |
| 4a | System | Import fails immediately. Displays: "No import manifest found. The archive must contain a .jsonl file at the root level. Found .jsonl files in subdirectories: attachments/file_metadata.jsonl, channels/history.jsonl. These files cannot be used as the import manifest. Restructure the archive so the manifest is at the root level." | No data written to database | T+4s |
| 5a | Jordan | Reads the error. Understands: the real manifest (produced by the export tool) is named `slack_export.jsonl` and was accidentally placed in a subdirectory during zip creation. Jordan recreates the archive with `slack_export.jsonl` at the root level. | — | T+4s + 5 min prep |
| 6a | Jordan | Uploads the corrected archive | Manifest detected correctly; proceeds to happy path Step 4 | T+10 min |

**Key difference from the old behavior**: The old behavior did not display which file it selected or why. Jordan received schema validation errors that appeared to be about the manifest — but were actually about the wrong file. The new error message names the rejected files and explains why they were rejected (not at root level), which is immediately actionable.

---

### Failure Path 2: Manifest Detected but Validation Fails

**Entry point**: Step 5 above. The root-level `.jsonl` is correctly detected, but it contains schema errors.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 5b | System | Reads manifest, begins validation. Line 892: entry is missing required field `"type"`. Line 2044: user record has `"email": "not-an-email"`. Line 15,332: post references `channel_id: "CH_unknown"` which does not exist in the manifest. | Validation continues to completion, collecting all errors | T+4s → T+29s |
| 6b | System | Validation failed: "3 errors found in manifest. No data was imported." Lists: Line 892 (missing `type`), Line 2044 (invalid email), Line 15,332 (unknown channel reference). | Jordan sees the full list of errors with line numbers | T+29s |
| 7b | Jordan | Exports the manifest, opens it at lines 892, 2044, and 15332 in a text editor. Corrects: adds `"type": "post"` to line 892, fixes the email format, adds the missing channel to the manifest. Saves and re-zips. | — | T+29s + 20 min correction |
| 8b | Jordan | Re-uploads the corrected archive | Validation passes; import proceeds | T+50 min |

**Important**: No data is written to the database at any point in either failure path. The validation gate is fully pre-flight.

---

## Workflow 3: User Search and Theme Customization (Alex)

### Overview

This workflow traces Alex's two most common interaction patterns during a typical workday: using search to retrieve prior decisions (BR-003) and changing the display theme (BR-002). These are independent interactions but are documented together because they both originate from Alex's experience of Mattermost as a daily tool, and both have failure modes that Alex experiences as "something is broken" rather than "I hit a configured restriction."

**Actors**: Alex (End User, PER-001), Mattermost Server, Postgres Database, React Client

### Before-Workflow State

Alex is in a planning meeting. A decision was made last week about the API architecture. Alex cannot remember which channel the decision was posted in but knows who made the post: Jamie.

**Before-app behavior (for search)**: Alex would have scrolled through channel history manually, or asked Jamie to re-link the message in the current meeting. Both options take 5+ minutes and interrupt the flow.

**Current (buggy) behavior**: Alex searches for `@Jamie API architecture`. The Postgres FTS query uses the `simple` configuration. The result set includes every document containing the words "jamie", "api", "architecture" without any stemming. The result set is enormous. The client's HTTP request times out after 4 seconds. Alex sees: nothing. Tries again. Same result.

**After-fix behavior**: `english` FTS config is used. Stemming reduces the result set to relevant matches. Results appear in 1.8 seconds.

---

### Segment A: Alex searches for a prior decision during a meeting

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Alex | Presses Cmd+K (search bar shortcut) | Search modal opens | T+0 |
| 2 | Alex | Types "@jamie api architecture" | Search input captured; no query sent yet | T+2s (typing) |
| 3 | Alex | Presses Enter | Client sends search request: `GET /api/v4/posts/search?terms=@jamie+api+architecture` | T+3s |
| 4 | System | **[FTS Configuration Selection]** Postgres FTS query builder constructs: `to_tsquery('english', 'jamie:* & api:* & architecture:*')` against the `posts` table. The `english` config stems "api" and "architecture" to their normalized forms; tokenizes "@jamie" to the user ID of Jamie's account. | Query plan uses GIN index on tsvector column | T+3s |
| 5 | Database | Executes FTS query with `english` config | Returns top 20 matching posts, ordered by relevance and recency | T+3s → T+4.8s (1.8s query time) |
| 6 | System | Returns HTTP 200 with 20 results | — | T+4.9s |
| 7 | Alex | Sees search results: a list of posts from Jamie about API decisions. The third result is the architecture decision from last Tuesday. | Results rendered in client in < 200ms | T+5.1s |
| 8 | Alex | Clicks the result | Client navigates to the message in its original channel, with full thread context | T+5.2s |
| 9 | Alex | Copies the post link and shares it in the meeting | End-to-end: ~5 seconds from search to linked result | T+5.5s |

**[FTS Configuration Decision Point]**

The correct behavior at Step 4 depends on the FTS config selection:

- **`english` config (correct)**: Stemming reduces "architecture" to its root; stop words filtered; result set is < 200 relevant posts; query returns in 1.8s; HTTP 200.
- **`simple` config (bug)**: No stemming; no stop word filtering; "architecture" matches every document with that exact string AND all stemmed forms as separate tokens; result set could be 50,000+ records; query takes > 4 seconds; client cancels request; HTTP 499.

---

### Failure Path A1: HTTP 499 from FTS Config Problem

**Entry point**: Step 4, but `simple` config is used (the bug state).

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 4a | System | Postgres FTS query uses `simple` config: `to_tsquery('simple', 'jamie & api & architecture')` | `simple` config produces a query that matches 73,000 documents. Postgres begins returning results. | T+3s |
| 5a | Database | Attempts to return 73,000 results, applying limit | Query is still running at T+7s | T+3s → T+7s |
| 6a | Client | HTTP request timeout reached at T+7s | Client closes the HTTP connection. Mattermost server receives ECONNRESET. Server records HTTP 499 in access log. | T+7s |
| 7a | Alex | Sees: search spinner disappears, no results, no error message | Alex retries. Same result. 3rd attempt: same. | T+7s |
| 8a | Alex | Concludes search is broken. Sends Jordan a Slack: "Search doesn't work, getting nothing." | — | T+7s + 2 min |
| 9a | Jordan | Checks server logs: `GET /api/v4/posts/search 499 7024ms` — sees HTTP 499. Identifies: client cancelled request. Checks Postgres slow query log: the FTS query was using `simple` config. | Jordan identifies the root cause in < 15 minutes | T+20 min |
| 10a | Jordan | Updates the FTS configuration setting in system console to `english`. No server restart required. | Configuration takes effect for subsequent queries | T+22 min |
| 11a | Jordan | Tells Alex: "Search should work now." Alex re-runs the search. Results in 1.8 seconds. | Incident resolved | T+25 min |

---

### Segment B: Alex changes the display theme to Mattermost Dark

*This segment is independent of Segment A — it occurs later in the same day, after Alex's eyes have become fatigued from the bright default theme.*

**Before-workflow state**: Alex has been using the default Mattermost theme (light background) since joining the organization. Jordan configured the Mattermost instance with `Allow Custom Themes = false` to prevent users from creating garish color schemes that might conflict with company branding. Jordan did not realize this setting also prevented selection of built-in premade themes.

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1 | Alex | Clicks account menu → Account Settings → Display → Theme | Theme settings page loads. Shows premade theme list: Mattermost Default (active checkmark), Organization, Mattermost Dark, Windows Dark, Solarized Dark. No custom theme editor section. | T+0 |
| 2 | Alex | **[Theme Availability Decision Point]** Sees all 5 premade themes are available (not grayed out). Custom theme section is absent (correct behavior when custom themes disabled). | — | T+0 |
| 3 | Alex | Clicks "Mattermost Dark" swatch | Client sends preference update: `PUT /api/v4/users/[alex-id]/preferences` with `{theme: "mattermostDark"}` | T+2s |
| 4 | System | Validates: is "mattermostDark" a valid premade theme ID? → Yes. Saves preference to user record. | HTTP 200. User preference updated. | T+2.2s |
| 5 | Client | Receives HTTP 200. Updates Redux store with new theme. Re-renders entire UI with Mattermost Dark color scheme. | No page reload. No re-login. Instant visual change. | T+2.3s |
| 6 | Alex | Sees: entire Mattermost interface is now dark. Closes Settings. Continues working. | — | T+2.5s |

**[Theme Decision Point]**

The rendering decision in Step 2 depends on how the client evaluates the `isCustomThemesEnabled` flag:

- **Correct behavior (after fix)**: The premade theme swatches are rendered unconditionally. The custom theme editor section is rendered only when `isCustomThemesEnabled = true`. These are two separate rendering decisions.
- **Bug behavior (before fix)**: A single conditional wraps both the premade swatches AND the custom theme editor: `if (isCustomThemesEnabled) { render all theme options }`. When `isCustomThemesEnabled = false`, both premade and custom options are hidden/disabled. Alex sees only the active theme with no other selectable options.

---

### Failure Path B1: Admin Has Disabled Custom Themes (Bug State — Premade Themes Also Blocked)

*This path describes the behavior before the fix was applied.*

| Step | Actor | Action | System Response | Timing |
|------|-------|--------|-----------------|--------|
| 1b | Alex | Opens Account Settings → Display → Theme | Theme page loads. Shows current active theme (Mattermost Default). | T+0 |
| 2b | Alex | Looks for the premade theme list | The premade theme list is not rendered. Only the current active theme is shown with no other selectable options. There is no error message. The UI simply does not show the theme options. | T+0 |
| 3b | Alex | Tries clicking on the "Mattermost Dark" text (if it appears as a label but not as a clickable swatch) | No response. The option is either absent or visually disabled. | T+2s |
| 4b | Alex | Interprets the behavior as: the dark theme feature is broken | Files a support ticket: "The dark theme option doesn't work" | T+5 min |
| 5b | Jordan | Receives ticket. Opens the same page in his admin account. Sees the premade theme options (because Jordan's admin account has a different setting?) — actually, both accounts should see the same behavior since `Allow Custom Themes` is a server-wide setting. Jordan sees no themes either. | Jordan reads the `Allow Custom Themes` setting in the console. It says "false." Jordan does not understand why this would block premade themes. | T+20 min |
| 6b | Jordan | Temporarily re-enables `Allow Custom Themes = true` to unblock users. Plans to file a bug report. | Alex can now select premade themes. But ALL users can also create custom themes, which was not Jordan's intent. | T+25 min |

**Resolution (after fix)**: Jordan sets `Allow Custom Themes = false`. Premade themes remain available to all users. Custom theme editor section is hidden. Jordan's branding goal and Alex's usability need are both satisfied.

---

### End State: After Both Segments Complete

**Alex**: Found the prior decision in under 5 seconds (not 5+ minutes). Switched to a dark theme in under 3 seconds. Continues working with reduced eye strain. Never needed to ask a colleague for the linked message. Never filed a support ticket.

**Jordan**: Search returns results consistently. The FTS configuration is set to `english`. The `Allow Custom Themes` setting correctly restricts custom theme creation without affecting premade theme availability. No support tickets for these features this week.

**System state changes**:
- Postgres FTS configuration: `english` (was `simple`)
- Alex's theme preference: `mattermostDark` (was `mattermostDefault`)
- Alex's most recent search query is cached in the search history
- No changes to channel membership, permissions, or admin settings

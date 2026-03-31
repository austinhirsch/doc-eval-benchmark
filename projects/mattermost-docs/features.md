# Feature Specifications: Mattermost (Benchmark Coverage)

> **Scope note**: These features are scoped to the 7 benchmark areas. Each feature maps to one business rule and one or more personas. Cross-references to business_rules.md and user_stories.md use consistent IDs throughout.

---

## Feature Registry

| ID | Feature | Persona(s) | Business Rules | Priority | Status |
|----|---------|-----------|----------------|----------|--------|
| FEAT-001 | Plugin Request Authorization Pipeline | PER-003 (Morgan) | BR-001 | P0 | Defined |
| FEAT-002 | User Theme Settings | PER-001 (Alex), PER-002 (Jordan) | BR-002 | P0 | Defined |
| FEAT-003 | Full-Text Search | PER-001 (Alex) | BR-003 | P0 | Defined |
| FEAT-004 | Bot Direct Messaging with Restrictions | PER-003 (Morgan), PER-002 (Jordan) | BR-004 | P0 | Defined |
| FEAT-005 | Channel Creation and Local Cache | PER-001 (Alex), PER-002 (Jordan) | BR-005 | P0 | Defined |
| FEAT-006 | Slash Command Error Handling | PER-001 (Alex) | BR-006 | P0 | Defined |
| FEAT-007 | Data Import from Zip Archive | PER-002 (Jordan) | BR-007 | P1 | Defined |

---

## FEAT-001: Plugin Request Authorization Pipeline

**Summary**: Route HTTP requests to registered plugin handlers, preserving custom Authorization headers that are not associated with Mattermost session authentication, while stripping Authorization headers that were used to authenticate the current user session.

**Persona**: PER-003 (Morgan, Plugin Developer). Also observed by PER-002 (Jordan, System Admin) when diagnosing plugin failures.

**Decision this feature serves**: Morgan decides which auth method to use for plugin calls to external services. This feature's correct behavior is the precondition for that decision being viable: if the platform strips all Authorization headers unconditionally, the decision is moot — external service calls from plugins cannot be authenticated regardless of what Morgan does.

**Business Rule**: BR-001 (Plugin Request Authorization Pass-Through)

**User Stories**: US-MM-001

**Acceptance Criteria**:
- A plugin handler that requires a custom Authorization header (e.g., `Authorization: Bearer external-api-token`) receives that header unchanged when the incoming request's Authorization header was NOT used to resolve the Mattermost session.
- A plugin handler does NOT receive the Authorization header when the incoming request's Authorization header WAS used to resolve the Mattermost session (session token stripping must occur).
- The determination of "was this header used for session resolution" is made at the middleware level before the request reaches the plugin handler.
- Plugin request logs include a structured field indicating whether the Authorization header was present, stripped, or absent at the point of forwarding to the plugin handler.
- Stripping a session Authorization header does not affect any other headers in the forwarded request.
- Passing through a non-session Authorization header does not affect the session resolution outcome (the session was already resolved by other means).

**Non-Functional Requirements**:
- Performance: Authorization header check must add < 1ms latency to plugin request processing. Morgan's external service call budget is 500ms total; no middleware step may consume more than 5ms.
- Security: Session tokens must never appear in plugin handler context, plugin logs, or plugin-accessible request objects. Stripping must be unconditional for session-resolved tokens.
- Observability: Plugin request middleware must emit a structured log event for each request that includes: plugin ID, request path, Authorization header disposition (present/stripped/absent), and resolution method (session-cookie/session-token/none).

**Edge Cases**:
1. **Request has both Cookie (session) and Authorization (external token)**: The session is resolved via the cookie. The Authorization header is not used for session resolution and MUST be forwarded to the plugin unchanged. This is the primary use case for the fix.
2. **Request has Authorization header with a Mattermost session token AND a separate `X-Custom-Auth` header**: The Authorization header is stripped; the `X-Custom-Auth` header is passed through. Plugin receives the custom header but not the session token.
3. **Request has an Authorization header with an unrecognized scheme (e.g., `Authorization: Digest ...`)**: If this header was not used for session resolution (it couldn't be, because Mattermost doesn't support Digest auth), it MUST be forwarded unchanged. The middleware must not make assumptions about header content based on scheme name.
4. **Plugin is not registered but request is routed to its path**: Request fails with 404 before reaching the authorization header middleware. Header disposition is irrelevant.
5. **Authorization header value is empty string**: Treat as absent. Do not forward an empty Authorization header; strip it.

**Out of Scope**:
- Defining which external services a plugin may call (that is a plugin governance concern, not a request pipeline concern)
- Validating the content of the forwarded Authorization header (the plugin is responsible for providing a valid token for its external service)

---

## FEAT-002: User Theme Settings

**Summary**: Allow authenticated users to select their Mattermost display theme from the premade theme list at all times. When the "Allow Custom Themes" system setting is enabled, additionally allow users to create and save custom color configurations.

**Persona**: PER-001 (Alex, End User) selects themes. PER-002 (Jordan, System Admin) configures the "Allow Custom Themes" setting.

**Decision this feature serves**: Alex decides whether to use a premade theme or create a custom one. Jordan decides whether to permit custom theme creation organization-wide. This feature ensures Jordan's decision affects only custom theme creation, not premade theme access — keeping those two decisions independent of each other.

**Business Rule**: BR-002 (Premade Theme Availability)

**User Stories**: US-MM-002

**Acceptance Criteria**:
- All users see the premade theme list (Mattermost Default, Organization, Mattermost Dark, Windows Dark, Solarized Dark) in Account Settings → Display → Theme regardless of the "Allow Custom Themes" system setting value.
- When "Allow Custom Themes" is `true`: users see premade themes AND the custom theme editor section (color picker, hex input fields, import/export custom theme JSON).
- When "Allow Custom Themes" is `false`: users see premade themes ONLY. The custom theme editor section is not rendered. There is no visible indication that something is "disabled" beyond the absence of the custom theme section.
- Selecting a premade theme applies the theme immediately without requiring page reload or re-login.
- Theme preference is stored server-side and persists across devices and sessions.
- The system console setting "Allow Custom Themes" includes a description: "When disabled, users may still select from premade themes. Only the creation of user-defined custom themes is restricted."

**Non-Functional Requirements**:
- Theme application must complete within 200ms of the user's selection (visual rendering change).
- The server-side preference save (theme persisted to database) must complete within 1 second.
- The `isCustomThemesEnabled` flag evaluation must not require a network round-trip at render time; it must be available from the Redux store populated at app load.

**Edge Cases**:
1. **User has a custom theme saved and admin disables custom themes**: The user's existing custom theme continues to apply until they change themes. The custom theme editor is no longer visible, so the user cannot modify the custom theme. If the user selects a premade theme, they cannot return to the custom theme. (Note: this edge case may require a UX decision about whether to show a warning when disabling custom themes with active custom theme users.)
2. **Admin enables custom themes, then disables while a user is mid-edit in the theme editor**: The theme editor session is invalidated. The user should see the premade-only view on next render. In-progress custom theme changes that have not been saved are discarded.
3. **New user joins a team where custom themes are disabled**: User opens theme settings for the first time, sees only premade themes. There is no affordance for "how to create a custom theme" because the section is not rendered. This is correct behavior and requires no error state.
4. **"Organization" premade theme has not been configured by admin**: The Organization theme option is shown but renders as the default Mattermost color scheme until the admin has configured organization branding colors. This is existing behavior and not changed by this feature.

**Out of Scope**:
- Forcing all users to a specific theme (a "lock theme" feature) — this would be a separate setting
- Per-team or per-channel theme settings

---

## FEAT-003: Full-Text Search

**Summary**: Execute full-text search queries against Mattermost post content using a language-appropriate Postgres FTS configuration that applies stemming and stop word removal, preventing over-broad result sets that cause client-side timeouts.

**Persona**: PER-001 (Alex, End User) — runs searches and experiences the failure. PER-002 (Jordan, System Admin) — configures FTS settings and diagnoses search failures.

**Decision this feature serves**: Alex decides whether to search globally or by channel, and whether a failed search result means the content doesn't exist or the search is broken. This feature's performance characteristic (results in < 2 seconds) is the precondition for Alex trusting search over asking a colleague.

**Business Rule**: BR-003 (Full-Text Search Configuration)

**User Stories**: US-MM-003

**Acceptance Criteria**:
- Full-text search queries use a named language configuration (default: `english`) for all `to_tsquery()` and `to_tsvector()` calls. The `simple` configuration is never used.
- Search results for stemmed queries return appropriately narrowed results: a search for "run" returns posts containing "run," "running," "runner," and "ran," but does not return posts where "run" appears only as part of unrelated compound words.
- Stop words (common words like "the," "and," "is") are not indexed and are ignored in search queries without generating an error.
- Search results are returned within 2 seconds for the 95th percentile request on a deployment with up to 500,000 posts.
- The FTS configuration name is a server-configurable parameter (not hard-coded) that Jordan can adjust via the system console.
- When a search query would have matched 0 results, the response is an empty result set with HTTP 200, not HTTP 499 or a timeout.
- @mentions search (the "Recent Mentions" view) uses the same FTS configuration as general search.

**Non-Functional Requirements**:
- No HTTP 499 responses under normal load (< 500 concurrent search requests on a properly configured instance).
- The Postgres query plan for an FTS search must use a GIN or GiST index on the `tsvector` column; full table scans are not acceptable for production deployments with >100,000 posts.
- Search query execution time logged at DEBUG level for performance monitoring.

**Edge Cases**:
1. **User searches for a stop word only (e.g., just "the")**: Postgres FTS with the `english` config removes stop words from the query, resulting in an empty `tsquery`. The system should return either empty results or a message: "Your search contains only common words that are excluded from search. Try adding more specific terms."
2. **User searches using a language not covered by the configured FTS config (e.g., Japanese text on an `english`-configured instance)**: The `english` config will not correctly tokenize non-Latin scripts. Results may be empty or incorrect. The system should not error; it should return whatever Postgres returns. (Proper i18n search requires Elasticsearch; Postgres FTS is documented as English-optimized.)
3. **Search query contains special Postgres FTS operators (e.g., ampersand, pipe, exclamation mark)**: The query must be sanitized before being passed to `to_tsquery()`. Invalid operators must be escaped; they must not cause a Postgres query error that returns HTTP 500.
4. **Deployment recently migrated from `simple` to `english` config but FTS indexes were built with `simple`**: Search results will be incorrect until the FTS indexes are rebuilt. Admin should be warned when changing the FTS configuration that a re-index is required.

**Out of Scope**:
- Elasticsearch integration configuration (separate feature)
- Search result ranking tuning
- Search within files/attachments (post content only)

---

## FEAT-004: Bot Direct Messaging with Restrictions

**Summary**: Enforce `RestrictDirectMessage` team settings on all DM creation attempts originating from bot accounts, with an admin-configurable exemption list for bots that legitimately need to contact any user (e.g., system notification bots, IT helpdesk bots).

**Persona**: PER-003 (Morgan, Plugin Developer) — builds bot integrations that send DMs. PER-002 (Jordan, System Admin) — configures DM restrictions and manages the bot exemption list.

**Decision this feature serves**: Jordan decides whether to restrict DMs to team members only for compliance purposes. Morgan decides whether to use a bot account for proactive messaging. This feature ensures both decisions can coexist: Jordan's restriction applies to bots by default; Morgan can request Jordan add a specific bot to the exemption list for legitimate use cases.

**Business Rules**: BR-004 (System Bot DM Restrictions), sub-rules BR-004a and BR-004b

**User Stories**: US-MM-004

**Acceptance Criteria**:
- A bot account NOT on the exemption list that attempts to create a DM with a user fails with a permission error when `RestrictDirectMessage = team` and the bot and target user are not on the same team.
- A bot account ON the exemption list that attempts to create a DM with any user succeeds regardless of team membership and DM restriction settings.
- The bot exemption list is configurable by system administrators in the system console.
- DM restriction check for bots uses the same logic as DM restriction check for regular users: membership on the same team is the gate.
- All bot DM creation attempts — successful and failed — are logged at INFO level with: bot ID, bot name, target user ID, team ID, restriction setting value, exemption status, and outcome (allowed/denied).
- Plugin developers can query via the plugin API whether a specific bot is on the exemption list for a given team, to provide useful error messages when DMs are denied.

**Non-Functional Requirements**:
- DM restriction check must add < 5ms to bot DM creation latency.
- Exemption list must support up to 100 bot accounts without performance degradation.
- Changes to the exemption list take effect immediately (no restart required).

**Edge Cases**:
1. **Bot is on multiple teams; target user is on one of those teams**: DM is permitted for the team where both bot and user are members. The bot's team membership is checked against the target user's team membership.
2. **Bot's owning user account is deactivated; bot continues operating**: Bot DM restrictions apply to the bot account identity, not the owning user account status. A deactivated owner does not change the bot's DM restriction status.
3. **Team DM restriction changes from `any` to `team` while bots have active DM channels**: Existing DM channels remain accessible. The restriction applies to new DM channel creation only. Historical DMs in an existing bot-user DM channel are not revoked.
4. **Bot is added to the exemption list by one admin, removed by another**: Change is logged with actor identity in the audit trail. The most recent configuration state is authoritative.
5. **Plugin creates a bot account and immediately tries to DM a user before the bot is added to any team**: DM fails if `RestrictDirectMessage = team`. The plugin developer must either add the bot to the relevant team or request exemption from Jordan.

**Out of Scope**:
- Bot-to-bot DM restrictions (governed separately)
- Group message (GM) restrictions for bots

---

## FEAT-005: Channel Creation and Local Cache

**Summary**: Ensure that a newly created channel is immediately available for read operations on the creating Mattermost node by writing the channel to the local in-process cache as part of the create operation, before returning to the caller.

**Persona**: PER-001 (Alex, End User) — creates channels and immediately uses them. PER-002 (Jordan, System Admin) — monitors channel creation failures on read-replica deployments.

**Decision this feature serves**: Alex decides which channel to use for a project conversation. If Alex creates a channel and immediately tries to post in it, they expect the channel to exist. This feature makes that expectation true even on read-replica deployments where the primary-to-replica replication lag would otherwise cause "channel not found" errors.

**Business Rule**: BR-005 (Channel Cache Write on Creation)

**User Stories**: US-MM-005

**Acceptance Criteria**:
- After a successful `CreateChannel` API call, the channel is immediately readable by the creating user on the same Mattermost node, with no "channel not found" error even if the read hits a database read replica that has not yet replicated the write.
- The local cache entry for the newly created channel is populated before the API response is returned to the client.
- A read for the channel that occurs within the replication lag window (0–500ms after creation) returns the cached channel data, not a database lookup.
- Cache write failure (e.g., cache full, cache unavailable) does not cause the channel creation to fail. Channel is created in the database; a cache write warning is logged.
- After the local cache TTL expires (or the cache is invalidated), subsequent reads fall back to the database. By this time, all replicas will have the channel data.

**Non-Functional Requirements**:
- Cache write must add < 2ms to channel creation latency.
- Cache key format must match the key used for subsequent channel reads to ensure cache hits.
- Maximum local cache entry count for channels: configurable, default 10,000 entries. LRU eviction when limit is reached.

**Edge Cases**:
1. **Multiple Mattermost nodes in a cluster; a different node reads the channel immediately after creation**: The local cache is per-node. Node B has no cached entry for a channel created on Node A. Node B reads from the database/replica. If the replica hasn't replicated yet, Node B may return "channel not found." This edge case is out of scope for the local cache fix (it requires a distributed cache like Redis); the local cache fix addresses only the creating-node scenario.
2. **Channel creation API is called but database write fails**: No cache write occurs. The error is returned to the caller. Cache state is unchanged.
3. **Channel is archived immediately after creation (admin or automated process)**: The cached entry reflects the channel as active. The archive operation must update the cache entry to reflect archived status.
4. **Same channel ID is created twice due to an ID collision (extremely rare)**: The cache write for the second creation overwrites the first. This is acceptable because the second write is the authoritative database state.

**Out of Scope**:
- Distributed cache (Redis) consistency — that is a separate, larger feature
- Channel cache invalidation on membership changes

---

## FEAT-006: Slash Command Error Handling

**Summary**: Return a uniform error message for all channel-access denial scenarios in slash commands, preventing users from distinguishing between "channel does not exist," "channel exists but is private," and "channel is archived."

**Persona**: PER-001 (Alex, End User) — runs slash commands and receives error messages.

**Decision this feature serves**: Alex decides which channels to interact with using slash commands. The error message must not enable Alex to make inferences about channels they are not authorized to see. The correct behavior removes information that was previously available and was not supposed to be.

**Business Rule**: BR-006 (Uniform Channel Access Error Messages)

**User Stories**: US-MM-006

**Acceptance Criteria**:
- When `/mute` is run with a channel identifier the user cannot access, the error message is the same for all three cases: (a) channel does not exist, (b) channel exists but user is not a member, (c) channel exists but is archived.
- Recommended error message: "That channel could not be found, or you don't have permission to access it."
- The error message is rendered as a system message visible only to the user who ran the command (ephemeral message, not posted to the channel).
- The error message is internationalizable (uses a message key, not a hard-coded string); all locales must use semantically equivalent phrasing for all three cases.
- The server-side logs record the specific underlying error (channel not found / not a member / archived) at DEBUG level for diagnostic purposes, while the user-facing message remains uniform.
- The same uniform error message pattern is applied in any future slash command that accesses channel data on behalf of the requesting user.

**Non-Functional Requirements**:
- Error message must appear within 500ms of the slash command being sent.
- The uniform error message must not be suppressible by client configuration.
- Change must not break existing i18n coverage: all existing translations must be updated to reflect the new unified message key.

**Edge Cases**:
1. **User runs `/mute #channel` where `#channel` is a public channel and the user is a member**: This is the success case. No error is returned; the channel is muted.
2. **User runs `/mute #channel` where `#channel` is their own DM or GM thread**: DMs and GMs are not muteable via `/mute` (they have a separate notification override mechanism). The error message is: "DMs and group messages cannot be muted with /mute. Use notification preferences to manage DM notifications." This is a different error category (wrong command, not access denial) and is exempt from the uniform access error requirement.
3. **User runs `/mute` with no argument**: Returns a usage error: "/mute [channel-name]". Not an access denial error.
4. **System admin runs `/mute` against a private channel they are not a member of**: Admins can see private channels in the system console but are not automatically members. From the slash command context, the admin is not a member and should receive the same uniform error as any other user. Admin access to private channel data through slash commands would be a privilege escalation.
5. **Channel is renamed between the user typing `/mute #old-name` and the command processing**: "Channel not found" is the correct response (the old name no longer maps to the channel). Uniform error applies.

**Out of Scope**:
- Channel enumeration protection for the Channels API endpoint (that requires separate work)
- Search result filtering for private channel names

---

## FEAT-007: Data Import from Zip Archive

**Summary**: Import Mattermost data from a zip archive by selecting the manifest from root-level `.jsonl` files only, validating the manifest before execution, and providing clear error messages when the archive structure is incorrect.

**Persona**: PER-002 (Jordan, System Admin) — prepares and runs imports.

**Decision this feature serves**: Jordan decides when to run a bulk import and which archive to use. This feature ensures that the import correctly identifies the manifest file (root-level only) so that Jordan's import succeeds on first attempt without needing to understand the internal archive selection logic.

**Business Rule**: BR-007 (Import Manifest Root-Level Selection)

**User Stories**: US-MM-007

**Acceptance Criteria**:
- The importer considers only `.jsonl` files at the root level of the zip archive (path depth = 1, no directory component) as candidate manifests.
- `.jsonl` files in subdirectories are ignored as manifest candidates, regardless of their content.
- Before executing the import, the system emits a dry-run summary: "Import manifest detected: `import.jsonl` (root level). Total entries: N. Estimated import time: ~X minutes."
- If no root-level `.jsonl` file is found: import fails with error "No import manifest found. The archive must contain a `.jsonl` file at the root level."
- If multiple root-level `.jsonl` files are found: import fails with error "Multiple `.jsonl` files found at root level: [list of filenames]. Only one manifest file is permitted."
- If a `.jsonl` file exists only in a subdirectory (not at root level): import fails with error "No root-level manifest found. Found `.jsonl` files in subdirectories ([path1], [path2]) but these cannot be used as manifests."
- Validation of the selected manifest runs before any data is written to the database. Validation errors halt the import before any database changes occur.
- Import progress (entries processed / total entries) is visible in the system console import jobs view.

**Non-Functional Requirements**:
- Manifest detection must complete in < 1 second for archives up to 500MB.
- Import validation must complete within 30 seconds for manifests containing up to 100,000 entries.
- Failed imports must not leave the database in a partially-imported state. Imports are transactional: all-or-nothing, or checkpoint-based with explicit rollback.

**Edge Cases**:
1. **Archive contains zero `.jsonl` files at any level**: "No import manifest found. No `.jsonl` files were found in the archive."
2. **Archive is malformed (not a valid zip)**: Import fails immediately at extraction with: "Could not open the archive. Verify the file is a valid zip archive."
3. **Root-level `.jsonl` file is valid JSON but does not conform to the Mattermost import schema**: Manifest is detected (root-level file selection correct), but validation fails with schema errors. Each validation error identifies the line number and field name. Import does not execute.
4. **Archive has a nested `.jsonl` that happens to be a valid Mattermost manifest**: It is still excluded from manifest consideration because it is not at root level. This is correct behavior per BR-007.
5. **Archive is very large (>1GB) and root-level manifest is at the end of the archive**: Manifest detection must not require reading the entire archive sequentially; it should use the zip directory at the end of the file to enumerate file paths without extracting.

**Out of Scope**:
- Real-time import (streaming JSONL without zip wrapper) — handled by a separate import path
- Import from S3 or remote URL — separate feature
- Incremental import (importing only changes since last import)

---

## Traceability Summary

| Story ID | Maps to Feature | Business Rules Referenced |
|----------|----------------|--------------------------|
| US-MM-001 | FEAT-001 | BR-001 |
| US-MM-002 | FEAT-002 | BR-002 |
| US-MM-003 | FEAT-003 | BR-003 |
| US-MM-004 | FEAT-004 | BR-004 |
| US-MM-005 | FEAT-005 | BR-005 |
| US-MM-006 | FEAT-006 | BR-006 |
| US-MM-007 | FEAT-007 | BR-007 |

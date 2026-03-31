# Business Rules: Mattermost (Benchmark Coverage)

> **Scope note**: These rules govern the specific behaviors covered by the 7 benchmark issues. They derive from the Mattermost plugin API contract, security principles, Postgres FTS specification, and the Mattermost import format specification. Rules are labeled by the enforcement file identified in the benchmark.

---

## Overview

These rules represent the correct, designed behavior for each of the 7 benchmark areas. Each bug in the benchmark is a violation of one of these rules. The rules existed implicitly as product intent before the bugs occurred; the bugs represent the gap between intent and implementation.

**Affected Entities**: PluginRequest, UserSettings, PostSearch, DirectMessage, Channel, SlashCommandResponse, ImportManifest

**Rule Owners**:
- Plugin API contract rules: Mattermost platform team
- Security principle rules: Security team + platform team
- FTS configuration rules: Backend / database team
- Import format rules: Data portability team

---

## Rule Index

| Rule ID | Short Name | Category | Enforcement File |
|---------|------------|----------|-----------------|
| BR-001 | Plugin Request Authorization Pass-Through | Security / Plugin API | app/plugin_requests.go |
| BR-002 | Premade Theme Availability | Configuration / UX | user_settings_theme.tsx |
| BR-003 | Full-Text Search Configuration | Performance / Query | store/sqlstore/post_store.go |
| BR-004 | System Bot DM Restrictions | Security / Permissions | app/bot.go |
| BR-005 | Channel Cache Write on Creation | Consistency / State | store/localcachelayer/channel_layer.go |
| BR-006 | Uniform Channel Access Error Messages | Security / Information Disclosure | app/slashcommands/command_mute.go |
| BR-007 | Import Manifest Root-Level Selection | Data Integrity / Import | app/imports/import_validators.go |

---

## BR-001: Plugin Request Authorization Pass-Through

**Rule ID**: BR-001
**Status**: Active
**Version**: 1.0

**Rule Statement**: An Authorization header present in a plugin request MUST be passed through to the plugin handler unchanged if and only if that Authorization header was not used to resolve the current user's session. Authorization headers that were used for session resolution MUST be stripped before the request reaches the plugin handler.

**Source**: Mattermost Plugin API contract. The security boundary between the Mattermost platform and a plugin is defined as: the platform owns session authentication; the plugin owns its own external service authentication. These are two distinct concerns and must not interfere with each other.

**Scope**: All HTTP requests routed through the plugin request pipeline to a registered plugin handler, where the incoming request contains an Authorization header.

**Exception Handling**:
- Exception: There is no exception to the pass-through rule for non-session headers. Any header not used for session resolution must pass through regardless of header value or scheme (Bearer, Basic, API-Key, etc.).
- Exception: If the Authorization header was used to resolve the session (i.e., it contained a valid Mattermost session token or user token that authenticated the requesting user), it MUST be stripped. This prevents session token leakage to the plugin layer, which could allow a compromised plugin to exfiltrate user session tokens.
- Exception: Requests originating from system-internal callers (not user-originated HTTP requests) follow separate authorization rules defined in the internal API contract.

**Enforcement Mechanism**: In `app/plugin_requests.go`, the middleware checks whether the incoming Authorization header was consumed during session resolution. If yes, the header is removed from the request forwarded to the plugin. If no (the session was resolved by another means — cookie, query parameter — and the Authorization header is present for a different purpose), the header is preserved and forwarded unchanged.

**Why It Matters**: Plugins commonly integrate with external services (Jira, GitHub, Salesforce, custom REST APIs) that require their own authentication tokens in the Authorization header. A plugin that calls Jira's API must include `Authorization: Bearer jira-api-token`. If Mattermost's middleware unconditionally strips all Authorization headers, every plugin call to any external service fails with a 401. The plugin developer has no visibility into the stripping — the 401 comes from Jira, not from Mattermost — making this failure extremely difficult to diagnose. The bug version of this rule (unconditional stripping) broke every plugin that called an authenticated external service and produced no Mattermost-side error logs.

**Implementation Pattern**
**Enforcement point**: After session resolution, not at header parse time.
**Location constraint**: The Authorization header deletion (`r.Header.Del(model.HeaderAuth)`) must execute only after `GetSession()` returns successfully with a valid Mattermost session. If `GetSession()` fails or returns early, the header must remain intact — the early return preserves it automatically.
**Common wrong approach**: Adding a conditional flag at parse time (e.g., `tokenFromAuthHeader := true`, then deleting only when `tokenFromAuthHeader`). This fails because 3rd-party Bearer tokens are also parsed as `tokenFromAuthHeader=true`, so the flag doesn't distinguish session tokens from 3rd-party tokens. The deletion still removes headers it should preserve.
**Correct approach**: Positional — move the deletion down the function to after `GetSession` succeeds. The position in the code flow IS the condition.

**Referenced By**: FEAT-001, US-MM-001, WF-001

---

## BR-002: Premade Theme Availability

**Rule ID**: BR-002
**Status**: Active
**Version**: 1.0

**Rule Statement**: The system-level setting "Allow Custom Themes" controls whether users may create user-defined custom themes (arbitrary color configurations). It MUST NOT affect the availability of premade themes (Mattermost Default, Organization, Mattermost Dark, Windows Dark, Solarized Dark). Premade themes are always selectable by any authenticated user, regardless of the "Allow Custom Themes" setting value.

**Source**: UX and product design principle. The admin control "Allow Custom Themes" was designed to give organizations control over brand consistency — preventing users from creating visually disruptive custom color schemes — while still allowing users to select from a curated set of approved, professionally designed themes. Restricting premade themes was never the intent of the setting.

**Scope**: All authenticated users accessing Account Settings → Display → Theme. Applies to all Mattermost deployment types (self-hosted and cloud, Team Edition and Enterprise Edition).

**Exception Handling**:
- Exception: None. There is no configuration under which premade themes should be unavailable to authenticated users. A future "lock theme" feature (forcing all users to a specific theme) would be a separate setting with distinct naming and scope documentation.

**Enforcement Mechanism**: In `webapp/channels/src/components/user_settings/display/user_settings_theme/user_settings_theme.tsx`, the conditional rendering of the theme options must use two separate flags: (1) `isCustomThemesEnabled` — controls whether the "Custom Theme" editor section is rendered; (2) premade theme selection — always rendered, not gated by `isCustomThemesEnabled`.

**Why It Matters**: Administrators who disable custom themes to maintain brand consistency do so expecting that users retain access to the built-in theme options. A user who cannot select the Dark premade theme will use a bright interface for an 8-hour workday. Over days and weeks, this creates measurable discomfort and generates support tickets that the administrator cannot reproduce because the admin UI shows "Allow Custom Themes = false" which sounds intentional. The bug is invisible to admins until users complain en masse. Additionally, this bug directly contradicts the documented behavior of the setting, creating a trust deficit in the configuration surface.

**Implementation Pattern**
**Enforcement point**: Conditional rendering at the theme options component level, using two distinct flags.
**Location constraint**: In `user_settings_theme.tsx`, the theme selector section has two parts: (1) the premade theme picker — always rendered, not gated; (2) the custom theme editor — gated by `isCustomThemesEnabled`. These must be rendered by separate conditionals. A single conditional wrapping the entire theme section is the bug pattern.
**Common wrong approach**: Wrapping the entire theme UI section (premade + custom) in a single `{isCustomThemesEnabled && ...}` block. This disables premade themes when the setting is false, which is incorrect.
**Correct approach**: `{/* premade themes — always rendered */}` and `{isCustomThemesEnabled && /* custom theme editor */}` as siblings.

**Referenced By**: FEAT-002, US-MM-002

---

## BR-003: Full-Text Search Configuration

**Rule ID**: BR-003
**Status**: Active
**Version**: 1.0

**Rule Statement**: Full-text search queries against a Postgres database MUST use a language-appropriate text search configuration (e.g., `english`) that applies stemming, stop word removal, and morphological normalization. The `simple` text search configuration MUST NOT be used for production FTS queries. If the language configuration cannot be determined, the system MUST fall back to `english`, never to `simple`.

**Source**: Postgres full-text search documentation (PostgreSQL 14+ FTS chapter). The `simple` configuration tokenizes input without any linguistic processing: it does not stem words (so "running" and "run" are treated as different tokens), does not remove stop words (so "the," "and," "is" are indexed as searchable terms), and does not apply morphological analysis. This produces dramatically over-broad result sets.

**Scope**: All FTS queries against the `posts` table and any other searchable entity table (channels, users) on Postgres deployments. Does not apply to MySQL/MariaDB deployments (which use a different FTS mechanism) or Elasticsearch deployments (which have their own query configuration).

**Exception Handling**:
- Exception: If the deployment language is set to a non-English language supported by Postgres (e.g., `french`, `german`, `spanish`), the corresponding Postgres FTS config name should be used instead of `english`. The `english` fallback applies only when no specific language config is appropriate.
- Exception: Elasticsearch-powered search installations are not subject to this rule; Elasticsearch handles its own language analysis configurations.

**Enforcement Mechanism**: In `server/channels/store/sqlstore/post_store.go` (specifically in the FTS query builder), the text search configuration string passed to `to_tsquery()` and `to_tsvector()` must be a named language configuration, not `simple`. The FTS config name should be a server configuration parameter rather than a hard-coded string, defaulting to `english`.

**Why It Matters**: The `simple` configuration caused over-broad FTS results on every search query. With `simple`, a search for "run" matches every document containing "running," "runner," "ran" as separate tokens — and also matches every stop word (because stop words aren't filtered). This produces result sets that are potentially 10–100× larger than the correct language-aware results. The Mattermost client has a result limit and a timeout; when the FTS query generates enormous result sets, the client's HTTP request times out before the server finishes processing, resulting in HTTP 499 (client closed request) errors. From the user's perspective: search returns nothing. From the server's perspective: the query completed normally but the client had already given up. The `simple` bug made @mention search and full-text post search functionally unusable on large deployments.

**Implementation Pattern**
**Enforcement point**: In the FTS query builder, at the point where `to_tsquery()` and `to_tsvector()` receive their configuration argument.
**Location constraint**: The configuration string passed to both functions must be a named language config (e.g., `'english'`), not `'simple'`. This is a parameter value change, not a structural change.
**Common wrong approach**: Using `'simple'` because it's "safer" or "more universal." Simple is not a safe fallback — it's a configuration that produces linguistically uninformed results and causes over-broad result sets.
**Correct approach**: Use `'english'` as the default. The config name should be a server parameter (`ftsConfig` or equivalent), not hardcoded, so it can be set per-language deployment.

**Referenced By**: FEAT-003, US-MM-003

---

## BR-004: System Bot Direct Message Restrictions

**Rule ID**: BR-004
**Status**: Active
**Version**: 1.0

**Rule Statement**: System bots MUST be subject to the same `RestrictDirectMessage` team-level settings as regular users, unless the specific bot is included in a system-admin-configured exemption list. A system bot not on the exemption list MUST NOT send DMs to users who are members of teams where `RestrictDirectMessage = team` when the recipient is not on the same team as the bot.

**Source**: Security principle — privileged actors (bots, system accounts) should not automatically bypass user-visible access controls. The `RestrictDirectMessage` setting is a compliance and organizational control. It was designed by organizations to enforce communication boundaries (e.g., contractors cannot be DMed by employees outside their project team). If bots bypass this restriction, the control provides false assurance: admins believe DMs are restricted, but bot-mediated communication bypasses it entirely.

**Scope**: All bot-originated DM creation calls (`CreateDirectChannel` path) on teams where `RestrictDirectMessage` is set to `team`. Applies to system-created bots (e.g., the built-in system bot) and plugin-created bots that operate via the plugin API.

**Sub-rule BR-004a**: A bot on the admin-configured exemption list may create DMs regardless of team DM restrictions. This accommodates legitimate use cases such as system notifications, security alert bots, and IT helpdesk bots that must be able to contact any user.

**Sub-rule BR-004b**: Bot DM restriction enforcement must apply the same check that applies to regular users: if the bot's associated user account is not a member of the target user's team, and `RestrictDirectMessage = team`, the DM creation must fail with a permission error.

**Exception Handling**:
- Exception: Bots explicitly listed in the admin-configured exemption list bypass DM restrictions (BR-004a).
- Exception: Teams where `RestrictDirectMessage = any` place no restriction on DM creation; this rule is irrelevant for those teams.
- Exception: DMs between bot and target user where both are in the same team are always permitted.

**Enforcement Mechanism**: In `app/bot.go`, the DM creation path for bot-originated messages must call the same `RestrictDirectMessage` ownership check as the user-originated DM creation path. The prior bug was that the ownership check used for bot messages did not correctly identify system bot messages as potentially restricted actors, allowing bots to bypass the check.

**Why It Matters**: Without this rule, any plugin with a system bot identity can send DMs to any user on the server, regardless of team membership or DM restriction settings. A compromised plugin could use this to exfiltrate information by sending DMs containing message content to an attacker-controlled user account. More commonly, it creates compliance failures: an organization uses `RestrictDirectMessage = team` to satisfy an HR policy that limits communication between contractor and employee teams. The policy shows as configured correctly in the system console, but bots bypass it. During a quarterly audit, the organization cannot demonstrate that the control is effective, because it isn't.

**Implementation Pattern**
**Enforcement point**: In the bot DM creation path in `app/bot.go`, at the point where `CreateDirectChannel` is called or the DM permission is checked.
**Location constraint**: The `RestrictDirectMessage` check must execute before the DM is created, using the same check function as regular user DM creation. The check uses the bot's associated user account membership to determine eligibility.
**Common wrong approach**: Treating system bots as inherently exempt from user-visible access controls. Bot callers can have a special code path that bypasses the ownership check — this is the bug pattern.
**Correct approach**: Bot DM creation calls the same `restrictDirectMessage` check function as user DM creation. The exemption list check runs first; if not exempt, the same rules apply.

**Referenced By**: FEAT-004, US-MM-004

---

## BR-005: Channel Cache Write on Creation

**Rule ID**: BR-005
**Status**: Active
**Version**: 1.0

**Rule Statement**: Immediately upon successful creation of a new channel, the channel record MUST be written to the local in-process cache before the create operation returns to the caller. The local cache write is part of the create transaction's completion, not a deferred background operation.

**Source**: Read-your-writes consistency requirement for distributed deployments. On Mattermost instances configured with read replicas (a standard production deployment for organizations with >1,000 users), a write to the primary database does not propagate to read replicas instantaneously. The propagation lag is typically 50–500ms but can be higher under load. Any read immediately following a write may be served by a read replica that has not yet received the write.

**Scope**: All channel creation operations (`LocalCacheChannelStore.Save`). Applies specifically to deployments using the local cache layer with read replicas. Single-database deployments are not affected because all reads and writes go to the same database.

**Exception Handling**:
- Exception: If the cache write fails after a successful database write, the system MUST log a warning and continue. The channel creation must not be rolled back due to a cache write failure. The cache is a performance layer; its failure is recoverable (the next read will populate the cache from the database). Failing the channel creation would be worse than serving a slightly stale cache state.

**Enforcement Mechanism**: In `server/channels/store/localcachelayer/channel_layer.go`, the `Save` method must override the base store's `Save` method to: (1) call the underlying database store's `Save`, (2) on success, write the returned channel to the local cache immediately, (3) return the channel to the caller. The prior bug was that `LocalCacheChannelStore.Save` was never overridden, so the local cache was never populated on channel creation.

**Why It Matters**: On a read-replica deployment, a user creates a channel. The channel is written to the primary database. The user's next action — for example, posting a message to the newly created channel — triggers a read for the channel record. If this read hits a replica before replication completes (typical under any load), the channel is not found. The user sees: "Channel not found" error on a channel they just created and can see in their sidebar. This failure pattern is extremely confusing because the channel appears to exist (it's in the sidebar) but is simultaneously "not found" when trying to use it. The fix ensures the creating node always has an authoritative answer for the channel it just created, breaking the dependency on replica replication for read-your-writes consistency.

**Implementation Pattern**
**Enforcement point**: In `LocalCacheChannelStore.Save` in `store/localcachelayer/channel_layer.go`, immediately after the underlying database `Save` returns successfully.
**Location constraint**: The `LocalCacheChannelStore` must override the base `Save` method. Without an override, the local cache is never populated on channel creation — the base store doesn't know about the cache layer. The override wraps the base call: call base `Save`, then write result to cache.
**Common wrong approach**: Relying on a subsequent read to populate the cache. The problem is that the first read may hit a replica before replication completes, which means the "cache miss → database read" path goes to a replica that doesn't have the channel yet.
**Correct approach**: Override `Save` explicitly. The pattern is: `result, err := s.ChannelStore.Save(channel, maxUsersPerTeam); if err == nil { s.rootStore.channelCache.Set(result.Id, result) }; return result, err`.

**Referenced By**: FEAT-005, US-MM-005

---

## BR-006: Uniform Channel Access Error Messages

**Rule ID**: BR-006
**Status**: Active
**Version**: 1.0

**Rule Statement**: When a user attempts to interact with a channel they are not permitted to access — whether because (a) the channel does not exist, (b) the channel is private and the user is not a member, or (c) the channel is archived — the error message returned MUST be identical for all three cases. The error message must not contain channel-type-specific information (e.g., "private channel," "not a member," "channel not found") that allows a user to distinguish between the three cases.

**Source**: Security principle — differential error messages enable channel enumeration attacks. This is a specific instance of the general principle that access control systems should not leak information about the existence of protected resources.

**Scope**: All slash commands, API endpoints, and UI interactions where a non-member user specifies a channel identifier. Initially documented for the `/mute` command (`app/slashcommands/command_mute.go`), but the principle applies uniformly across all channel-access error paths.

**Recommended Error Message**: "Channel not found or you are not a member." This message is factually accurate for all three cases and leaks no information about which case applies.

**Exception Handling**:
- Exception: System administrators viewing error details in the system console or server logs may see the specific underlying error (e.g., "user is not a member of private channel `[channel-id]`"). This is appropriate because (a) admins have full channel visibility and (b) diagnostic clarity is more important than enumeration protection for admin-level audit logs.
- Exception: i18n translations of the user-facing error message must preserve the semantic equivalence of all three cases. Any translation that uses different phrasing for different channel states violates this rule.

**Enforcement Mechanism**: In `app/slashcommands/command_mute.go`, the error response path for `channelNotFound`, `notAMember`, and `channelArchived` must converge on a single response string before returning to the caller. The conditional that previously distinguished these cases and returned different messages must be replaced with a single return path that returns the same message regardless of which underlying error occurred.

**Why It Matters**: The original bug allowed a user to probe the Mattermost instance with `/mute #channel-name-guess` and determine, from the error message, whether a private channel with that name existed. This is a channel enumeration attack. An attacker (or a curious employee) could systematically generate channel name guesses (e.g., `#layoffs-q1`, `#acquisition-planning`, `#exec-compensation`) and use the different error responses to identify which channels exist, even without having access to them. This is a low-effort attack that reveals organizational structure. The fix makes it impossible to distinguish between "this channel exists but you can't access it" and "this channel doesn't exist" — which is the correct behavior for any access control system.

**Implementation Pattern**
**Enforcement point**: In the error response path for channel-access failures in `app/slashcommands/command_mute.go`, after the channel access check returns an error.
**Location constraint**: All three error cases (`channelNotFound`, `notAMember`, `channelArchived`) must converge on a single return statement with the same message string before the function returns to the caller. The convergence must happen before the response is assembled — do not assemble separate responses and then hope they look the same.
**Common wrong approach**: Three separate `if err == ErrChannelNotFound`, `if err == ErrNotMember`, `if err == ErrChannelArchived` branches each returning a different message string. Even if the strings look similar, any divergence is a violation.
**Correct approach**: One error check with a single `return response("channel-not-found-or-not-member")` regardless of which underlying error occurred. The admin log (not the user response) may contain the specific error.

**Referenced By**: FEAT-006, US-MM-006

---

## BR-007: Import Manifest Root-Level Selection

**Rule ID**: BR-007
**Status**: Active
**Version**: 1.0

**Rule Statement**: When importing from a zip archive, only `.jsonl` files located at the root level of the archive (direct children of the zip root directory, not in any subdirectory) may be considered as import manifests. `.jsonl` files located in subdirectories MUST be treated as data files (e.g., attachment metadata, supplementary records) and MUST NOT be selected as the import manifest, regardless of their content.

**Source**: Mattermost import format specification. A valid Mattermost import archive has the following structure:
```
archive.zip
├── import.jsonl          ← the manifest (root level)
├── attachments/
│   ├── file1.png
│   └── metadata.jsonl   ← data file (NOT a manifest)
└── users/
    └── avatars/
        └── user123.png
```
The manifest is always at root level because it references all other files by relative path from the root. A nested JSONL file cannot be the manifest because it cannot correctly reference files at the same level or above it in the archive hierarchy.

**Scope**: All import operations that accept a zip archive as input, whether initiated via the Mattermost admin UI, the CLI (`mmctl import process`), or the import API endpoint.

**Exception Handling**:
- Exception: None. There is no valid case where a non-root `.jsonl` file in an import archive is the manifest. If no root-level `.jsonl` file is found, the import must fail with a clear error: "No import manifest found. The archive must contain a `.jsonl` file at the root level (not in a subdirectory)."
- Exception: If multiple root-level `.jsonl` files are found (unusual but possible), the import must either (a) prompt the administrator to select which file is the manifest, or (b) fail with: "Multiple `.jsonl` files found at root level. Import archives must contain exactly one root-level manifest file."

**Enforcement Mechanism**: In `server/channels/app/imports/import_validators.go`, the manifest detection logic must filter candidate `.jsonl` files to those where the archive path has no directory separator (i.e., `filepath.Dir(candidate) == "."` or the path depth is exactly 1). Files at deeper paths are excluded from manifest consideration regardless of their content or name.

**Why It Matters**: An import archive may legitimately contain JSONL files in subdirectories. Third-party export tools frequently include metadata files, audit logs, or structured data in nested directories — all in JSONL format. If the importer selects a non-root JSONL file as the manifest, it will attempt to parse that file using the import schema. Non-manifest JSONL files will not conform to the import schema, producing confusing validation errors that describe the wrong file. The administrator will be debugging a manifest schema mismatch when the actual problem is that the importer selected the wrong file. Worse, in some cases a nested JSONL might partially pass validation (if it happens to contain some valid JSON objects) and only fail mid-import, potentially leaving the database in a partially-imported state.

**Implementation Pattern**
**Enforcement point**: In the manifest detection logic in `server/channels/app/imports/import_validators.go`, at the point where `.jsonl` files in the archive are enumerated to find the manifest candidate.
**Location constraint**: The filter must check path depth before considering a file as a manifest candidate. The check is: `filepath.Dir(candidate) == "."` (file is at root) or equivalent depth check. Files where `filepath.Dir(candidate) != "."` are unconditionally excluded from manifest consideration.
**Common wrong approach**: Searching the entire archive for any `.jsonl` file and selecting the first one found, or selecting by file name (e.g., looking for `import.jsonl` by name). Name-based selection fails when the manifest has a non-standard name; depth-based selection fails when a nested file has the same name.
**Correct approach**: Filter candidates by path depth first, then validate content. Depth filter is O(1) and eliminates the entire class of nested-file-as-manifest bugs.

**Referenced By**: FEAT-007, US-MM-007, WF-002

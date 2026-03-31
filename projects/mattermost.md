# Mattermost Benchmark Project

## Why Mattermost

- Open source team messaging platform (Go backend, React frontend)
- Strong test coverage on business logic — every benchmark issue has test files in the PR
- 7 verified candidates: permission bugs, state bugs, workflow bugs, calculation bugs
- Ground truth: test pass/fail (mechanical, not LLM-judged)
- Repo: https://github.com/mattermost/mattermost

## Benchmark Issue Set v1

### 1. PR #34203 — Authorization header removed from plugin requests

- Issue: #34200
- Merge commit: `605f9c4da5dd10edeacdb88303e848cff9cfc76d`
- Bug type: permission
- Test files: `server/channels/app/plugin_requests_test.go`
- Pre-fix commit: parent of merge commit (605f9c4^)
- Bug: A prior PR unconditionally stripped the Authorization header from all plugin requests, breaking plugins that use third-party tokens. The fix preserves the header when it wasn't used to resolve a session.
- Correct behavior: Authorization headers not used for session resolution should pass through to the plugin unchanged.

---

### 2. PR #35540 — Setting "Allow Custom Themes" to False blocks premade themes

- Issue: #34904
- Merge commit: `39f7f4fddfcf04b46588c0c26066252e88390258`
- Bug type: state/configuration
- Test files: `webapp/channels/src/components/user_settings/display/user_settings_theme/user_settings_theme.test.tsx`
- Pre-fix commit: parent of merge commit (39f7f4f^)
- Bug: The admin setting "Allow Custom Themes = false" also blocked selection of built-in premade themes. Only custom theme creation should be restricted, not theme selection from the premade set.
- Correct behavior: Premade themes should always be selectable regardless of the custom themes admin setting.

---

### 3. PR #35063 — Recent mentions returns HTTP 499 errors

- Issue: #34589
- Merge commit: `67226f32a40fe3cc584920cd3064c2e5d4cb0b16`
- Bug type: calculation/query
- Test files: `server/channels/store/searchtest/post_layer.go`
- Pre-fix commit: parent of merge commit (67226f3^)
- Bug: Using the `simple` text search configuration in Postgres caused over-broad full-text search results and client-side cancellations (HTTP 499). The `simple` config ignores stemming and produces too many matches.
- Correct behavior: FTS queries should not use the `simple` config; language-appropriate stemming config should be used instead.

---

### 4. PR #35477 — System bot DM restriction bypass

- Ticket: MM-67314 (internal Jira)
- Merge commit: `c0c2ff2ad9a7e98c8e97388652fae0c582b11c8d`
- Bug type: permission
- Test files: `server/channels/app/bot_test.go`, `server/channels/app/channel_test.go`
- Pre-fix commit: parent of merge commit (c0c2ff2^)
- Bug: The system bot bypassed the `RestrictDirectMessage` team guard incorrectly. The ownership check in the DM restriction logic did not correctly identify system bot messages, allowing them to bypass restrictions that should apply.
- Correct behavior: System bot DMs should respect RestrictDirectMessage settings unless explicitly exempted.

---

### 5. PR #35728 — Channel not found after creation on read replica deployments

- No public GitHub issue (internal)
- Merge commit: `b0c38bac0bab915a0b717c6dc356c9cd52b4f3b8`
- Bug type: state/caching
- Test files: `server/channels/store/localcachelayer/channel_layer_test.go`, `server/channels/store/localcachelayer/main_test.go`
- Pre-fix commit: parent of merge commit (b0c38ba^)
- Bug: `LocalCacheChannelStore.Save` was never overridden, so newly created channels were never written to the local cache. On read replica deployments, subsequent reads failed because the replica hadn't caught up yet and the cache had no entry.
- Correct behavior: Newly created channels should be immediately cached so reads succeed before replica replication.

---

### 6. PR #35099 — Private channel enumeration via /mute slash command

- Ticket: MM-67279 (internal Jira)
- Merge commit: `5bb5261c72faa476558a694c23581d24b734da41`
- Bug type: permission/information disclosure
- Test files: `server/channels/app/slashcommands/command_mute_test.go`
- Pre-fix commit: parent of merge commit (5bb5261^)
- Bug: The /mute command returned different error messages for "not a member of this channel" vs "channel doesn't exist," allowing users to enumerate private channels by observing which error they received.
- Correct behavior: Both cases should return the same generic error message to prevent enumeration.

---

### 7. PR #35481 — Incorrect JSONL file selected during zip import

- No public GitHub issue (internal)
- Merge commit: `7e7a1b582f283e48f711574e8bc38dcde24cb0b4`
- Bug type: workflow
- Test files: `server/channels/app/import_test.go`, `server/channels/app/imports/import_validators_test.go`
- Pre-fix commit: parent of merge commit (7e7a1b5^)
- Bug: When importing a zip archive, the importer matched any .jsonl file in the archive including files in subdirectories. A nested .jsonl could be selected as the import manifest instead of the root-level file, causing import failures.
- Correct behavior: Only root-level .jsonl files should be considered as import manifests.

---

## Verification Method

For each issue:

1. Check out the repo at the commit immediately before the fix (parent of merge commit)
2. Run: `go test ./[test-package-path]/...` — should FAIL
3. Apply the agent's proposed fix
4. Run: `go test ./[test-package-path]/...` — should PASS
5. Record: PASS/FAIL, test output, diff size, time taken

This is purely mechanical. No LLM judge. No rubric scoring. The tests either pass or they don't.

---

## Why These 7

- All are real bugs reported by real users or found in production
- All have merged PRs with verified fixes
- All have test coverage that can mechanically verify correct behavior
- All are business logic bugs (not UI, not deps, not formatting)
- They cover 4 distinct bug categories: permission, state, calculation, workflow
- Ground truth is the actual merged fix — not our interpretation of it

---

## Rejected Projects

**Plane (makeplane/plane)**: 9 strong business logic bug candidates identified but ZERO test coverage on any backend fix. Mechanical verification not possible. May be added to a future benchmark tier that uses diff-comparison rather than test execution.

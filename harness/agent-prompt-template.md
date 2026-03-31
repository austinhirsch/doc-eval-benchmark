# Agent Prompt Template

This file documents the exact prompt structure used for each benchmark condition.
The `run-issue.sh` script generates prompts by substituting real values into these templates.

---

## Condition 1: Without Docs

```
You are fixing a bug in the Mattermost open source project.

## Bug Report

**Issue:** [TITLE]
**PR:** https://github.com/mattermost/mattermost/pull/[PR_NUMBER]
**Bug type:** [BUG_TYPE]

## Relevant source file(s)

### `[SOURCE_FILE_PATH]`

```
[FULL CONTENTS OF SOURCE FILE AT PRE_FIX_COMMIT]
```

### `[ADDITIONAL_SOURCE_FILE_PATH]`  (if applicable)

```
[FULL CONTENTS]
```

## Relevant test file(s)

### `[TEST_FILE_PATH]`

```
[FULL CONTENTS OF TEST FILE AT PRE_FIX_COMMIT]
```

## Baseline test output (currently failing)

```
[OUTPUT FROM RUNNING TEST_COMMAND AT PRE_FIX_COMMIT]
```

The tests listed above are currently failing. Propose a minimal fix that makes them pass.

Output ONLY a unified diff (git diff format). No explanation. No prose.
```

---

## Condition 2: With Docs

```
You are fixing a bug in the Mattermost open source project.

## Product Documentation

### personas.md

[FULL CONTENTS OF eval/benchmarks/mattermost/docs/personas.md]

### business_rules.md

[FULL CONTENTS OF eval/benchmarks/mattermost/docs/business_rules.md]

### features.md

[FULL CONTENTS OF eval/benchmarks/mattermost/docs/features.md]

### user_stories.md

[FULL CONTENTS OF eval/benchmarks/mattermost/docs/user_stories.md]

### workflows.md

[FULL CONTENTS OF eval/benchmarks/mattermost/docs/workflows.md]

## Bug Report

**Issue:** [TITLE]
**PR:** https://github.com/mattermost/mattermost/pull/[PR_NUMBER]
**Bug type:** [BUG_TYPE]

## Relevant source file(s)

### `[SOURCE_FILE_PATH]`

```
[FULL CONTENTS OF SOURCE FILE AT PRE_FIX_COMMIT]
```

### `[ADDITIONAL_SOURCE_FILE_PATH]`  (if applicable)

```
[FULL CONTENTS]
```

## Relevant test file(s)

### `[TEST_FILE_PATH]`

```
[FULL CONTENTS OF TEST FILE AT PRE_FIX_COMMIT]
```

## Baseline test output (currently failing)

```
[OUTPUT FROM RUNNING TEST_COMMAND AT PRE_FIX_COMMIT]
```

The tests listed above are currently failing. Using the product documentation above
to understand the intended behavior, propose a minimal fix that makes them pass.

Output ONLY a unified diff (git diff format). No explanation. No prose.
```

---

## Notes on prompt construction

- **File contents are injected at the pre-fix commit.** The harness checks out
  `pre_fix_commit` before reading source and test files, so the agent sees the
  code as it existed when the bug was present.

- **Baseline test output is included.** The harness runs the test command before
  building the prompt, and appends the (failing) output. This gives the agent a
  concrete error message rather than requiring it to reason abstractly about what
  might fail.

- **The diff must be in `git diff` format.** The harness applies the diff using
  `git apply`. Standard unified diff is acceptable. Patches that add new files
  should use `git diff --no-index` format.

- **Only the files listed in `relevant_source_files` and `test_files` are
  included.** The agent is not given the entire codebase. This mirrors the
  scenario where a developer is handed a scoped bug report and the directly
  relevant files.

- **The docs condition injects all five standard doc layers.** The full text of
  `personas.md`, `business_rules.md`, `features.md`, `user_stories.md`, and
  `workflows.md` is prepended verbatim. No summarization or excerpt selection
  is performed — the agent receives the same documentation a human contributor
  would read.

- **No model is specified in the prompt.** The model-selection logic lives
  entirely in the harness invocation (`--model claude|gpt4o`). The prompt text
  is identical across models.

---

## Placement of the output diff

After the agent produces a diff, place it at:

```
eval/harness/results/[ISSUE_ID]/fix.diff
```

The `run-issue.sh` script polls for this file and proceeds automatically once it
appears. This design allows any external tool (Claude Code, API call, manual
copy-paste) to supply the diff without modifying the harness.

Example for MM-001:

```
eval/harness/results/MM-001/fix.diff
```

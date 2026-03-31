# Mattermost Benchmark Harness

Mechanical test infrastructure for the Mattermost SWE-bench-style evaluation.
No LLM judgment — results are determined by test pass/fail only.

---

## What the harness does

For each of the 7 Mattermost benchmark issues:

1. Checks out the Mattermost repo at the commit immediately **before** the fix
   (the parent of the merge commit — the bug is present at this point)
2. Runs the relevant test command — expected to **FAIL** (validates the baseline)
3. Records the baseline result
4. Constructs an agent prompt with the issue details and relevant file contents,
   written to `results/[ISSUE_ID]/prompt-[timestamp].md`
5. Waits for a diff to be placed at `results/[ISSUE_ID]/fix.diff`
   (the AI agent runs **externally** — see [Agent invocation](#agent-invocation))
6. Applies the diff with `git apply`
7. Runs the same test command again — **PASS** means the fix is correct
8. Records a structured result JSON to `results/[ISSUE_ID]/[timestamp].json`

The harness runs each issue under two conditions:

- **without-docs** — agent receives only the issue title, source files, and test output
- **with-docs** — agent also receives the full contents of all five doc layers
  (`personas.md`, `business_rules.md`, `features.md`, `user_stories.md`, `workflows.md`)

---

## Prerequisites

| Tool     | Minimum version | Notes |
|----------|----------------|-------|
| Go       | 1.21           | Required for server-side tests |
| Node.js  | 18             | Required for MM-002 (webapp test) |
| Docker   | Any            | Required to run the Postgres test database |
| git      | Any            | Required for all operations |
| jq       | 1.6            | Required for JSON parsing in all scripts |

Install on macOS:

```bash
brew install go node docker jq
```

Install on Ubuntu/Debian:

```bash
sudo apt install golang-go nodejs docker.io jq
```

---

## First-time setup

### 1. Run setup.sh

```bash
cd eval/harness
./setup.sh
```

This will:
- Verify all prerequisites
- Clone `mattermost/mattermost` into `eval/harness/repos/mattermost/`
  (partial clone with `--filter=blob:none`, roughly 500MB)
- Create the results directory structure

### 2. Populate pre_fix_commit values

The `issues.json` file ships with `"pre_fix_commit": "TBD"` for each issue.
Run this once to resolve the actual parent commits:

```bash
./resolve-commits.sh
```

This uses `git log [merge_commit]^1 --format=%H` for each issue and writes the
results back to `issues.json`. To preview without writing:

```bash
./resolve-commits.sh --dry-run
```

### 3. Start the test database

Server-side Go tests (MM-001, MM-003 through MM-007) require a running Postgres
instance. Use the Docker Compose file included in the Mattermost repo:

```bash
cd eval/harness/repos/mattermost
docker compose -f docker/docker-compose.yml up -d postgres
```

Wait for Postgres to be ready:

```bash
docker compose -f docker/docker-compose.yml logs -f postgres
# Wait until you see: database system is ready to accept connections
```

The test database is created automatically by the test suite on first run.
You do not need to run migrations manually.

### 4. Webapp setup (MM-002 only)

MM-002 is a frontend test. It requires the webapp dependencies to be installed:

```bash
cd eval/harness/repos/mattermost/webapp/channels
npm install
```

This is a one-time step. The test runner (`npx jest`) uses the locally installed
packages.

---

## Running a single issue benchmark

```bash
./run-issue.sh MM-001
```

With docs condition:

```bash
./run-issue.sh MM-001 --with-docs
```

With a specific model label (used for result tagging only — the harness does
not call any API):

```bash
./run-issue.sh MM-001 --with-docs --model gpt4o
```

Skip the baseline test run (not recommended except for debugging):

```bash
./run-issue.sh MM-001 --skip-baseline
```

### What happens during a run

1. The script loads the issue config from `issues.json`
2. The Mattermost repo is checked out at `pre_fix_commit`
3. The test command runs and its output is saved to
   `results/MM-001/baseline-[timestamp].txt`
4. A prompt file is written to `results/MM-001/prompt-[timestamp].md`
5. The script waits for `results/MM-001/fix.diff` to appear
6. The diff is applied and the test runs again
7. A result JSON is written to `results/MM-001/[timestamp].json`

---

## Agent invocation

The harness is model-agnostic. It does **not** call any AI API. Instead:

1. The harness writes the prompt to `results/[ISSUE_ID]/prompt-[timestamp].md`
2. You (or an automated caller) run the agent against that prompt
3. The agent outputs a unified diff
4. You place the diff at `results/[ISSUE_ID]/fix.diff`
5. The harness detects the file and continues

This design allows any tool to supply the fix: Claude Code, a direct API call,
a human, or an automated pipeline.

**Environment variables for API-based callers:**

```bash
export ANTHROPIC_API_KEY="..."
export OPENAI_API_KEY="..."
```

Neither key is read or used by the harness itself.

---

## Running the full suite

Run all 7 issues in both conditions (14 total runs):

```bash
./run-suite.sh
```

Run with both Claude and GPT-4o (28 total runs):

```bash
./run-suite.sh --multi-model
```

Run a subset of issues:

```bash
./run-suite.sh --issues MM-001,MM-002,MM-003
```

Run only one condition:

```bash
./run-suite.sh --conditions with-docs
```

On completion, `run-suite.sh` writes a suite result JSON and calls `report.sh`
to print the comparison table.

---

## Viewing results

Print a formatted table from the most recent suite run:

```bash
./report.sh
```

Print from a specific suite file:

```bash
./report.sh results/suite-20240115T120000.json
```

Example output:

```
Mattermost Benchmark Results
=============================
Model: claude
Date:  2024-01-15

Issue                                    Without Docs    With Docs    Delta
-------                                  ------------    ---------    -----
MM-001: Auth header passthrough          FAIL            PASS         +1
MM-002: Custom theme config              PASS            PASS          0
MM-003: FTS query config                 FAIL            PASS         +1
MM-004: Bot DM restriction               FAIL            PASS         +1
MM-005: Channel cache read replica       FAIL            FAIL          0
MM-006: Channel enumeration /mute        PASS            PASS          0
MM-007: Import manifest selection        FAIL            PASS         +1

Results: Without docs: 2/7 (29%) | With docs: 6/7 (86%) | Delta: +57%
```

---

## Expected output format

Each run produces a JSON file at `results/[ISSUE_ID]/[timestamp].json`:

```json
{
  "schema_version": "1.0",
  "run": {
    "issue_id": "MM-001",
    "timestamp": "20240115T120000",
    "condition": "with-docs",
    "model": "claude",
    "result": "PASS"
  },
  "issue": {
    "title": "Authorization header removed from plugin requests",
    "pr": 34203,
    "bug_type": "permission",
    "merge_commit": "605f9c4da...",
    "pre_fix_commit": "abc123..."
  },
  "steps": {
    "baseline": {
      "skipped": false,
      "expected": "FAIL",
      "actual": "FAIL",
      "output_file": "results/MM-001/baseline-20240115T120000.txt",
      "output_tail": "--- FAIL: TestPluginRequest..."
    },
    "apply_diff": {
      "success": true,
      "diff_file": "results/MM-001/fix.diff",
      "diff": "diff --git a/server/channels/app/plugin_requests.go..."
    },
    "verification": {
      "expected": "PASS",
      "actual": "PASS",
      "exit_code": 0,
      "output_file": "results/MM-001/verify-20240115T120000.txt",
      "output_tail": "--- PASS: TestPluginRequest (0.12s)"
    }
  }
}
```

The suite result JSON at `results/suite-[timestamp].json` collects all run
outcomes and is the input to `report.sh`.

---

## Adding a new issue to the benchmark

1. Find the merge commit for the fix PR on GitHub. It is the commit listed as
   "Merge pull request #XXXXX" in the repo history.

2. Add an entry to `issues.json`:

```json
{
  "id": "MM-008",
  "pr": 99999,
  "issue": 99998,
  "merge_commit": "<merge commit hash>",
  "pre_fix_commit": "TBD",
  "title": "Short description of the bug",
  "bug_type": "permission|state|calculation|workflow",
  "test_command": "go test ./server/... -run TestMyFunction -v",
  "test_files": ["path/to/the_test.go"],
  "relevant_source_files": ["path/to/the_source.go"],
  "docs_relevant": ["business_rules.md#BR-XXX", "features.md#FEAT-XXX"]
}
```

3. Run `./resolve-commits.sh` to populate `pre_fix_commit`.

4. Verify the baseline fails:

```bash
./run-issue.sh MM-008 --skip-baseline
# (just to confirm the config loads)
./run-issue.sh MM-008
# baseline should FAIL
```

5. Verify that applying the original fix makes it pass. You can get the diff
   directly from GitHub: `https://github.com/mattermost/mattermost/pull/XXXXX.diff`

```bash
curl -L https://github.com/mattermost/mattermost/pull/99999.diff \
  > results/MM-008/fix.diff
# harness will pick it up automatically once run-issue.sh is waiting
```

---

## Directory structure

```
eval/harness/
├── README.md                     This file
├── issues.json                   Benchmark issue registry
├── agent-prompt-template.md      Documents the exact prompt structure
├── setup.sh                      First-time setup
├── resolve-commits.sh            Populate pre_fix_commit from git history
├── run-issue.sh                  Run a single issue benchmark
├── run-suite.sh                  Run the full suite
├── report.sh                     Print formatted results table
├── repos/
│   └── mattermost/               Cloned Mattermost repo (git checkout target)
└── results/
    ├── .gitkeep
    ├── MM-001/
    │   ├── baseline-[ts].txt     Test output before fix
    │   ├── prompt-[ts].md        Agent prompt
    │   ├── fix.diff              Agent's proposed fix (place here to proceed)
    │   ├── apply-[ts].txt        git apply output
    │   ├── verify-[ts].txt       Test output after fix
    │   └── [ts].json             Structured result
    ├── MM-002/ ... MM-007/
    └── suite-[ts].json           Aggregated suite result
```

---

## Troubleshooting

**`pre_fix_commit` is TBD**
Run `./resolve-commits.sh`. If commits still can't be found, the merge commits
may not have been fetched: `git -C repos/mattermost fetch --all`

**Baseline tests pass (unexpected)**
The `pre_fix_commit` may be pointing to the wrong commit, or the test doesn't
cover the regression. Check `resolve-commits.sh` output and compare with the
PR on GitHub.

**Go tests fail with database connection errors**
Postgres is not running or not ready. Start it with:
`docker compose -f repos/mattermost/docker/docker-compose.yml up -d postgres`

**`git apply` fails**
The diff from the agent doesn't apply cleanly to the checked-out commit.
Common causes: the diff was generated against a different base, or the patch
has trailing whitespace issues. Check `results/[ISSUE_ID]/apply-[ts].txt`.

**MM-002 fails with missing node_modules**
Run `npm install` in `repos/mattermost/webapp/channels/`.

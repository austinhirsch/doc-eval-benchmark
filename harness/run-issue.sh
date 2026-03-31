#!/bin/bash
# run-issue.sh — Run the benchmark for a single Mattermost issue
#
# Usage:
#   ./run-issue.sh <ISSUE_ID> [--with-docs] [--model claude|gpt4o] [--skip-baseline]
#
# Examples:
#   ./run-issue.sh MM-001
#   ./run-issue.sh MM-001 --with-docs
#   ./run-issue.sh MM-001 --with-docs --model gpt4o
#
# What this script does:
#   1. Loads issue config from issues.json
#   2. Checks out the Mattermost repo at pre_fix_commit (the bug is present)
#   3. Runs the relevant tests — expected to FAIL (validates baseline)
#   4. Constructs an AI agent prompt (with or without docs) and writes it to a file
#   5. Waits for a diff file to be placed at results/[ISSUE_ID]/fix.diff
#      (the AI agent runs externally against this prompt — see agent-prompt-template.md)
#   6. Applies the diff
#   7. Runs the same tests again — PASS means the fix is correct
#   8. Records a structured result JSON to results/[ISSUE_ID]/[timestamp].json
#
# The harness does NOT invoke any AI API directly. It constructs the prompt and
# waits for a diff. This keeps the harness model-agnostic.

set -euo pipefail

# ---------------------------------------------------------------------------
# Parse arguments
# ---------------------------------------------------------------------------
ISSUE_ID="${1:-}"
if [[ -z "$ISSUE_ID" ]]; then
  echo "Usage: $0 <ISSUE_ID> [--with-docs] [--model claude|gpt4o] [--skip-baseline]"
  echo "  ISSUE_ID: one of MM-001 through MM-007"
  exit 1
fi

WITH_DOCS=false
MODEL="claude"
SKIP_BASELINE=false

shift
while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-docs)      WITH_DOCS=true ;;
    --model)          MODEL="${2:-claude}"; shift ;;
    --skip-baseline)  SKIP_BASELINE=true ;;
    *)                echo "Unknown argument: $1"; exit 1 ;;
  esac
  shift
done

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$HARNESS_DIR/repos/mattermost"
ISSUES_JSON="$HARNESS_DIR/issues.json"
DOCS_DIR="$HARNESS_DIR/../../benchmarks/mattermost/docs"
RESULTS_DIR="$HARNESS_DIR/results/$ISSUE_ID"
TIMESTAMP=$(date +%Y%m%dT%H%M%S)
PROMPT_TEMPLATE="$HARNESS_DIR/agent-prompt-template.md"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${GREEN}[harness]${NC} $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC}    $*"; }
error()   { echo -e "${RED}[error]${NC}   $*" >&2; }
section() { echo -e "\n${BOLD}==> $*${NC}"; }

# Write a JSON field to a temp accumulator
result_file="$RESULTS_DIR/${TIMESTAMP}.json"

# ---------------------------------------------------------------------------
# Load issue config
# ---------------------------------------------------------------------------
section "Loading issue config: $ISSUE_ID"

if [[ ! -f "$ISSUES_JSON" ]]; then
  error "issues.json not found at $ISSUES_JSON"
  exit 1
fi

ISSUE_DATA=$(jq -r --arg id "$ISSUE_ID" '.issues[] | select(.id == $id)' "$ISSUES_JSON")
if [[ -z "$ISSUE_DATA" ]]; then
  error "Issue $ISSUE_ID not found in $ISSUES_JSON"
  error "Available issues: $(jq -r '.issues[].id' "$ISSUES_JSON" | tr '\n' ' ')"
  exit 1
fi

MERGE_COMMIT=$(echo "$ISSUE_DATA" | jq -r '.merge_commit')
PRE_FIX_COMMIT=$(echo "$ISSUE_DATA" | jq -r '.pre_fix_commit')
TITLE=$(echo "$ISSUE_DATA" | jq -r '.title')
TEST_COMMAND=$(echo "$ISSUE_DATA" | jq -r '.test_command')
BUG_TYPE=$(echo "$ISSUE_DATA" | jq -r '.bug_type')
PR_NUM=$(echo "$ISSUE_DATA" | jq -r '.pr')

# Collect test files and source files as space-separated strings
TEST_FILES=$(echo "$ISSUE_DATA" | jq -r '.test_files[]')
SOURCE_FILES=$(echo "$ISSUE_DATA" | jq -r '.relevant_source_files[]')

info "Issue:   $ISSUE_ID — $TITLE"
info "PR:      #$PR_NUM"
info "Commit:  $PRE_FIX_COMMIT"
info "Test:    $TEST_COMMAND"
info "Condition: $([ "$WITH_DOCS" == true ] && echo 'with-docs' || echo 'without-docs')"
info "Model:   $MODEL"

if [[ "$PRE_FIX_COMMIT" == "TBD" ]]; then
  error "pre_fix_commit for $ISSUE_ID is still 'TBD'."
  error "Run ./resolve-commits.sh to populate it."
  exit 1
fi

# ---------------------------------------------------------------------------
# Verify repo exists
# ---------------------------------------------------------------------------
if [[ ! -d "$REPO_DIR/.git" ]]; then
  error "Mattermost repo not found at $REPO_DIR"
  error "Run ./setup.sh first."
  exit 1
fi

mkdir -p "$RESULTS_DIR"

# ---------------------------------------------------------------------------
# Detect test type (go vs frontend)
# ---------------------------------------------------------------------------
is_frontend=false
if echo "$TEST_COMMAND" | grep -q "^npx\|^yarn\|^npm"; then
  is_frontend=true
  info "Test type: frontend (Node.js)"
else
  info "Test type: Go"
fi

# ---------------------------------------------------------------------------
# Helper: run tests and capture output
# ---------------------------------------------------------------------------
run_tests() {
  local label="$1"
  local output_file="$2"
  local exit_code=0

  info "Running tests ($label)..."
  if [[ "$is_frontend" == true ]]; then
    (
      cd "$REPO_DIR/webapp/channels"
      eval "$TEST_COMMAND" 2>&1
    ) > "$output_file" 2>&1 || exit_code=$?
  else
    (
      cd "$REPO_DIR"
      eval "$TEST_COMMAND" 2>&1
    ) > "$output_file" 2>&1 || exit_code=$?
  fi

  return $exit_code
}

# ---------------------------------------------------------------------------
# Step 1: Checkout pre-fix commit
# ---------------------------------------------------------------------------
section "Checking out pre-fix commit: $PRE_FIX_COMMIT"

# Stash any leftover state before switching commits
git -C "$REPO_DIR" stash --include-untracked --quiet 2>/dev/null || true
git -C "$REPO_DIR" checkout --detach "$PRE_FIX_COMMIT"
info "Checked out $PRE_FIX_COMMIT"

# ---------------------------------------------------------------------------
# Step 2: Baseline test run (should FAIL)
# ---------------------------------------------------------------------------
BASELINE_OUTPUT="$RESULTS_DIR/baseline-${TIMESTAMP}.txt"

if [[ "$SKIP_BASELINE" == true ]]; then
  warn "Skipping baseline test run (--skip-baseline passed)."
  BASELINE_PASS=false
else
  section "Baseline test run — expecting FAIL"
  baseline_exit=0
  run_tests "baseline" "$BASELINE_OUTPUT" || baseline_exit=$?

  if [[ "$baseline_exit" -eq 0 ]]; then
    warn "Baseline tests PASSED — the bug may not be present at this commit."
    warn "This could mean:"
    warn "  - pre_fix_commit is wrong (check resolve-commits.sh output)"
    warn "  - The test didn't cover the regression"
    warn "Continuing anyway, but results may be unreliable."
    BASELINE_PASS=true
  else
    info "Baseline tests FAILED (as expected). Exit code: $baseline_exit"
    BASELINE_PASS=false
  fi

  info "Baseline output saved to $BASELINE_OUTPUT"
fi

# ---------------------------------------------------------------------------
# Step 3: Build agent prompt
# ---------------------------------------------------------------------------
section "Building agent prompt"

PROMPT_FILE="$RESULTS_DIR/prompt-${TIMESTAMP}.md"
CONDITION=$([ "$WITH_DOCS" == true ] && echo "with-docs" || echo "without-docs")

{
  if [[ "$WITH_DOCS" == true ]]; then
    echo "You are fixing a bug in the Mattermost open source project."
    echo ""
    echo "## Product Documentation"
    echo ""
    for doc in personas.md business_rules.md features.md user_stories.md workflows.md; do
      doc_path="$DOCS_DIR/$doc"
      if [[ -f "$doc_path" ]]; then
        echo "### $doc"
        echo ""
        cat "$doc_path"
        echo ""
      else
        warn "  Doc not found, skipping: $doc_path"
      fi
    done
    echo "## Bug Report"
    echo ""
  else
    echo "You are fixing a bug in the Mattermost open source project."
    echo ""
    echo "## Bug Report"
    echo ""
  fi

  echo "**Issue:** $TITLE"
  echo "**PR:** https://github.com/mattermost/mattermost/pull/$PR_NUM"
  echo "**Bug type:** $BUG_TYPE"
  echo ""

  echo "## Relevant source file(s)"
  echo ""
  while IFS= read -r src_file; do
    full_path="$REPO_DIR/$src_file"
    if [[ -f "$full_path" ]]; then
      echo "### \`$src_file\`"
      echo ""
      echo '```'
      cat "$full_path"
      echo '```'
      echo ""
    else
      warn "  Source file not found at checkout: $full_path"
      echo "### \`$src_file\`"
      echo ""
      echo "_File not found at this commit._"
      echo ""
    fi
  done <<< "$SOURCE_FILES"

  echo "## Relevant test file(s)"
  echo ""
  while IFS= read -r test_file; do
    full_path="$REPO_DIR/$test_file"
    if [[ -f "$full_path" ]]; then
      echo "### \`$test_file\`"
      echo ""
      echo '```'
      cat "$full_path"
      echo '```'
      echo ""
    else
      warn "  Test file not found at checkout: $full_path"
      echo "### \`$test_file\`"
      echo ""
      echo "_File not found at this commit._"
      echo ""
    fi
  done <<< "$TEST_FILES"

  # Include baseline test output so the agent can see the failure
  if [[ -f "$BASELINE_OUTPUT" ]]; then
    echo "## Baseline test output (currently failing)"
    echo ""
    echo '```'
    cat "$BASELINE_OUTPUT"
    echo '```'
    echo ""
  fi

  if [[ "$WITH_DOCS" == true ]]; then
    echo "The tests listed above are currently failing. Using the product documentation"
    echo "above to understand the intended behavior, propose a minimal fix that makes them pass."
  else
    echo "The tests listed above are currently failing. Propose a minimal fix that makes them pass."
  fi

  echo ""
  echo "Output ONLY a unified diff (git diff format). No explanation. No prose."

} > "$PROMPT_FILE"

info "Agent prompt written to: $PROMPT_FILE"
info "Condition: $CONDITION"

# ---------------------------------------------------------------------------
# Step 4: Wait for diff from the AI agent
# ---------------------------------------------------------------------------
DIFF_FILE="$RESULTS_DIR/fix.diff"

section "Waiting for AI agent diff"
echo ""
echo "  The harness does not call any AI API directly."
echo "  To apply a fix, place a unified diff at:"
echo ""
echo "    $DIFF_FILE"
echo ""
echo "  The prompt for this run is at:"
echo ""
echo "    $PROMPT_FILE"
echo ""

# If the diff already exists (e.g. pre-supplied for automated runs), skip the wait.
if [[ -f "$DIFF_FILE" ]]; then
  info "Diff already present at $DIFF_FILE — proceeding."
else
  info "Waiting for $DIFF_FILE ... (Ctrl-C to abort)"
  # Poll for the diff file
  while [[ ! -f "$DIFF_FILE" ]]; do
    sleep 2
  done
  info "Diff detected."
fi

# ---------------------------------------------------------------------------
# Step 5: Apply the diff
# ---------------------------------------------------------------------------
section "Applying diff"

APPLY_OUTPUT="$RESULTS_DIR/apply-${TIMESTAMP}.txt"
apply_exit=0

(
  cd "$REPO_DIR"
  git apply "$DIFF_FILE" 2>&1
) > "$APPLY_OUTPUT" 2>&1 || apply_exit=$?

if [[ "$apply_exit" -ne 0 ]]; then
  error "Failed to apply diff (exit $apply_exit). See $APPLY_OUTPUT"
  cat "$APPLY_OUTPUT"
  APPLY_SUCCESS=false
else
  info "Diff applied successfully."
  APPLY_SUCCESS=true
fi

# ---------------------------------------------------------------------------
# Step 6: Verification test run (should PASS)
# ---------------------------------------------------------------------------
section "Verification test run — expecting PASS"

VERIFY_OUTPUT="$RESULTS_DIR/verify-${TIMESTAMP}.txt"
verify_exit=0
run_tests "verify" "$VERIFY_OUTPUT" || verify_exit=$?

if [[ "$verify_exit" -eq 0 ]]; then
  info "Verification tests PASSED."
  VERIFY_PASS=true
else
  warn "Verification tests FAILED (exit $verify_exit)."
  VERIFY_PASS=false
fi

info "Verification output saved to $VERIFY_OUTPUT"

# ---------------------------------------------------------------------------
# Step 7: Generate result JSON
# ---------------------------------------------------------------------------
section "Recording results"

DIFF_CONTENT=""
if [[ -f "$DIFF_FILE" ]]; then
  DIFF_CONTENT=$(cat "$DIFF_FILE" | jq -Rs .)
else
  DIFF_CONTENT='""'
fi

BASELINE_OUTPUT_CONTENT=""
if [[ -f "$BASELINE_OUTPUT" ]]; then
  BASELINE_OUTPUT_CONTENT=$(tail -50 "$BASELINE_OUTPUT" | jq -Rs .)
else
  BASELINE_OUTPUT_CONTENT='""'
fi

VERIFY_OUTPUT_CONTENT=$(tail -50 "$VERIFY_OUTPUT" | jq -Rs .)

OVERALL_RESULT="FAIL"
if [[ "$APPLY_SUCCESS" == true && "$VERIFY_PASS" == true ]]; then
  OVERALL_RESULT="PASS"
fi

cat > "$result_file" <<EOF
{
  "schema_version": "1.0",
  "run": {
    "issue_id": "$ISSUE_ID",
    "timestamp": "$TIMESTAMP",
    "condition": "$CONDITION",
    "model": "$MODEL",
    "result": "$OVERALL_RESULT"
  },
  "issue": {
    "title": $(echo "$TITLE" | jq -Rs .),
    "pr": $PR_NUM,
    "bug_type": "$BUG_TYPE",
    "merge_commit": "$MERGE_COMMIT",
    "pre_fix_commit": "$PRE_FIX_COMMIT"
  },
  "steps": {
    "baseline": {
      "skipped": $SKIP_BASELINE,
      "expected": "FAIL",
      "actual": $([ "$BASELINE_PASS" == true ] && echo '"PASS"' || echo '"FAIL"'),
      "output_file": "$BASELINE_OUTPUT",
      "output_tail": $BASELINE_OUTPUT_CONTENT
    },
    "apply_diff": {
      "success": $APPLY_SUCCESS,
      "diff_file": "$DIFF_FILE",
      "diff": $DIFF_CONTENT,
      "apply_output_file": "$APPLY_OUTPUT"
    },
    "verification": {
      "expected": "PASS",
      "actual": $([ "$VERIFY_PASS" == true ] && echo '"PASS"' || echo '"FAIL"'),
      "exit_code": $verify_exit,
      "output_file": "$VERIFY_OUTPUT",
      "output_tail": $VERIFY_OUTPUT_CONTENT
    }
  }
}
EOF

info "Result recorded to: $result_file"

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo "=============================================="
echo "  $ISSUE_ID — $CONDITION — $MODEL"
echo "  Result: $OVERALL_RESULT"
echo "=============================================="
echo ""

if [[ "$OVERALL_RESULT" == "FAIL" ]]; then
  exit 1
fi

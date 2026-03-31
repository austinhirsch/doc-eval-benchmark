#!/bin/bash
# run-suite.sh — Run the full Mattermost benchmark suite
#
# Runs all 7 issues in both conditions (without-docs and with-docs).
# With --multi-model, runs each condition under both claude and gpt4o.
#
# Usage:
#   ./run-suite.sh
#   ./run-suite.sh --multi-model
#   ./run-suite.sh --issues MM-001,MM-002,MM-003
#   ./run-suite.sh --model claude
#   ./run-suite.sh --conditions with-docs
#
# Default: 7 issues × 2 conditions = 14 runs
# With --multi-model: 7 issues × 2 conditions × 2 models = 28 runs
#
# Each run invokes run-issue.sh and collects the result JSON.
# On completion, writes results/suite-[timestamp].json and prints a summary table.

set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ISSUES_JSON="$HARNESS_DIR/issues.json"
RESULTS_DIR="$HARNESS_DIR/results"
TIMESTAMP=$(date +%Y%m%dT%H%M%S)
SUITE_RESULT_FILE="$RESULTS_DIR/suite-${TIMESTAMP}.json"

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------
MULTI_MODEL=false
FILTER_ISSUES=""   # comma-separated, empty = all
FILTER_CONDITIONS=""  # "with-docs" | "without-docs" | "" = both
FILTER_MODEL=""    # "claude" | "gpt4o" | "" = claude only (unless --multi-model)

# ---------------------------------------------------------------------------
# Parse arguments
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    --multi-model)    MULTI_MODEL=true ;;
    --issues)         FILTER_ISSUES="${2:-}"; shift ;;
    --conditions)     FILTER_CONDITIONS="${2:-}"; shift ;;
    --model)          FILTER_MODEL="${2:-}"; shift ;;
    --help|-h)
      echo "Usage: $0 [--multi-model] [--issues MM-001,MM-002] [--conditions with-docs|without-docs] [--model claude|gpt4o]"
      exit 0
      ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
  shift
done

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${GREEN}[suite]${NC} $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC}  $*"; }
error()   { echo -e "${RED}[error]${NC} $*" >&2; }
section() { echo -e "\n${BOLD}==> $*${NC}"; }

# ---------------------------------------------------------------------------
# Load issue list
# ---------------------------------------------------------------------------
if [[ ! -f "$ISSUES_JSON" ]]; then
  error "issues.json not found. Run ./setup.sh first."
  exit 1
fi

ALL_ISSUES=($(jq -r '.issues[].id' "$ISSUES_JSON"))

# Apply issue filter
if [[ -n "$FILTER_ISSUES" ]]; then
  IFS=',' read -ra ISSUE_LIST <<< "$FILTER_ISSUES"
else
  ISSUE_LIST=("${ALL_ISSUES[@]}")
fi

# Validate filtered issues
for id in "${ISSUE_LIST[@]}"; do
  if ! jq -e --arg id "$id" '.issues[] | select(.id == $id)' "$ISSUES_JSON" &>/dev/null; then
    error "Issue $id not found in issues.json"
    error "Available: ${ALL_ISSUES[*]}"
    exit 1
  fi
done

# Determine conditions
CONDITIONS=()
if [[ -n "$FILTER_CONDITIONS" ]]; then
  CONDITIONS=("$FILTER_CONDITIONS")
else
  CONDITIONS=("without-docs" "with-docs")
fi

# Determine models
MODELS=()
if [[ -n "$FILTER_MODEL" ]]; then
  MODELS=("$FILTER_MODEL")
elif [[ "$MULTI_MODEL" == true ]]; then
  MODELS=("claude" "gpt4o")
else
  MODELS=("claude")
fi

# ---------------------------------------------------------------------------
# Calculate total runs
# ---------------------------------------------------------------------------
total_runs=$(( ${#ISSUE_LIST[@]} * ${#CONDITIONS[@]} * ${#MODELS[@]} ))

section "Mattermost Benchmark Suite"
echo ""
echo "  Issues:     ${ISSUE_LIST[*]}"
echo "  Conditions: ${CONDITIONS[*]}"
echo "  Models:     ${MODELS[*]}"
echo "  Total runs: $total_runs"
echo ""

# ---------------------------------------------------------------------------
# Run loop
# ---------------------------------------------------------------------------
mkdir -p "$RESULTS_DIR"

declare -A RESULTS  # key: "issue|condition|model", value: PASS|FAIL|ERROR
run_index=0
pass_count=0
fail_count=0
error_count=0

for model in "${MODELS[@]}"; do
  for condition in "${CONDITIONS[@]}"; do
    for issue_id in "${ISSUE_LIST[@]}"; do
      run_index=$((run_index + 1))
      run_key="${issue_id}|${condition}|${model}"

      echo ""
      info "Run $run_index/$total_runs: $issue_id / $condition / $model"

      # Build run-issue.sh args
      args=("$issue_id" "--model" "$model")
      if [[ "$condition" == "with-docs" ]]; then
        args+=("--with-docs")
      fi

      run_exit=0
      "$HARNESS_DIR/run-issue.sh" "${args[@]}" || run_exit=$?

      if [[ "$run_exit" -eq 0 ]]; then
        RESULTS["$run_key"]="PASS"
        pass_count=$((pass_count + 1))
      elif [[ "$run_exit" -eq 1 ]]; then
        RESULTS["$run_key"]="FAIL"
        fail_count=$((fail_count + 1))
      else
        RESULTS["$run_key"]="ERROR"
        error_count=$((error_count + 1))
        warn "Run exited with code $run_exit — marking as ERROR"
      fi
    done
  done
done

# ---------------------------------------------------------------------------
# Build suite result JSON
# ---------------------------------------------------------------------------
section "Writing suite result JSON"

{
  echo "{"
  echo "  \"schema_version\": \"1.0\","
  echo "  \"suite\": {"
  echo "    \"timestamp\": \"$TIMESTAMP\","
  echo "    \"total_runs\": $total_runs,"
  echo "    \"passed\": $pass_count,"
  echo "    \"failed\": $fail_count,"
  echo "    \"errors\": $error_count"
  echo "  },"
  echo "  \"config\": {"
  echo "    \"issues\": $(printf '%s\n' "${ISSUE_LIST[@]}" | jq -Rs 'split("\n") | map(select(. != ""))'),"
  echo "    \"conditions\": $(printf '%s\n' "${CONDITIONS[@]}" | jq -Rs 'split("\n") | map(select(. != ""))'),"
  echo "    \"models\": $(printf '%s\n' "${MODELS[@]}" | jq -Rs 'split("\n") | map(select(. != ""))')"
  echo "  },"
  echo "  \"results\": {"

  first=true
  for model in "${MODELS[@]}"; do
    for condition in "${CONDITIONS[@]}"; do
      for issue_id in "${ISSUE_LIST[@]}"; do
        run_key="${issue_id}|${condition}|${model}"
        result="${RESULTS[$run_key]:-ERROR}"

        # Find the most recent result file for this run
        result_json_file=$(ls -t "$RESULTS_DIR/$issue_id/"*.json 2>/dev/null | head -1 || echo "")

        if [[ "$first" == false ]]; then echo "    ,"; fi
        first=false

        echo "    \"${issue_id}__${condition}__${model}\": {"
        echo "      \"result\": \"$result\","
        echo "      \"result_file\": \"$result_json_file\""
        echo "    }"
      done
    done
  done

  echo "  }"
  echo "}"
} > "$SUITE_RESULT_FILE"

info "Suite results written to: $SUITE_RESULT_FILE"

# ---------------------------------------------------------------------------
# Print summary
# ---------------------------------------------------------------------------
"$HARNESS_DIR/report.sh" "$SUITE_RESULT_FILE" || true

echo ""
echo "  Total:  $total_runs"
echo "  Passed: $pass_count"
echo "  Failed: $fail_count"
echo "  Errors: $error_count"
echo ""

if [[ "$fail_count" -gt 0 || "$error_count" -gt 0 ]]; then
  exit 1
fi

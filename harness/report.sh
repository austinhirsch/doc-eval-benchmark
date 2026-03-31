#!/bin/bash
# report.sh — Print a formatted comparison table from a suite result JSON
#
# Usage:
#   ./report.sh results/suite-20240115T120000.json
#   ./report.sh                                      # uses most recent suite file
#
# Output format:
#
#   Mattermost Benchmark Results
#   =============================
#   Model: claude
#   Date:  2024-01-15
#
#   Issue                                    Without Docs    With Docs    Delta
#   -------                                  ------------    ---------    -----
#   MM-001: Auth header passthrough          FAIL            PASS         +1
#   MM-002: Custom theme config              PASS            PASS          0
#   ...
#
#   Results: Without docs: 2/7 (29%) | With docs: 6/7 (86%) | Delta: +57%

set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ISSUES_JSON="$HARNESS_DIR/issues.json"
RESULTS_DIR="$HARNESS_DIR/results"

# ---------------------------------------------------------------------------
# Resolve suite file
# ---------------------------------------------------------------------------
SUITE_FILE="${1:-}"

if [[ -z "$SUITE_FILE" ]]; then
  SUITE_FILE=$(ls -t "$RESULTS_DIR"/suite-*.json 2>/dev/null | head -1 || echo "")
  if [[ -z "$SUITE_FILE" ]]; then
    echo "No suite result files found in $RESULTS_DIR"
    echo "Usage: $0 [suite-result.json]"
    exit 1
  fi
fi

if [[ ! -f "$SUITE_FILE" ]]; then
  echo "Suite file not found: $SUITE_FILE"
  exit 1
fi

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

pass_str()  { echo -e "${GREEN}PASS${NC}"; }
fail_str()  { echo -e "${RED}FAIL${NC}"; }
error_str() { echo -e "${YELLOW}ERR ${NC}"; }

result_colored() {
  case "$1" in
    PASS)  pass_str ;;
    FAIL)  fail_str ;;
    *)     error_str ;;
  esac
}

# ---------------------------------------------------------------------------
# Extract data
# ---------------------------------------------------------------------------
TIMESTAMP=$(jq -r '.suite.timestamp' "$SUITE_FILE")
DATE="${TIMESTAMP:0:8}"  # YYYYMMDD
TOTAL=$(jq -r '.suite.total_runs' "$SUITE_FILE")
PASSED=$(jq -r '.suite.passed' "$SUITE_FILE")

MODELS=($(jq -r '.config.models[]' "$SUITE_FILE"))
CONDITIONS=($(jq -r '.config.conditions[]' "$SUITE_FILE"))
ISSUE_IDS=($(jq -r '.config.issues[]' "$SUITE_FILE"))

# ---------------------------------------------------------------------------
# Build lookup: issue_id -> title
# ---------------------------------------------------------------------------
declare -A ISSUE_TITLES
while IFS= read -r line; do
  id=$(echo "$line" | jq -r '.id')
  title=$(echo "$line" | jq -r '.title')
  ISSUE_TITLES["$id"]="$title"
done < <(jq -c '.issues[]' "$ISSUES_JSON")

# ---------------------------------------------------------------------------
# Print report for each model
# ---------------------------------------------------------------------------
for model in "${MODELS[@]}"; do
  echo ""
  echo "Mattermost Benchmark Results"
  echo "============================="
  echo "Model: $model"
  echo "Date:  ${DATE:0:4}-${DATE:4:2}-${DATE:6:2}"
  echo ""

  # Determine which conditions are present for this model
  model_conditions=()
  for cond in "${CONDITIONS[@]}"; do
    model_conditions+=("$cond")
  done

  # Column headers
  printf "%-44s" "Issue"
  for cond in "${model_conditions[@]}"; do
    if [[ "$cond" == "without-docs" ]]; then
      printf "%-16s" "Without Docs"
    else
      printf "%-13s" "With Docs"
    fi
  done
  if [[ "${#model_conditions[@]}" -ge 2 ]]; then
    printf "%-6s" "Delta"
  fi
  echo ""

  printf "%-44s" "-------"
  for cond in "${model_conditions[@]}"; do
    if [[ "$cond" == "without-docs" ]]; then
      printf "%-16s" "------------"
    else
      printf "%-13s" "---------"
    fi
  done
  if [[ "${#model_conditions[@]}" -ge 2 ]]; then
    printf "%-6s" "-----"
  fi
  echo ""

  # Per-issue rows
  without_pass=0
  without_total=0
  with_pass=0
  with_total=0

  for issue_id in "${ISSUE_IDS[@]}"; do
    title="${ISSUE_TITLES[$issue_id]:-Unknown}"
    # Truncate title to fit
    short_title="${title:0:35}"
    label="${issue_id}: ${short_title}"
    printf "%-44s" "${label:0:43}"

    declare -A row_results
    for cond in "${model_conditions[@]}"; do
      run_key="${issue_id}__${cond}__${model}"
      result=$(jq -r --arg k "$run_key" '.results[$k].result // "N/A"' "$SUITE_FILE")
      row_results["$cond"]="$result"
    done

    for cond in "${model_conditions[@]}"; do
      result="${row_results[$cond]:-N/A}"
      colored=$(result_colored "$result")
      if [[ "$cond" == "without-docs" ]]; then
        printf "%-16s" ""
        echo -ne "$colored"
        printf "%-12s" ""
        # Track stats
        without_total=$((without_total + 1))
        [[ "$result" == "PASS" ]] && without_pass=$((without_pass + 1))
      else
        printf "%-13s" ""
        echo -ne "$colored"
        printf "%-9s" ""
        with_total=$((with_total + 1))
        [[ "$result" == "PASS" ]] && with_pass=$((with_pass + 1))
      fi
    done

    # Delta column
    if [[ "${#model_conditions[@]}" -ge 2 ]]; then
      without="${row_results[without-docs]:-N/A}"
      with="${row_results[with-docs]:-N/A}"
      delta=0
      [[ "$with" == "PASS" ]] && delta=$((delta + 1))
      [[ "$without" == "PASS" ]] && delta=$((delta - 1))
      if [[ "$delta" -gt 0 ]]; then
        printf "${GREEN}+%d${NC}" "$delta"
      elif [[ "$delta" -lt 0 ]]; then
        printf "${RED}%d${NC}" "$delta"
      else
        printf " 0"
      fi
    fi

    echo ""
  done

  echo ""

  # Summary row
  if [[ "${#model_conditions[@]}" -ge 2 && "$without_total" -gt 0 && "$with_total" -gt 0 ]]; then
    without_pct=$(( (without_pass * 100) / without_total ))
    with_pct=$(( (with_pass * 100) / with_total ))
    delta_pct=$(( with_pct - without_pct ))

    delta_sign=""
    [[ "$delta_pct" -gt 0 ]] && delta_sign="+"

    printf "Results: Without docs: ${GREEN}%d/%d (%d%%)${NC} | With docs: ${GREEN}%d/%d (%d%%)${NC} | Delta: " \
      "$without_pass" "$without_total" "$without_pct" \
      "$with_pass" "$with_total" "$with_pct"

    if [[ "$delta_pct" -gt 0 ]]; then
      printf "${GREEN}${delta_sign}${delta_pct}%%${NC}\n"
    elif [[ "$delta_pct" -lt 0 ]]; then
      printf "${RED}${delta_pct}%%${NC}\n"
    else
      printf "0%%\n"
    fi
  elif [[ "${#model_conditions[@]}" -eq 1 ]]; then
    cond="${model_conditions[0]}"
    if [[ "$cond" == "without-docs" ]]; then
      pct=$(( (without_pass * 100) / (without_total > 0 ? without_total : 1) ))
      echo "Results ($cond): $without_pass/$without_total ($pct%)"
    else
      pct=$(( (with_pass * 100) / (with_total > 0 ? with_total : 1) ))
      echo "Results ($cond): $with_pass/$with_total ($pct%)"
    fi
  fi

  echo ""
done

echo "Suite file: $SUITE_FILE"
echo ""

#!/bin/bash
# resolve-commits.sh — Populate pre_fix_commit fields in issues.json
#
# For each issue in issues.json whose pre_fix_commit is "TBD", this script:
#   1. Checks out the Mattermost repo (must already exist via setup.sh)
#   2. Resolves the parent commit of the merge_commit using:
#        git log [merge_commit]^1 --format=%H
#   3. Updates issues.json in-place with the resolved value
#
# Usage:
#   ./resolve-commits.sh
#   ./resolve-commits.sh --dry-run   # print resolved commits, do not write

set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$HARNESS_DIR/repos/mattermost"
ISSUES_JSON="$HARNESS_DIR/issues.json"

DRY_RUN=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    *) echo "Unknown argument: $arg" && exit 1 ;;
  esac
done

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[resolve]${NC} $*"; }
warn()  { echo -e "${YELLOW}[warn]${NC}    $*"; }
error() { echo -e "${RED}[error]${NC}   $*" >&2; }

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------
if [[ ! -d "$REPO_DIR/.git" ]]; then
  error "Mattermost repo not found at $REPO_DIR"
  error "Run ./setup.sh first."
  exit 1
fi

if ! command -v jq &>/dev/null; then
  error "jq is required. Install with: brew install jq / apt install jq"
  exit 1
fi

# ---------------------------------------------------------------------------
# Resolve parent commits
# ---------------------------------------------------------------------------
info "Fetching all commits from origin (needed to resolve parents)..."
git -C "$REPO_DIR" fetch --quiet origin

UPDATED_JSON="$ISSUES_JSON"
TEMP_JSON=$(mktemp)
cp "$ISSUES_JSON" "$TEMP_JSON"

issue_count=$(jq '.issues | length' "$ISSUES_JSON")
resolved=0
skipped=0
failed=0

for i in $(seq 0 $((issue_count - 1))); do
  id=$(jq -r ".issues[$i].id" "$ISSUES_JSON")
  merge_commit=$(jq -r ".issues[$i].merge_commit" "$ISSUES_JSON")
  pre_fix=$(jq -r ".issues[$i].pre_fix_commit" "$ISSUES_JSON")

  if [[ "$pre_fix" != "TBD" ]]; then
    info "  $id: already resolved ($pre_fix), skipping"
    skipped=$((skipped + 1))
    continue
  fi

  # Resolve parent using ^1 (first parent of merge commit)
  parent=$(git -C "$REPO_DIR" log --format="%H" -1 "${merge_commit}^1" 2>/dev/null || echo "")

  if [[ -z "$parent" ]]; then
    warn "  $id: could not resolve parent of $merge_commit — make sure the commit exists in the repo"
    failed=$((failed + 1))
    continue
  fi

  info "  $id: $merge_commit^1 = $parent"

  if [[ "$DRY_RUN" == false ]]; then
    # Update the JSON in-place using jq
    jq ".issues[$i].pre_fix_commit = \"$parent\"" "$TEMP_JSON" > "${TEMP_JSON}.new"
    mv "${TEMP_JSON}.new" "$TEMP_JSON"
  fi

  resolved=$((resolved + 1))
done

if [[ "$DRY_RUN" == false && "$resolved" -gt 0 ]]; then
  cp "$TEMP_JSON" "$ISSUES_JSON"
  info "Updated $ISSUES_JSON with $resolved resolved commits."
elif [[ "$DRY_RUN" == true ]]; then
  warn "Dry run — no changes written to $ISSUES_JSON"
fi

rm -f "$TEMP_JSON" "${TEMP_JSON}.new" 2>/dev/null || true

echo ""
echo "  Resolved:  $resolved"
echo "  Skipped:   $skipped (already set)"
echo "  Failed:    $failed"
echo ""

if [[ "$failed" -gt 0 ]]; then
  warn "Some commits could not be resolved. The merge commits may not have been fetched."
  warn "Try: git -C $REPO_DIR fetch --all"
  exit 1
fi

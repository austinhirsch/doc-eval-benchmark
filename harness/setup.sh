#!/bin/bash
# setup.sh — Prepare the Mattermost benchmark harness environment
#
# What this does:
#   1. Verifies prerequisites (go, node, docker, git, jq)
#   2. Clones or updates the mattermost/mattermost repo
#   3. Creates the results directory structure
#   4. Reminds you to run resolve-commits.sh to populate pre_fix_commit fields
#
# Usage:
#   ./setup.sh
#   ./setup.sh --skip-clone   # skip repo clone (if already present)

set -euo pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$HARNESS_DIR/repos/mattermost"
RESULTS_DIR="$HARNESS_DIR/results"
ISSUES_JSON="$HARNESS_DIR/issues.json"

SKIP_CLONE=false
for arg in "$@"; do
  case "$arg" in
    --skip-clone) SKIP_CLONE=true ;;
    *) echo "Unknown argument: $arg" && exit 1 ;;
  esac
done

# ---------------------------------------------------------------------------
# Color output helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m' # No Color

info()    { echo -e "${GREEN}[setup]${NC} $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC}  $*"; }
error()   { echo -e "${RED}[error]${NC} $*" >&2; }
section() { echo -e "\n${BOLD}==> $*${NC}"; }

# ---------------------------------------------------------------------------
# Prerequisite checks
# ---------------------------------------------------------------------------
check_prereq() {
  local cmd="$1"
  local min_version_desc="${2:-}"
  local install_hint="${3:-}"

  if ! command -v "$cmd" &>/dev/null; then
    error "Required command not found: $cmd"
    if [[ -n "$install_hint" ]]; then
      error "  Install hint: $install_hint"
    fi
    return 1
  fi

  info "  $cmd ... OK"
  return 0
}

check_go_version() {
  local go_version
  go_version=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
  local major minor
  major=$(echo "$go_version" | cut -d. -f1)
  minor=$(echo "$go_version" | cut -d. -f2)

  if [[ "$major" -lt 1 ]] || [[ "$major" -eq 1 && "$minor" -lt 21 ]]; then
    error "Go 1.21+ required, found go$go_version"
    return 1
  fi
  info "  go version: $go_version ... OK"
}

check_node_version() {
  local node_version
  node_version=$(node --version 2>/dev/null | sed 's/v//')
  local major
  major=$(echo "$node_version" | cut -d. -f1)

  if [[ "$major" -lt 18 ]]; then
    error "Node.js 18+ required, found v$node_version"
    return 1
  fi
  info "  node version: $node_version ... OK"
}

check_docker_running() {
  if ! docker info &>/dev/null; then
    warn "Docker is installed but the daemon is not running."
    warn "  Start Docker Desktop or run: sudo systemctl start docker"
    warn "  Docker is required to run the Postgres test database."
    warn "  You can still run ./setup.sh and resolve-commits.sh without it."
    return 0  # non-fatal during setup
  fi
  info "  docker daemon ... running"
}

# ---------------------------------------------------------------------------
# Clone or update repo
# ---------------------------------------------------------------------------
setup_repo() {
  if [[ "$SKIP_CLONE" == true ]]; then
    info "Skipping clone (--skip-clone passed)."
    if [[ ! -d "$REPO_DIR/.git" ]]; then
      error "Repo not found at $REPO_DIR but --skip-clone was set. Aborting."
      exit 1
    fi
    return
  fi

  mkdir -p "$HARNESS_DIR/repos"

  if [[ -d "$REPO_DIR/.git" ]]; then
    info "Repo already present at $REPO_DIR"
    info "Fetching latest..."
    git -C "$REPO_DIR" fetch --quiet origin
    info "  Fetch complete."
  else
    info "Cloning mattermost/mattermost (this is large — ~2GB, may take several minutes)..."
    git clone --filter=blob:none \
      https://github.com/mattermost/mattermost.git \
      "$REPO_DIR"
    info "  Clone complete."
  fi
}

# ---------------------------------------------------------------------------
# Create results directory structure
# ---------------------------------------------------------------------------
setup_results() {
  mkdir -p "$RESULTS_DIR"
  # One subdirectory per issue for run artifacts
  if [[ -f "$ISSUES_JSON" ]]; then
    local ids
    ids=$(jq -r '.issues[].id' "$ISSUES_JSON" 2>/dev/null || true)
    for id in $ids; do
      mkdir -p "$RESULTS_DIR/$id"
    done
  fi
  # Ensure .gitkeep exists so the directory is tracked
  touch "$RESULTS_DIR/.gitkeep"
  info "Results directory structure created at $RESULTS_DIR"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
  section "Checking prerequisites"

  local failed=false

  check_prereq "git"   "any recent version" "https://git-scm.com" || failed=true
  check_prereq "jq"    "1.6+"               "brew install jq / apt install jq" || failed=true
  check_prereq "go"    "1.21+"              "https://go.dev/dl/" || true  # version checked below
  check_prereq "node"  "18+"               "https://nodejs.org" || true   # version checked below
  check_prereq "docker" ""                 "https://docs.docker.com/get-docker/" || true

  if command -v go &>/dev/null; then
    check_go_version || failed=true
  else
    failed=true
  fi

  if command -v node &>/dev/null; then
    check_node_version || failed=true
  else
    failed=true
  fi

  if command -v docker &>/dev/null; then
    check_docker_running
  fi

  if [[ "$failed" == true ]]; then
    error "One or more prerequisites are missing or out of date. Fix the above and re-run."
    exit 1
  fi

  section "Setting up Mattermost repo"
  setup_repo

  section "Creating results directory structure"
  setup_results

  section "Done"
  echo ""
  info "Harness is ready."
  echo ""
  echo "  Next steps:"
  echo "  1. Populate pre_fix_commit fields:"
  echo "       ./resolve-commits.sh"
  echo ""
  echo "  2. Start the test database (required for Go tests):"
  echo "       cd $REPO_DIR"
  echo "       docker compose -f docker/docker-compose.yml up -d postgres"
  echo ""
  echo "  3. Run a single issue benchmark:"
  echo "       ./run-issue.sh MM-001"
  echo "       ./run-issue.sh MM-001 --with-docs"
  echo ""
  echo "  4. Run the full suite:"
  echo "       ./run-suite.sh"
  echo "       ./run-suite.sh --multi-model"
  echo ""
}

main "$@"

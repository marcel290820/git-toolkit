#!/usr/bin/env bash
set -euo pipefail

# worktree-agent-setup.sh
# Create git worktrees for a list of features and open each in a new VS Code window.
#
# Defaults:
# - Repo: must be executed inside a git repository (current directory or below)
# - Base branch: defaults to 'main' (override with --base)
# - Branch name: feat/<sanitized-feature-name>
# - Worktree path: "<repo-parent>/<repo-name>-<sanitized-feature>"
# - Opens VS Code window for each worktree (disable with --no-open)
#
# Usage examples:
#   ./worktree-agent-setup.sh feature-one "cool-feature-2"
#   ./worktree-agent-setup.sh --base main user-auth payment-integration

usage() {
  cat <<'EOF'
Usage: worktree-agent-setup.sh [options] <feature1> [feature2 ...]

Options:
  --base <branch>   Base branch to branch from (default: main)
  --no-open         Do not open VS Code windows after creating worktrees
  -h, --help        Show this help and exit

Examples:
  worktree-agent-setup.sh feature-one "cool-feature-2"
  worktree-agent-setup.sh --base main user-auth payment-integration
EOF
}

command -v git >/dev/null 2>&1 || { echo "Error: git is required" >&2; exit 1; }

BASE_BRANCH="main"
OPEN_VSCODE=1

# Parse options
ARGS=()
while [[ $# -gt 0 ]]; do
  case "${1:-}" in
    --base)
      [[ $# -lt 2 ]] && { echo "--base requires a branch name" >&2; exit 1; }
      BASE_BRANCH="$2"; shift 2 ;;
    --no-open)
      OPEN_VSCODE=0; shift ;;
    -h|--help)
      usage; exit 0 ;;
    --)
      shift; while [[ $# -gt 0 ]]; do ARGS+=("$1"); shift; done ;;
    -*)
      echo "Unknown option: $1" >&2; usage; exit 1 ;;
    *)
      ARGS+=("$1"); shift ;;
  esac
done

if [[ ${#ARGS[@]} -eq 0 ]]; then
  echo "Error: provide at least one feature name" >&2
  usage
  exit 1
fi

# Determine repo dir: must be executed inside a git repo
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  REPO_DIR="$(git rev-parse --show-toplevel)"
else
  echo "Error: not inside a git repository." >&2
  exit 1
fi

# Normalize REPO_DIR
REPO_DIR="$(cd "$REPO_DIR" && pwd)"

# No branch detection/fetching: keep it simple with default 'main' (or user-provided --base)

REPO_NAME="$(basename "$REPO_DIR")"

# Always create worktrees in the parent directory of the repository
PARENT_DIR="$(dirname "$REPO_DIR")"
WORKTREE_BASE_DIR="$PARENT_DIR"
echo "Worktrees will be created under: $WORKTREE_BASE_DIR" >&2

# Helper: sanitize feature to branch segment
sanitize() {
  local s="$1"
  # Lowercase, replace sequences of invalid chars with '-', remove slashes for feat/ branches
  s="$(printf '%s' "$s" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9._-' '-')"
  # Trim leading/trailing dashes
  s="$(printf '%s' "$s" | sed -e 's/^-*//' -e 's/-*$//')"
  # Avoid empty
  if [[ -z "$s" ]]; then s="feature"; fi
  printf '%s' "$s"
}

# Helper: open in VS Code
open_in_code() {
  local path="$1"
  if [[ "$OPEN_VSCODE" -eq 0 ]]; then return 0; fi
  if command -v code >/dev/null 2>&1; then
    code -n "$path" || open -n -a "Visual Studio Code" "$path" || true
  else
    # Fallback to macOS open
    open -n -a "Visual Studio Code" "$path" || true
  fi
}

## Simplicity: no branch/worktree existence checks

# Process each feature
created_paths=()
for feat in "${ARGS[@]}"; do
  sanitized="$(sanitize "$feat")"
  branch_name="feat/$sanitized"
  worktree_path="$WORKTREE_BASE_DIR/${REPO_NAME}-${sanitized}"

  printf "\n==> Creating worktree: branch '%s' from '%s' at '%s'\n" "$branch_name" "$BASE_BRANCH" "$worktree_path"

  # Just run worktree add to create the branch from base; keep going on errors
  echo "   Creating worktree and branch from '$BASE_BRANCH'"
  if ! git -C "$REPO_DIR" worktree add -b "$branch_name" "$worktree_path" "$BASE_BRANCH"; then
    echo "   Error: worktree add failed for '$branch_name' (path: $worktree_path)" >&2
    continue
  fi

  created_paths+=("$worktree_path")
  open_in_code "$worktree_path"
  echo "   Done: $worktree_path"

done

# Summary
if [[ ${#created_paths[@]} -gt 0 ]]; then
  printf "\nCreated worktrees:\n"
  for p in "${created_paths[@]}"; do
    echo " - $p"
  done
else
  printf "\nNo worktrees created.\n"
fi

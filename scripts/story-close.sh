#!/usr/bin/env bash
# Usage: scripts/story-close.sh <issue-number>
#
# Run AFTER the PR has been merged on GitHub.
# Moves board → Done, returns to main, prunes the merged branch.

set -euo pipefail

issue="${1:?usage: $0 <issue-number>}"
repo="algoSiliguri/TraceKernel"

# Move board (best-effort)
# shellcheck disable=SC1091
. "$(dirname "$0")/_board.sh"
if ! board_move_issue "$issue" "Done"; then
  echo "(board move skipped — see docs/PROJECT_BOARD_SETUP.md)" >&2
fi

# Return to main
git checkout main
git pull --ff-only origin main 2>/dev/null || \
  echo "(skipped pull — no remote 'origin/main' yet)" >&2

# Prune merged story branch if present
merged_branch=$(git branch --list "story/${issue}-*" | tr -d ' *' || true)
if [ -n "$merged_branch" ]; then
  if git branch -d "$merged_branch" 2>/dev/null; then
    echo "Pruned branch $merged_branch."
  else
    echo "(branch $merged_branch not fully merged into main — left in place)" >&2
  fi
fi

echo
echo "Issue #${issue} closed. On main, up to date."

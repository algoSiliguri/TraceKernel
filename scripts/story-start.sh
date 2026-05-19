#!/usr/bin/env bash
# Usage: scripts/story-start.sh <issue-number>
#
# 1. Enforces clean main branch
# 2. Fetches story title from GitHub
# 3. Creates branch story/<issue>-<slug>
# 4. Prints the full issue body for context
# 5. Best-effort: moves board → In Progress

set -euo pipefail

issue="${1:?usage: $0 <issue-number>}"
repo="algoSiliguri/TraceKernel"

# Enforce clean main
current=$(git rev-parse --abbrev-ref HEAD)
if [ "$current" != "main" ]; then
  echo "error: must be on main (currently on $current)" >&2
  exit 1
fi
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "error: working tree dirty — commit or stash first" >&2
  git status --short
  exit 1
fi

# Pull latest (best-effort; ignore if no remote yet)
git pull --ff-only origin main 2>/dev/null || \
  echo "(skipped pull — no remote 'origin/main' yet)" >&2

# Derive branch name from issue title
if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh CLI not found on PATH" >&2
  exit 1
fi
title=$(gh issue view "$issue" --repo "$repo" --json title --jq .title)
slug=$(echo "$title" \
  | tr '[:upper:]' '[:lower:]' \
  | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' \
  | cut -c1-50)
branch="story/${issue}-${slug}"

git checkout -b "$branch"

# Print issue for context
echo
echo "=== Issue #${issue} ==="
gh issue view "$issue" --repo "$repo"
echo

# Move board (best-effort)
# shellcheck disable=SC1091
. "$(dirname "$0")/_board.sh"
if ! board_move_issue "$issue" "In Progress"; then
  echo "(board move skipped — see docs/PROJECT_BOARD_SETUP.md)" >&2
fi

echo
echo "Story $issue started on branch $branch."
echo "Next: implement → commit → scripts/story-done.sh"

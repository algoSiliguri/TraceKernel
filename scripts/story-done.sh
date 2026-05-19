#!/usr/bin/env bash
# Usage: scripts/story-done.sh
#
# Run from a story branch. Tests (when present), pushes branch, creates PR,
# moves board → In Review.

set -euo pipefail

branch=$(git rev-parse --abbrev-ref HEAD)
issue=$(echo "$branch" | sed -nE 's|^story/([0-9]+)-.*|\1|p')
repo="algoSiliguri/TraceKernel"

if [[ "$branch" == "main" ]] || [[ -z "$issue" ]]; then
  echo "error: not on a story/<N>-... branch (currently $branch)" >&2
  exit 1
fi
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "error: uncommitted changes — commit first" >&2
  git status --short
  exit 1
fi

# Run project tests/typecheck if package.json exists (PR1+ adds them)
if [ -f package.json ]; then
  echo "==> npm test"
  npm test
  echo "==> npm run typecheck"
  npm run typecheck
else
  echo "(skipped npm test/typecheck — no package.json yet; PR1 adds these)"
fi

# Push branch
git push -u origin "$branch"

# Open PR
if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh CLI not found on PATH" >&2
  exit 1
fi
title=$(gh issue view "$issue" --repo "$repo" --json title --jq .title)
gh pr create \
  --repo "$repo" \
  --title "$title" \
  --body "$(printf 'Closes #%s\n\nSee the issue for acceptance criteria and verification commands.\n' "$issue")"

# Move board (best-effort)
# shellcheck disable=SC1091
. "$(dirname "$0")/_board.sh"
if ! board_move_issue "$issue" "In Review"; then
  echo "(board move skipped — see docs/PROJECT_BOARD_SETUP.md)" >&2
fi

echo
echo "PR opened for story #${issue}. Wait for CI + review."

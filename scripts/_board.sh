# shellcheck shell=bash
# Source, don't execute.
#
# Shared GitHub Project board helpers for TraceKernel story scripts.
# In PR0, board moves are no-ops (return non-zero so callers print a
# "skipped" message). Wire real GraphQL in PR1+ per docs/PROJECT_BOARD_SETUP.md.

TK_PROJECT_NUMBER="${TK_PROJECT_NUMBER:-}"
TK_PROJECT_OWNER="${TK_PROJECT_OWNER:-algoSiliguri}"

# board_move_issue <issue-number> <status>
#   status ∈ {Inbox, Ready, In Progress, In Review, Done}
#
# Returns:
#   0  on success
#   1  if TK_PROJECT_NUMBER is unset (caller treats as "skipped")
#   2  on GraphQL failure
board_move_issue() {
  local issue="$1" status="$2"

  if [ -z "$TK_PROJECT_NUMBER" ]; then
    return 1
  fi

  # TODO(PR1+): real GraphQL implementation.
  #   1. Resolve project node id from TK_PROJECT_OWNER + TK_PROJECT_NUMBER
  #   2. Resolve issue node id from --repo + issue number
  #   3. addProjectV2ItemById (idempotent)
  #   4. updateProjectV2ItemFieldValue Status → $status
  # See https://docs.github.com/en/graphql/reference/mutations
  echo "(board_move_issue stub — wire GraphQL in PR1+ per docs/PROJECT_BOARD_SETUP.md)" >&2
  return 1
}

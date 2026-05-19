# shellcheck shell=bash
# Source, don't execute.
#
# Shared GitHub Project v2 board helpers for TraceKernel story scripts.
# Wired against project #2 at https://github.com/users/algoSiliguri/projects/2
# Portable to bash 3.2 (macOS default) — no associative arrays.

TK_PROJECT_NUMBER="${TK_PROJECT_NUMBER:-2}"
TK_PROJECT_OWNER="${TK_PROJECT_OWNER:-algoSiliguri}"
TK_PROJECT_REPO="${TK_PROJECT_REPO:-algoSiliguri/TraceKernel}"

# Project + Status field node IDs (resolved once at board-setup time;
# stable for the life of the project — re-resolve if you recreate it).
TK_PROJECT_NODE_ID="${TK_PROJECT_NODE_ID:-PVT_kwHOBmM-DM4BYNBi}"
TK_STATUS_FIELD_ID="${TK_STATUS_FIELD_ID:-PVTSSF_lAHOBmM-DM4BYNBizhTUfsc}"

# _board_status_option_id <status-name> → echoes option id (or empty)
_board_status_option_id() {
  case "$1" in
    "Inbox")        echo "1f5b561f" ;;
    "Ready")        echo "6cd6d322" ;;
    "In Progress")  echo "e643cd9d" ;;
    "In Review")    echo "f01c96b6" ;;
    "Done")         echo "b6b39b85" ;;
    *)              echo "" ;;
  esac
}

# board_move_issue <issue-number> <status>
#   status ∈ {Inbox, Ready, In Progress, In Review, Done}
#
# Returns:
#   0  on success
#   1  if TK_PROJECT_NUMBER is unset
#   2  on GraphQL failure
board_move_issue() {
  local issue="$1" status="$2"

  if [ -z "$TK_PROJECT_NUMBER" ]; then
    return 1
  fi
  if ! command -v gh >/dev/null 2>&1; then
    echo "board_move_issue: gh CLI not on PATH" >&2
    return 2
  fi

  local option_id
  option_id=$(_board_status_option_id "$status")
  if [ -z "$option_id" ]; then
    echo "board_move_issue: unknown status '$status'" >&2
    return 2
  fi

  # 1. Resolve issue node id
  local issue_node_id
  issue_node_id=$(gh issue view "$issue" --repo "$TK_PROJECT_REPO" \
                    --json id --jq .id 2>/dev/null) || {
    echo "board_move_issue: cannot resolve issue #$issue" >&2
    return 2
  }

  # 2. Add issue to project (idempotent — returns existing item if already present)
  local item_id
  item_id=$(gh api graphql -f query='
    mutation($project: ID!, $content: ID!) {
      addProjectV2ItemById(input: {projectId: $project, contentId: $content}) {
        item { id }
      }
    }
  ' -F project="$TK_PROJECT_NODE_ID" -F content="$issue_node_id" \
    --jq '.data.addProjectV2ItemById.item.id' 2>/dev/null) || {
    echo "board_move_issue: addProjectV2ItemById failed" >&2
    return 2
  }

  # 3. Set Status field
  gh api graphql -f query='
    mutation($project: ID!, $item: ID!, $field: ID!, $option: String!) {
      updateProjectV2ItemFieldValue(input: {
        projectId: $project
        itemId: $item
        fieldId: $field
        value: { singleSelectOptionId: $option }
      }) {
        projectV2Item { id }
      }
    }
  ' -F project="$TK_PROJECT_NODE_ID" -F item="$item_id" \
    -F field="$TK_STATUS_FIELD_ID" -F option="$option_id" \
    >/dev/null 2>&1 || {
    echo "board_move_issue: updateProjectV2ItemFieldValue failed" >&2
    return 2
  }

  return 0
}

# Project Board Setup (manual, one-time)

> **Status: ✅ DONE (2026-05-19).** Board live at https://github.com/users/algoSiliguri/projects/2.
> Project number `2`, node IDs wired into `scripts/_board.sh`. Steps below are kept as a runbook for re-creating the board if it is ever deleted.

Follow these steps once when bootstrapping the GitHub Project. After that, story scripts handle board movement automatically via `scripts/_board.sh`.

## Prerequisites

```bash
gh auth status                     # confirm authenticated
gh auth refresh -s project          # add `project` scope if missing
```

## 1. Create the project

```bash
gh project create \
  --owner algoSiliguri \
  --title "TraceKernel" \
  --format json
# → note the "number" returned (call this NN below)
```

## 2. Rename Status field options (Inbox / Ready / In Progress / In Review / Done)

Use the GraphQL mutation (the `gh` CLI has no flag for this yet):

```bash
# Get the Status field id first
gh project field-list NN --owner algoSiliguri --format json | jq '.fields[] | select(.name=="Status")'

# Then mutate the options (replace FIELD_ID below)
gh api graphql -f query='
mutation {
  updateProjectV2Field(input: {
    fieldId: "FIELD_ID"
    singleSelectOptions: [
      {name: "Inbox",       color: GRAY,   description: "Not triaged"}
      {name: "Ready",       color: GREEN,  description: "Meets Definition of Ready"}
      {name: "In Progress", color: YELLOW, description: "Branch cut, WIP"}
      {name: "In Review",   color: BLUE,   description: "PR open, awaiting CI + review"}
      {name: "Done",        color: PURPLE, description: "Merged"}
    ]
  }) {
    projectV2Field { ... on ProjectV2SingleSelectField { name options { id name } } }
  }
}'
```

## 3. Add custom fields (CLI)

```bash
gh project field-create NN --owner algoSiliguri --name "Type"         --data-type SINGLE_SELECT --single-select-options "Epic,Story,Bug,Spike"
gh project field-create NN --owner algoSiliguri --name "Epic"         --data-type TEXT
gh project field-create NN --owner algoSiliguri --name "Risk"         --data-type SINGLE_SELECT --single-select-options "p0,p1,p2,p3"
gh project field-create NN --owner algoSiliguri --name "Verification" --data-type SINGLE_SELECT --single-select-options "Pending,Passed,Failed"
```

## 4. Link the board to this repo

```bash
gh project link NN --owner algoSiliguri --repo algoSiliguri/TraceKernel
```

## 5. Update `docs/WORK_INDEX.md`

Replace the placeholder `<TBD>` in the Board URL with the project number `NN`:

```diff
- **Board:** https://github.com/users/algoSiliguri/projects/<TBD ...>
+ **Board:** https://github.com/users/algoSiliguri/projects/NN
```

## 6. Update `scripts/_board.sh`

Edit the constants at the top of `scripts/_board.sh`:

```bash
TK_PROJECT_NUMBER="${TK_PROJECT_NUMBER:-NN}"
TK_PROJECT_NODE_ID="<PVT_… project node id from `gh project view NN --owner algoSiliguri --format json | jq .id`>"
TK_STATUS_FIELD_ID="<PVTSSF_… status field id from field-list>"

# And the option IDs for each Status value (from field-list output):
declare -A TK_STATUS_OPTION_ID=(
  ["Inbox"]="..."
  ["Ready"]="..."
  ["In Progress"]="..."
  ["In Review"]="..."
  ["Done"]="..."
)
```

Then verify:

```bash
gh project field-list NN --owner algoSiliguri --format json | \
  jq '.fields[] | select(.name=="Status") | .options'
```

## 7. Smoke test

```bash
# Create a throwaway issue, add it to the board, move it, close it.
gh issue create --repo algoSiliguri/TraceKernel \
  --title "BOARD-SMOKE: delete me" --body "Board wiring test"
# → note the issue number (call it MM)

# Use the board helper to move it
bash -c '. scripts/_board.sh && board_move_issue MM "In Progress" && echo OK'

# Confirm via UI; then close the smoke issue
gh issue close MM
```

If steps 1–7 pass, board automation is live for `scripts/story-start.sh` / `story-done.sh` / `story-close.sh`.

## Recorded IDs (2026-05-19 setup)

```
project_number  : 2
project_node_id : PVT_kwHOBmM-DM4BYNBi
status_field_id : PVTSSF_lAHOBmM-DM4BYNBizhTUfsc
status_options  :
  Inbox        : 1f5b561f
  Ready        : 6cd6d322
  In Progress  : e643cd9d
  In Review    : f01c96b6
  Done         : b6b39b85
```

## Notes

- The board is shared across all stories. Each story-script call moves only its own issue.
- If you delete the project, re-run from step 1.
- For multiple developers: each clone must `export TK_PROJECT_NUMBER=NN` (or set it in `~/.zshrc`) so the board scripts work.

# Project Board Setup (manual, one-time)

Follow these steps once when bootstrapping the GitHub Project. After that, story scripts handle board movement automatically (once `scripts/_board.sh` is wired in PR1+).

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

## 2. Rename default columns

GitHub Projects ships with `Todo / In Progress / Done`. Rename and add via the GitHub UI:

```
Inbox → Ready → In Progress → In Review → Done
```

(There is no `gh` CLI flag for column rename yet — UI only.)

## 3. Add custom fields (UI)

Project settings → Fields → New field:

| Field         | Type           | Options                                |
|---------------|----------------|----------------------------------------|
| Type          | single-select  | Epic, Story, Bug, Spike                |
| Epic          | text           | (free text; put parent issue ref)      |
| Risk          | single-select  | p0, p1, p2, p3                         |
| Verification  | single-select  | Pending, Passed, Failed                |

## 4. Link the board to this repo

Project settings → Repositories → "Add repository" → `algoSiliguri/TraceKernel`.

## 5. Update `docs/WORK_INDEX.md`

Replace the placeholder `<TBD>` in the Board URL with the project number `NN`:

```diff
- **Board:** https://github.com/users/algoSiliguri/projects/<TBD ...>
+ **Board:** https://github.com/users/algoSiliguri/projects/NN
```

## 6. Update `scripts/_board.sh`

Set the project number at the top of the file (or export as env var):

```bash
# scripts/_board.sh
TK_PROJECT_NUMBER="NN"             # ← put your project number here
TK_PROJECT_OWNER="algoSiliguri"
```

## 7. Smoke test

```bash
# Create a throwaway issue, add it to the board, move it, close it.
gh issue create --repo algoSiliguri/TraceKernel \
  --title "BOARD-SMOKE: delete me" --body "Board wiring test"
# → note the issue number (call it MM)

# Use the board helper to move it
TK_PROJECT_NUMBER=NN bash -c '. scripts/_board.sh && board_move_issue MM "In Progress"'

# Confirm via UI; then close the smoke issue
gh issue close MM
```

If steps 1–7 pass, board automation is live for `scripts/story-start.sh` / `story-done.sh` / `story-close.sh`.

## Notes

- The board is shared across all stories. Each story-script call moves only its own issue.
- If you delete the project, re-run from step 1.
- For multiple developers: each clone must `export TK_PROJECT_NUMBER=NN` (or set it in `~/.zshrc`) so the board scripts work.

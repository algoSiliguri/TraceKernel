# TraceKernel Operating Model

How a 1–2 dev team gets work done in this repo without losing track.

## Philosophy

- **One issue, one branch, one PR.**
- GitHub is authoritative for state. Local files are for evidence and offline replay.
- Small slices. Tracer-bullet vertical PRs.
- No drive-by changes. No speculative refactors.

## Issue Types

| Type   | Label        | Title prefix     | Purpose                                          |
|--------|--------------|------------------|--------------------------------------------------|
| Epic   | `type: epic` | `EPIC-NNN: `     | Groups related stories. One paragraph of intent. |
| Story  | `type: story`| `STORY-NNN: `    | One PR worth of work. Has acceptance criteria + verification commands. |
| Bug    | `type: bug`  | `BUG-NNN: `      | Reproducible broken behavior with file:line evidence. |
| Spike  | `type: spike`| `SPIKE-NNN: `    | Time-boxed research producing a concrete artifact. |

Numbers are GitHub issue numbers (no local renumbering).

## Board Layout (GitHub Project)

5 columns — simpler than Agent_OS's 7, because 1–2 devs don't need Dev/Prod verification separation:

```
Inbox → Ready → In Progress → In Review → Done
```

- **Inbox** — fresh issues, not triaged. Definition of Ready not yet met.
- **Ready** — meets Definition of Ready (`docs/DEFINITION_OF_DONE.md`). Picked next.
- **In Progress** — branch cut via `scripts/story-start.sh`. WIP.
- **In Review** — PR opened via `scripts/story-done.sh`. Waiting on CI + human review.
- **Done** — PR merged, story closed via `scripts/story-close.sh`.

## Custom Fields (set up in `docs/PROJECT_BOARD_SETUP.md`)

| Field         | Type           | Values                                |
|---------------|----------------|---------------------------------------|
| Type          | single-select  | Epic, Story, Bug, Spike               |
| Epic          | text           | Parent epic issue number (e.g. `#1`)  |
| Risk          | single-select  | p0, p1, p2, p3                        |
| Verification  | single-select  | Pending, Passed, Failed               |

## Labels

| Label            | Meaning                                       |
|------------------|-----------------------------------------------|
| `type: epic/story/bug/spike` | Issue type (matches templates).   |
| `risk: p0`       | Critical — drop everything.                   |
| `risk: p1`       | High — needs to ship in current epic.         |
| `risk: p2`       | Normal default.                               |
| `risk: p3`       | Low — pick up when ahead.                     |
| `blocked`        | Cannot progress; reason in the issue thread.  |
| `design-amendment` | PR modifies `docs/V2_DESIGN.md`; needs extra eyes. |

## Risk Levels

- **p0** — production breakage / data loss / security. Pause other work.
- **p1** — known regression or required for current epic exit.
- **p2** — normal. Plan-and-ship.
- **p3** — nice to have. Time-permitting.

## Workflow Checklist (idea → done)

1. Idea hits Inbox (issue created from template, fields filled).
2. Triage: confirm risk, link to epic, set verification commands.
3. Move to Ready when Definition of Ready is satisfied.
4. `scripts/story-start.sh <issue>` — branch cut, board → In Progress.
5. Implement. Run tests locally.
6. Commit on story branch.
7. `scripts/story-done.sh` — push, open PR, board → In Review.
8. CI runs. Human reviews. Address comments.
9. Squash-merge once CI green + 1 approval.
10. `scripts/story-close.sh <issue>` — board → Done, return to main.

## Environment Discipline

- **Main is protected** (planned for after PR5 ships branch protection guidance). No direct pushes.
- **Story branches** are throwaway. Named `story/<issue-number>-<slug>`.
- **Dev verification** runs locally (your machine, fast).
- **Prod / merge verification** runs in GitHub Actions (CI is the authoritative check).
- No "I tested it locally and it works" — the PR description must show command output, or CI must show it.

## When in doubt

Read `AGENTS.md`. If still in doubt, ask in the issue thread. Do not assume.

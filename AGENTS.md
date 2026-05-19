# TraceKernel Agent Protocol

## Mission

TraceKernel is a local trace kernel for AI coding work. It records and enforces:

```
Epic → Story → Plan → Execution → Verification → Review → PR
```

Work is issue-driven, test-backed, small. The goal is stability, correctness, and a merge-time gate that distinguishes "AI made changes" from "AI made approved changes that pass verification".

## Source of Truth

Priority order — if these disagree, the higher wins:

1. GitHub Issues + Project board — https://github.com/algoSiliguri/TraceKernel/issues
2. Pull requests
3. `docs/WORK_INDEX.md` — optional handoff context, not authoritative
4. `AGENTS.md` (this file) — protocol
5. `docs/V2_DESIGN.md` — frozen design from 2026-05-19; reference for shape, not commands
6. Chat history is never authoritative

## Core Rule

**One GitHub issue per session. No issue = no code.**

---

## Start Protocol

1. Read `AGENTS.md` (this file).
2. Read `docs/WORK_INDEX.md`.
3. Run `git status --short`.
4. If `gh` CLI is available: `gh issue list --repo algoSiliguri/TraceKernel --state open`.
5. Identify the current Ready story.
6. If `docs/PROJECT_BOARD_SETUP.md` has not been followed yet, follow it first (one-time).
7. Run `scripts/story-start.sh <issue-number>`.

## Work Protocol

1. Make only changes scoped to the issue.
2. Respect the issue's "Files Forbidden To Touch" list.
3. No drive-by cleanup or unrelated lint fixes.
4. No refactoring without a characterization test in place first.
5. Run tests after every meaningful change.
6. Record every command run and its result in the PR description or commit body.

## Stop Protocol

1. Commit all changes on the story branch.
2. Run `scripts/story-done.sh` — runs tests (when PR1 lands them), pushes branch, creates PR.
3. After PR is merged: run `scripts/story-close.sh <issue-number>` — returns to main, cleans branch.
4. State the exact next action. Stop.

## Safety Rules

- One issue. One branch. One PR.
- No source changes without an issue.
- No success claim without actual command output.
- No broad rewrites.
- Never push to `main` directly once branch protection is on (planned for after PR5).
- If unexpected changes appear in the working tree: stop, report, do not commit.

---

## Current Active Work

Active epic: **(none yet)** — create EPIC-001: TraceKernel MVP via `.github/ISSUE_TEMPLATE/epic.md`.

Current story: **(none yet)** — create STORY-001: PR1 — Repo skeleton + CI scaffolding via `.github/ISSUE_TEMPLATE/story.md`.

Default next action:
```bash
gh issue create --repo algoSiliguri/TraceKernel \
  --template epic.md --title "EPIC-001: TraceKernel MVP"
gh issue create --repo algoSiliguri/TraceKernel \
  --template story.md --title "STORY-001: PR1 — Repo skeleton + CI scaffolding"
scripts/story-start.sh <story-number>
```

Then implement per `docs/V2_DESIGN.md` §14 "What To Build First — PR 1".

---

## Roadmap (frozen 2026-05-19 — see `docs/V2_DESIGN.md` §14)

| PR  | Title                                          | Story         |
|-----|------------------------------------------------|---------------|
| PR0 | Session-resume scaffolding                     | done (no issue) |
| PR1 | Repo skeleton + CI scaffolding                 | STORY-001     |
| PR2 | Schemas + `tk init` / `tk uninstall`           | STORY-002     |
| PR3 | State machine + `tk story start` + `tk status` | STORY-003     |
| PR4 | `tk plan` / `tk verify` / `tk review` + `tk validate` | STORY-004 |
| PR5 | scope-check + GitHub Actions `trace-gate.yml`  | STORY-005     |

Pi extension lands at PR 6+ once the CLI kernel is proven.

---

## Key Docs

| Doc                                | Purpose                                  |
|------------------------------------|------------------------------------------|
| `docs/WORK_INDEX.md`               | Current work checkpoint                  |
| `docs/OPERATING_MODEL.md`          | Issue types, board layout, labels        |
| `docs/DEFINITION_OF_DONE.md`       | Ready / Done checklists                  |
| `docs/PROJECT_BOARD_SETUP.md`      | Manual gh-cli steps to create the board  |
| `docs/V2_DESIGN.md`                | Frozen v2 architecture design            |

## Conflict resolution

If `CLAUDE.md` and `AGENTS.md` conflict, `AGENTS.md` wins.
If `docs/V2_DESIGN.md` and a GitHub issue conflict on a specific story, the issue wins (design is reference-only; the issue is the contract).

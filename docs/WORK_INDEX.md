# TraceKernel Work Index

> GitHub Issues + Project board are authoritative. This file is optional handoff context, updated by hand when useful to a fresh session.

**Board:** https://github.com/users/algoSiliguri/projects/2
**Issues:** https://github.com/algoSiliguri/TraceKernel/issues

---

## Active Epic

*(none yet)* — first epic is **EPIC-001: TraceKernel MVP**. Create via:

```bash
gh issue create --repo algoSiliguri/TraceKernel \
  --template epic.md --title "EPIC-001: TraceKernel MVP"
```

## Current Story

*(none yet)* — first story is **STORY-001: PR1 — Repo skeleton + CI scaffolding**. Create after EPIC-001:

```bash
gh issue create --repo algoSiliguri/TraceKernel \
  --template story.md --title "STORY-001: PR1 — Repo skeleton + CI scaffolding"
```

## Next Action

1. Read `AGENTS.md`.
2. Read `docs/V2_DESIGN.md` §14 "What To Build First" (the 5-PR roadmap).
3. Create EPIC-001 (template above).
4. Create STORY-001 (template above). Body should mirror `docs/V2_DESIGN.md` §14 → PR 1.
5. `scripts/story-start.sh <story-number>` and implement PR1 per the design.

   (The GitHub Project board exists and is wired into `scripts/_board.sh`.
   See `docs/PROJECT_BOARD_SETUP.md` for how it was set up — re-run only if
   you ever delete and recreate the project.)

## Last Checkpoint

- **Date:** 2026-05-19
- **Commit:** PR0 — session-resume scaffolding (this commit)
- **Status:** Repo scaffolded from Agent_OS resume pattern. No `src/` yet. Design frozen in `docs/V2_DESIGN.md`.
- **Tests:** none yet (PR1 introduces them).
- **CI:** stub workflow only (`.github/workflows/stub-ci.yml`).

## Roadmap (mirror of AGENTS.md)

| PR  | Title                                          | Story         | Status |
|-----|------------------------------------------------|---------------|--------|
| PR0 | Session-resume scaffolding                     | (no issue)    | ✅ done |
| PR1 | Repo skeleton + CI scaffolding                 | STORY-001     | ⬜ next |
| PR2 | Schemas + `tk init` / `tk uninstall`           | STORY-002     | ⬜ queued |
| PR3 | State machine + `tk story start` + `tk status` | STORY-003     | ⬜ queued |
| PR4 | `tk plan` / `tk verify` / `tk review` + `tk validate` | STORY-004 | ⬜ queued |
| PR5 | scope-check + GitHub Actions `trace-gate.yml`  | STORY-005     | ⬜ queued |

## Notes

- This file is **handoff context**, not state. Edit it manually when crossing a checkpoint that's not obvious from the board.
- If this file disagrees with GitHub Issues or the board, **trust the board**.

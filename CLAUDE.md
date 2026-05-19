# Claude Code Instructions for TraceKernel

**All work protocol is in `AGENTS.md`. Read that first.**

Read order:
1. `AGENTS.md` — canonical work protocol, safety rules, current active work
2. `docs/WORK_INDEX.md` — current story / next action
3. The current GitHub issue (use `gh issue view <N>`)

If `CLAUDE.md` and `AGENTS.md` conflict, `AGENTS.md` wins.

Resume prompt (paste into a fresh session):

> Use AGENTS.md. Continue the next Ready issue from
> https://github.com/algoSiliguri/TraceKernel/issues.

## Design reference

`docs/V2_DESIGN.md` is the frozen v2 design produced 2026-05-19. Treat it as authoritative on **shape** (commands, artifacts, workflows, non-goals). Do not modify it without a SPIKE issue and an explicit "design amendment" PR.

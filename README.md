# TraceKernel

**Local trace kernel for AI coding work.** Turns GitHub epics and stories into traceable plans, verified execution, and merge-ready evidence.

> Status: **v0.0.0 — PR0 scaffolding.** No source yet. PR1 (skeleton + CI) is next.
> Design frozen: see [`docs/V2_DESIGN.md`](docs/V2_DESIGN.md).

---

## What it is

A small Pi-extension + CLI that sits between your AI coding agent and your git workflow:

```
Epic → Story → Plan → Execution → Verification → Review → PR → CI gate → merge
```

Every AI-driven change is recorded as an append-only event log plus four schema-validated artifacts (plan, execution, verification, review). GitHub Actions blocks merge when the trace is missing, invalid, or scope-breaches the approved plan.

## What it is not

- not an agent framework
- not a memory engine (use GitHub Issues + PRs)
- not a skills platform (use `addyosmani/agent-skills` or `.claude/commands`)
- not a code-graph tool (use Graphify)
- not a project tracker (GitHub Issues is)
- not a dashboard product

## Quickstart (post-PR1, not yet)

```bash
npm i -g tracekernel
cd my-repo
tk init
gh issue create --template story.md
tk story start <issue-id>
tk plan       # edit, then `tk plan approve`
tk run        # via Pi or by hand
tk verify
tk review approve "lgtm"
gh pr create  # CI's trace-gate blocks merge without valid trace
```

## How to contribute

Read [`AGENTS.md`](AGENTS.md) first. Then [`docs/WORK_INDEX.md`](docs/WORK_INDEX.md) for the current Ready story. One issue, one branch, one PR.

## Roadmap

See [`AGENTS.md`](AGENTS.md) and [`docs/V2_DESIGN.md`](docs/V2_DESIGN.md) §14. The first five PRs are scoped and stack-ordered.

## License

MIT.

# Contributing to TraceKernel

## Read first

1. [`AGENTS.md`](AGENTS.md) — work protocol, safety rules
2. [`docs/WORK_INDEX.md`](docs/WORK_INDEX.md) — current Ready story
3. [`docs/DEFINITION_OF_DONE.md`](docs/DEFINITION_OF_DONE.md) — Ready / Done checklists
4. [`docs/OPERATING_MODEL.md`](docs/OPERATING_MODEL.md) — board, labels, issue types
5. [`docs/V2_DESIGN.md`](docs/V2_DESIGN.md) — frozen architecture (reference only)

## Setup

PR0 ships no source. There is nothing to `npm install`. PR1 adds `package.json` and tooling.

For PR0, all you need is:

- `git`
- `gh` CLI authenticated (`gh auth status`)
- `bash` 4+ (for scripts)

## How to land a story

1. Pick the next Ready issue (or create one from `.github/ISSUE_TEMPLATE/`).
2. Confirm it meets the Definition of Ready.
3. Run `scripts/story-start.sh <issue>`.
4. Implement. Commit on the story branch.
5. Run `scripts/story-done.sh`.
6. Wait for CI + review.
7. After merge: `scripts/story-close.sh <issue>`.
8. State the next action in the issue thread or `docs/WORK_INDEX.md` if useful.

## What not to do

- Don't push to `main` (will be enforced via branch protection after PR5).
- Don't bundle unrelated changes into one PR.
- Don't refactor god-node code without a characterization test in the same PR.
- Don't modify `docs/V2_DESIGN.md` without a SPIKE issue and a `design-amendment` label on the PR.
- Don't add memory / skills / graph / dashboard code (see `docs/V2_DESIGN.md` §15 Non-Goals).

## Questions

Open a SPIKE issue (`.github/ISSUE_TEMPLATE/spike.md`) and time-box the answer.

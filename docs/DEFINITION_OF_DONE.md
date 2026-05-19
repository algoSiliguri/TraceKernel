# Definition of Ready / Done

Mandatory checklists. Read before `scripts/story-start.sh` and before opening a PR.

---

## Definition of Ready (before `scripts/story-start.sh`)

A story may move from **Inbox → Ready** only when ALL of these are true:

- [ ] Problem statement is one clear paragraph
- [ ] Desired behavior is specific enough to write a test against
- [ ] Acceptance criteria are listed as checkboxes (AC1, AC2, ...)
- [ ] Files likely to be touched are listed
- [ ] Files forbidden to touch are listed (if any)
- [ ] Risk level is set (p0 / p1 / p2 / p3)
- [ ] Verification commands are listed (the shell commands CI / human will run)
- [ ] Rollback plan is one sentence
- [ ] Visibility / install impact noted (yes/no + 1-line description)
- [ ] Linked to a parent epic (or marked as standalone)

If any of these is missing, the story stays in Inbox until it's filled in. **Do not start a story that is not Ready.**

---

## Definition of Done (before merging the PR)

A PR may merge only when ALL of these are true:

### Code
- [ ] All acceptance criteria met
- [ ] No drive-by changes outside the issue's scoped files
- [ ] No refactor of god-node code without a characterization test first
- [ ] Code follows project lint rules (biome / eslint, once PR1 lands them)

### Issue linkage
- [ ] PR body contains `Closes #<issue>` (auto-closes on merge)
- [ ] PR title matches the story title (or close enough)

### Tests
- [ ] Tests added or updated to cover the desired behavior
- [ ] All tests passing locally
- [ ] All tests passing in CI

### Verification
- [ ] Verification commands listed on the issue all run green
- [ ] PR description shows verification output (or links to a CI run that does)
- [ ] When PR5 lands: `trace-gate.yml` is green

### Documentation
- [ ] `CHANGELOG.md` updated under `## [Unreleased]`
- [ ] If the change affects user-facing behavior: `README.md` or relevant doc updated
- [ ] If the change is a design amendment: PR has `design-amendment` label and `docs/V2_DESIGN.md` updated

### Review
- [ ] At least 1 approving human review
- [ ] All open review threads resolved

### Rollback
- [ ] Rollback plan from the issue is still valid (revert PR is the default fallback)

---

## God nodes (placeholder)

Once `src/` exists (PR1+), this section will list high-fan-out functions/classes that require a characterization test in the same PR before any modification. Currently empty.

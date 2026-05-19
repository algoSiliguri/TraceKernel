# TraceKernel — v2 Design Report

> **Frozen 2026-05-19.** Authoritative for design decisions through PR5.
> Update only via an explicit "design amendment" PR that closes a SPIKE issue.
> Salvage source: `Agent_OS` audit (prior session).

---

# 1. Name and Positioning

`Agent_Kernel` collides with prior art (`oguzbilgic/agent-kernel`, others). Dropped.

Candidates evaluated:

| Name | Verdict |
|---|---|
| **TraceKernel** | ✅ pick. Repo name + remote already match. Says product job. GitHub-unique. Communicates "kernel of traceability". |
| AgentTrace | Decent. Reads like a logging product. |
| DevTrace | Too narrow-sounding (debugger vibe). |
| ProofKernel | Strong promise but feels academic. |
| PlanTrace | Loses "kernel" — sounds like a CLI utility. |

**Choice: TraceKernel.** CLI binary: **`tk`**.

```text
One-line positioning:
  TraceKernel is a local governance layer for AI coding work: it turns
  GitHub epics and stories into traceable plans, verified execution, and
  merge-ready evidence.

Tagline:
  Prove what the agent did. Block what it shouldn't.

Who it is for:
  - Solo and 1–2-dev teams using AI coding agents (Pi, Claude Code, etc.)
  - Teams that ship to a protected `main`
  - Teams that want PR review on AI-generated diffs to be evidence-backed,
    not vibes-backed.

What it is not:
  - an agent framework
  - a memory engine
  - a skills platform
  - a code-graph tool
  - a project tracker (GitHub Issues is)
  - a dashboard product
```

---

# 2. Product Thesis

```text
The product is not:
  - a replacement for GitHub Issues / Projects / PRs
  - a generic AI agent framework
  - a memory or knowledge store
  - a workflow engine
  - a governance/compliance authority

The product is:
  - a thin local trace layer that records and gates AI coding work
    against an approved plan, then emits CI-checkable evidence.

The painful problem:
  Solo devs using AI agents lose track of what was done, lose dev/prod
  discipline, can't tell whether a story is actually finished, and have
  no merge-time gate that distinguishes "AI made changes" from
  "AI made approved changes that pass verification".

The core promise:
  Every PR shipped through TraceKernel carries an append-only event log
  and four schema-validated artifacts (story, plan, verification, review)
  that prove: which story, what plan was approved, what files were in
  scope, what changed, which verification commands ran, who approved.

The proof artifact:
  .tk/stories/<id>/{story,plan,verification,review}.yaml + events.jsonl

The reason it deserves to exist:
  GitHub Issues/PRs/Actions cover planning + review surface. Pi/Claude
  cover execution. Nothing local sits between them recording and gating
  what the agent actually did against what was approved. That seam is
  the product.
```

---

# 3. Ideal Developer Workflow

```text
Step 1 — Create epic
  Dev:      gh issue create --label epic --title "EPIC-N: ..."
  Artifact: GitHub issue (label=epic)
  Success:  epic in GitHub Project board, column=Inbox

Step 2 — Create story
  Dev:      gh issue create --label story --milestone "EPIC-N" \
              --title "STORY-NNN: ..." \
              --body "Acceptance:... Verification:..."
  Artifact: GitHub issue (label=story, linked to epic)
  Success:  story in Ready column.

Step 3 — Start story branch
  Dev:      tk story start <issue-id>
  Artifact:
    - branch `story/<id>-<slug>` cut from `main`
    - .tk/stories/<id>/story.yaml committed (mirror of issue acceptance)
    - .tk/runtime/current-story  (gitignored pointer)
    - events.jsonl: STORY_STARTED
  Blocks:
    - branch dirty / issue not labeled `story` / existing active story
  Success:  `tk status` shows story=<id> state=PLANNING

Step 4 — Plan
  Dev:      tk plan         (opens .tk/stories/<id>/plan.yaml in $EDITOR)
            tk plan approve (or: agent /plan in Pi)
  Agent:    optional — drafts plan.yaml from story.yaml acceptance
  Artifact:
    - plan.yaml (PlanArtifact schema, AJV-validated)
    - events.jsonl: PLAN_CREATED, PLAN_APPROVED
  Blocks:
    - schema invalid
    - scope.files matches `forbidden_globs` from project.yaml
  Success:  state = APPROVED, ready to /run

Step 5 — Run (agent produces trace)
  Dev:      tk run     (or: /run in Pi)
  Agent:    executes plan steps; every tool_call passes through tier policy
  Artifact:
    - execution.yaml (ExecutionRecord)
    - events.jsonl: STATE_TRANSITION→EXECUTING, STEP_STARTED,
                    TOOL_CALL_RECORDED, FILE_CHANGED,
                    optionally SCOPE_BREACH, STEP_COMPLETED
  Blocks:
    - no PLAN_APPROVED event
    - write/edit/bash with no active story (HARD block, not escalate)
    - filesChanged ⊄ plan.scope.files → SCOPE_BREACH; user must extend
      scope explicitly to continue
  Success:  state = VERIFYING

Step 6 — Verify locally
  Dev:      tk verify  (or: /verify in Pi)
  Agent:    runs plan.steps[].verification[] shell commands
  Artifact:
    - verification.yaml (commands[], result ∈ {pass,fail}, evidence refs)
    - events.jsonl: VERIFY_STARTED, VERIFY_PASSED | VERIFY_FAILED
  Blocks:
    - no execution.yaml
    - any verification command exit ≠ 0 → result=fail
  Success:  result=pass, state = AWAITING_REVIEW

Step 7 — Open PR
  Dev:      tk pr     (wraps `gh pr create`)
  Artifact:
    - PR opened with story link, plan summary, verification result,
      "Trace: yes" footer with .tk/stories/<id> path
    - events.jsonl: PR_LINKED { pr_url }
  Blocks:   verification.result ≠ pass
  Success:  PR exists, CI starts.

Step 8 — CI validates trace + tests
  CI:       .github/workflows/trace-gate.yml
              - tk validate (schema + invariants on .tk/stories/<id>/**)
              - tk scope-check (git diff files vs plan.scope.files)
              - npm test / typecheck / lint
              - require verification.yaml present + result=pass
  Blocks:   merge button until all required checks pass.
  Success:  green checks visible on PR.

Step 9 — Human review
  Reviewer: reads PR diff + .tk/stories/<id>/verification.yaml
  Dev:      tk review approve "<notes>"  (locally) — OR review on GitHub
  Artifact:
    - review.yaml { reviewer, decision, at, notes }
    - events.jsonl: REVIEW_APPROVED | REVIEW_REQUESTED_CHANGES
  Blocks:   GitHub branch protection requires 1 approving review.
  Success:  PR approvable.

Step 10 — Merge to protected main
  Dev:      "Squash and merge" on GitHub
  CI:       branch protection enforces required status checks +
            1 approving review + linear history + no force push
  Success:  story closed via "Fixes #N" in PR body.

Step 11 — Release / update if needed
  Dev:      `tk publish` for tagged releases (semver bump + npm publish +
            GitHub release).
```

---

# 4. Minimal Commands

7 commands. CLI binary `tk` + Pi slash commands mirror them 1:1.

```text
Command: tk init
  Purpose: bootstrap .tk/ in a repo; write project.yaml + .gitignore entries
  Output:  .tk/project.yaml, .tk/runtime/ (gitignored)
  Can block: existing .tk/ without --force
  MVP: yes

Command: tk story start <issue-id>
  Purpose: cut branch, mirror GitHub story to story.yaml, mark active
  Output:  .tk/stories/<id>/story.yaml, .tk/runtime/current-story, branch
  Events:  STORY_STARTED
  Can block: dirty branch, issue not labeled `story`, active story exists
  MVP: yes

Command: tk plan [approve|reject]
  Purpose: edit plan.yaml; validate; approve
  Output:  plan.yaml (PlanArtifact)
  Events:  PLAN_CREATED, PLAN_APPROVED, PLAN_REJECTED
  Can block: schema invalid; scope hits forbidden_globs; state ≠ PLANNING
  MVP: yes

Command: tk run
  Purpose: drive plan execution; record events; enforce scope
  Output:  execution.yaml, events.jsonl entries
  Can block: no PLAN_APPROVED, scope breach without override
  MVP: yes (initial impl can be human-driven; kernel records via Pi hook)

Command: tk verify
  Purpose: run plan.steps[].verification[]; record result
  Output:  verification.yaml
  Events:  VERIFY_STARTED, VERIFY_PASSED | VERIFY_FAILED
  Can block: no execution.yaml; state ≠ VERIFYING
  MVP: yes

Command: tk review approve|reject [notes]
  Purpose: record human approval boundary
  Output:  review.yaml
  Events:  REVIEW_APPROVED | REVIEW_REQUESTED_CHANGES
  Can block: verification.result ≠ pass
  MVP: yes

Command: tk status
  Purpose: show current story, state, last event, scope summary
  Can block: never
  MVP: yes

Deferred (post-MVP):
  tk pr             — `gh pr create` wrapper writing PR body with trace
  tk validate       — schema + invariants (used by CI; also local)
  tk scope-check    — git diff vs plan.scope.files (used by CI; also local)
  tk update         — `npm i -g tracekernel@latest`; migrate .tk/
  tk uninstall      — remove .tk/ with confirm; preserve story.yaml history
  tk publish        — release flow (only run by maintainer of tk itself)

Pi slash commands (mirror): /story /plan /run /verify /review /status
```

---

# 5. Minimal Artifacts

```text
<repo-root>/
  .tk/
    project.yaml                     # project config (committed)
    stories/
      <issue-id>/
        story.yaml                   # mirror of GitHub story (committed)
        plan.yaml                    # PlanArtifact (committed)
        execution.yaml               # ExecutionRecord (committed)
        verification.yaml            # VerificationRecord (committed)
        review.yaml                  # ReviewRecord (committed)
        events.jsonl                 # append-only trace (committed)
    runtime/                         # GITIGNORED
      current-story                  # contains issue-id
      raw/                           # raw verification stdout/stderr blobs
        <event-id>.log
      cache/
        gh-issue-<id>.json
  .gitignore                          # tk init adds: .tk/runtime/

Boundary rule:
  committed   → everything under .tk/stories/<id>/ except runtime/
  gitignored  → everything under .tk/runtime/
```

`events.jsonl` is **committed**. It is the proof artifact, small (text), and lets PR review and CI replay-fsck be meaningful.

Drop from old Agent_OS: GrillRecord, DiagnosisRecord, EvaluationRecord, KnowledgeCaptureRecord, MemoryCandidate, QuickTaskRecord. Those are prompt outputs, not lifecycle evidence.

---

# 6. Epic and Story Model

GitHub is authoritative. Local mirror exists only for PR-time evidence and offline replay.

```text
Epic     = GitHub issue with label=epic
Story    = GitHub issue with label=story, linked to epic via parent-issue
           field (preferred) or milestone
Task     = checklist item in story issue body  (no TK record per task)
PR       = implementation evidence; "Fixes #<story-id>" closes story
Status   = GitHub Project board column (Inbox/Ready/In Progress/In Review/Done)
```

Decisions:

```text
Epics live only in GitHub Issues?           YES — no local epic.yaml
Stories mirrored locally?                   YES — story.yaml snapshot
                                            (read-only, refreshed by
                                            `tk story sync`)
Story IDs are GitHub issue numbers?         YES — directory name = issue
                                            number. No local renumbering.
                                            Cross-repo stories not supported
                                            in MVP.
Multi-dev support?                          Two stories cannot share a
                                            branch; .tk/runtime/current-story
                                            is per-clone. .tk/stories/<id>/
                                            is shared via git; conflicts
                                            are normal git conflicts.
```

Schema sketches (JSON Schema enforced via AJV; YAML on disk):

```yaml
# story.yaml (mirror, not authoritative)
$schema: tracekernel/story.schema.json
story_id: 142
github:
  repo: algoSiliguri/example
  issue_url: https://github.com/algoSiliguri/example/issues/142
  epic_issue: 78
  milestone: EPIC-004
title: Add email_verified column to users
status: in_progress
acceptance_criteria:
  - id: AC1
    text: column exists nullable boolean default false
verification_intent:
  - npm test -- migrations
synced_at: 2026-05-19T10:00:00Z
```

```yaml
# plan.yaml
$schema: tracekernel/plan.schema.json
plan_id: 5d4e7c…
story_id: 142
created_at: 2026-05-19T10:05:00Z
approved_at: 2026-05-19T10:08:00Z
scope:
  files:
    - migrations/0042_email_verified.sql
    - tests/migrations/0042.test.ts
  forbidden_overrides: []
steps:
  - id: s-1
    intent: write migration
    commands:
      - { command: 'edit migrations/0042_email_verified.sql', approval_tier: 2 }
    expected_files:
      - { path: migrations/0042_email_verified.sql, operation: create }
    verification:
      - { command: 'sqlfluff lint migrations/0042_email_verified.sql', expected_signal: exit_zero }
```

```yaml
# verification.yaml
$schema: tracekernel/verification.schema.json
story_id: 142
ran_at: 2026-05-19T10:30:00Z
commands:
  - command: sqlfluff lint migrations/0042_email_verified.sql
    exit_code: 0
    summary: 0 violations
    raw_output_ref: .tk/runtime/raw/evt-7b2a.log
result: pass
next_action: null
```

```yaml
# review.yaml
$schema: tracekernel/review.schema.json
story_id: 142
reviewer: koustav
decision: approve
at: 2026-05-19T11:00:00Z
notes: lgtm, scope clean
pr_url: https://github.com/algoSiliguri/example/pull/207
```

```yaml
# project.yaml
$schema: tracekernel/project.schema.json
project_id: example
tk_version: '^0.2'
github:
  repo: algoSiliguri/example
forbidden_globs:
  - .env*
  - secrets/**
  - .github/workflows/**
ci_required_checks: [trace-gate, test, typecheck]
```

---

# 7. Local Dev vs Production Checks

## Local dev checks (fast)

```text
Check: schema-validate
  Runs: local (tk validate)
  Blocks PR? indirectly (CI re-runs)

Check: forbidden-glob
  Runs: local + CI
  Blocks PR? yes

Check: scope-check (local diff form)
  Runs: local on `tk run` completion
  Blocks PR? no (emits SCOPE_BREACH event; CI version is the gate)

Check: events-replay
  Runs: local opt-in (tk validate --replay)
  Blocks PR? no

Check: lint/typecheck changed files
  Runs: local (project's own; not TK concern)
```

## Production / PR checks (GitHub Actions, required for merge)

```text
Check: trace-gate                             [BLOCKS PR]
  - tk validate .tk/stories/$STORY_ID
  - assert .tk/stories/$STORY_ID/{story,plan,execution,verification}.yaml exist
  - assert verification.yaml result == 'pass'
  - tk scope-check --against-git-diff origin/main..HEAD
  - tk events-replay (re-derive artifacts; diff with on-disk; fail on drift)

Check: project-tests                          [BLOCKS PR]
Check: project-typecheck                      [BLOCKS PR]
Check: project-lint                           [non-blocking advisory]

Check: release-smoke (on tag push)            [BLOCKS RELEASE]
  - npm pack; install in tmp dir; tk init; tk uninstall; assert idempotent
```

## Branch protection settings for `main`

```text
Require a pull request before merging:          ON
  Require approvals: 1
  Dismiss stale approvals on new commits:       ON
Require status checks to pass before merging:   ON
  Required checks: trace-gate, project-tests, project-typecheck
  Require branches to be up to date:            ON
Require linear history:                         ON
Require conversation resolution:                ON
Do not allow bypassing:                          ON
Allow force pushes:                              OFF
Allow deletions:                                 OFF
```

---

# 8. Traceability Contract

`events.jsonl` is **committed**, source of truth. All other YAML files are derivable.

```text
STORY_STARTED       ts, event_id, story_id, github_issue, branch, started_by
STORY_SYNCED        ts, event_id, story_id, acceptance_count
PLAN_CREATED        ts, event_id, story_id, plan_id, scope_files_count, step_count
PLAN_APPROVED       ts, event_id, plan_id, approved_by, scope_hash
PLAN_REJECTED       ts, event_id, plan_id, reason
STATE_TRANSITION    ts, event_id, story_id, from, to, triggered_by
TOOL_CALL_RECORDED  ts, event_id, story_id, tool_name, input_hash, tier,
                    decision: pass|ask|block|escalated, approved_by?
FILE_CHANGED        ts, event_id, story_id, step_id, path, operation,
                    content_hash_after, in_scope: bool
SCOPE_BREACH        ts, event_id, story_id, step_id, paths[],
                    remedy: 'extend'|'rollback'|'pending'
STEP_STARTED / STEP_COMPLETED / STEP_FAILED
                    ts, event_id, story_id, step_id, [reason for failed]
VERIFY_STARTED      ts, event_id, story_id
VERIFY_PASSED       ts, event_id, story_id, command_count
VERIFY_FAILED       ts, event_id, story_id, first_failed_command, summary
REVIEW_APPROVED / REVIEW_REQUESTED_CHANGES / REVIEW_REJECTED
                    ts, event_id, story_id, reviewer, notes_hash
PR_LINKED           ts, event_id, story_id, pr_url, head_sha
```

Append-only invariant: tk emits via atomic append + write-lock. CI re-derives plan/execution/verification YAML from events.jsonl; fail if drift.

---

# 9. Memory Decision

```text
What memory is required for MVP?
  - Planning memory          → GitHub Issues + Project
  - Implementation memory    → PRs, commits, branches, .tk/stories/<id>/
  - Agent execution memory   → .tk/stories/<id>/events.jsonl
  - Verification memory      → verification.yaml + .tk/runtime/raw/*.log

What memory can GitHub provide?
  - Issue history, labels, comments
  - PR review threads, statuses
  - Project board state, charts
  - Releases, tags, CHANGELOG

What memory should events.jsonl provide?
  - "What did the agent do for this story?"

What memory should be deferred?
  - Cross-story semantic memory
  - "What did we learn last quarter..."
  - Long-term AI knowledge graph
  → Optional MemoryProvider adapter post-MVP.

Knowledge brain in core?                NO
Memory as adapter?                      YES (post-MVP; spec only)
Adapter must NEVER decide:
  - story completion / verification result / phase transition / scope legality
```

**MVP rule: zero memory code in core. No knowledge-brain dep. No vector DB.**

---

# 10. Skills Decision

```text
Vendor/copy skills?                        NO
Reference them?                            YES (docs/SKILLS.md recommended companion)
Allow importing them?                      YES — Pi/Claude can load them from
                                             .claude/commands or skills/,
                                             external to .tk/
Skills outside core?                       YES — never in src/
Skills change state?                       NEVER. State gated by tk lifecycle
                                             commands only.
Skills produce kernel-validated artifacts? YES — if a skill emits a plan.yaml,
                                             the kernel schema-validates and
                                             gates it. No special trust.

Boundary statement:
  Skills tell the agent how to work.
  TraceKernel records what actually happened, against an approved plan.
  Skills do not run TraceKernel commands or decide story state.
```

MVP: ship zero bundled skills. `docs/SKILLS.md` links to `addyosmani/agent-skills`.

---

# 11. Install / Update / Uninstall

```text
Install:                npm i -g tracekernel
                        Requires: node >= 20, gh CLI on PATH (warn-only),
                                  git.

tk init                 Creates:
                          .tk/project.yaml
                          .tk/stories/.gitkeep
                          .tk/.gitignore  (contains "runtime/")
                        Updates:
                          .gitignore  (adds ".tk/runtime/")
                          .github/workflows/trace-gate.yml
                        Idempotent. Prompts unless --yes.

tk update               wraps `npm i -g tracekernel@latest`
                        on success: runs `tk migrate` if project tk_version
                                    < installed
                        Safe rollback: `npm i -g tracekernel@<prev>`

tk migrate              applies versioned migrations
                        Confirm: y/N, shows diff first

tk uninstall            Prompts:
                          - remove .tk/runtime/?                   default y
                          - remove .tk/stories/?                   default N
                                                                   (PR evidence)
                          - remove .tk/project.yaml?               default y
                          - remove .github/workflows/trace-gate.yml? default N
                          - remove .gitignore lines?               default y
                        Safe rollback: prints git checkout hint.

Version mismatch:
  - installed tk minor > project    → warn + suggest `tk migrate`
  - installed tk major > project    → HARD BLOCK, require `tk migrate --major`
  - installed tk < project          → HARD BLOCK, require `tk update`

Avoiding corruption:
  - never edit user source files
  - only touch .tk/**, .gitignore (add lines), .github/workflows/trace-gate.yml
  - atomic writes (write tmp + rename)

Packaging:
  MVP:    npm package (global install)
  Phase 2: Pi extension package alongside (peer dep on tk)
  Phase 3: GitHub template repo "tracekernel-quickstart"
  Phase 4: brew formula
```

---

# 12. Repo Structure

```text
TraceKernel/
  src/
    cli/                        # tk binary entry
      index.ts
      commands/
        init.ts uninstall.ts update.ts migrate.ts
        story.ts plan.ts run.ts verify.ts review.ts status.ts
        validate.ts scope-check.ts
    pi/                         # Pi extension entry
      extension.ts
      commands/
    core/                       # pure logic; no Pi dep, no CLI dep
      state/   task-state-machine.ts task-lifecycle.ts
      events/  event-log.ts event-builders.ts replay.ts
      artifacts/  io.ts envelope.ts
      policy/  decision-flow.ts tool-registry.ts tier-resolver.ts
      runtime/ ensure-runtime.ts paths.ts
      schema/  ajv-wrapper.ts
      checks/  forbidden-glob.ts scope-check.ts events-replay.ts
    schemas/                    # JSON Schemas — source of truth
      project.schema.json
      story.schema.json
      plan.schema.json
      execution.schema.json
      verification.schema.json
      review.schema.json
      event.schema.json
  .github/
    workflows/   trace-gate.yml test.yml typecheck.yml lint.yml release.yml
    ISSUE_TEMPLATE/  epic.md story.md bug.md spike.md
    PULL_REQUEST_TEMPLATE.md
  examples/
  docs/
  tests/
    unit/
    integration/
  package.json tsconfig.json README.md LICENSE
  AGENTS.md CLAUDE.md CONTRIBUTING.md CHANGELOG.md

Dependency direction (lint-enforced):
  cli → core
  pi  → core
  core → (no internal deps)
  core MUST NOT import from cli/, pi/

Must not add:
  - execution/skills/   (don't own skills)
  - constitution.md / .agent-os/contracts/  (no governance ceremony)
  - any "memory" / "brain" / "graph" subdirectory in src/
  - generic workflow-pack loader
  - dashboard / renderer / projection.db code
```

---

# 13. CI and Release Setup

```text
.github/workflows/

trace-gate.yml          (on: pull_request)
  - npx tk validate $STORY_ID
  - npx tk scope-check origin/${{github.base_ref}}..HEAD
  - npx tk events-replay
  Required: yes

test.yml                (on: pull_request, push: main)
  - npm test
  Required: yes (in tk repo and consumer repos via `tk init` scaffolding)

typecheck.yml           (on: pull_request)
  - tsc --noEmit
  Required: yes

lint.yml                (on: pull_request)
  - biome check src tests
  Required: no (advisory)

release.yml             (on: push tags 'v*')
  publish:
    - npm test
    - npm publish --provenance --access public
    - gh release create $TAG --generate-notes
  smoke:
    - install tracekernel@$TAG in tmpdir
    - tk init --yes; assert .tk/ created
    - tk uninstall --yes; assert .tk/runtime removed,
                          .tk/stories preserved

Versioning: SemVer.
  major: breaks .tk/ layout or schema
  minor: new command or non-breaking schema field
  patch: bugfix
  CHANGELOG.md hand-edited per release.

PR template body:
  ## Story
  Closes #<story-id>
  ## Trace
  - Plan: .tk/stories/<id>/plan.yaml
  - Execution: .tk/stories/<id>/execution.yaml
  - Verification: .tk/stories/<id>/verification.yaml (result: pass)
  ## Reviewer notes
```

---

# 14. What To Build First

```text
PR 1: skeleton + license + CI scaffolding
  Title: chore: bootstrap TraceKernel repo
  Goal: a node project that builds, lints, tests, and has a CI workflow
        green on PR.
  Files:
    package.json (name "tracekernel", bin "tk" → dist/cli/index.js,
                  deps: ajv, ajv-formats, yaml, jiti;
                  devDeps: typescript, vitest, biome, @types/node)
    tsconfig.json (target es2022, module nodenext, strict)
    biome.json
    vitest.config.ts
    src/cli/index.ts (prints "tk v0.0.0 — TraceKernel")
    .github/workflows/test.yml, typecheck.yml, lint.yml
    .github/PULL_REQUEST_TEMPLATE.md  (already created by PR0)
    .github/ISSUE_TEMPLATE/*.md       (already created by PR0)
  Acceptance:
    - npm run build/test/lint/typecheck all green locally and in CI
    - `tk --version` prints v0.0.0
  Tests: smoke test that `tk` exits 0 with --help.

PR 2: schemas + tk init/uninstall (CLI only, no Pi yet)
  Title: feat(cli): tk init, tk uninstall, project + artifact schemas
  Files:
    src/schemas/{project,story,plan,execution,verification,review,event}.schema.json
    src/core/runtime/{ensure-runtime,paths}.ts
    src/core/schema/ajv-wrapper.ts
    src/cli/commands/{init,uninstall}.ts
  Acceptance:
    - tk init on empty dir creates .tk/, patches .gitignore
    - tk init twice is idempotent
    - tk uninstall preserves stories by default
  Tests: integration init → uninstall → init again.

PR 3: state machine + tk story start + tk status + events.jsonl
  Title: feat(core): task FSM, story command, event log
  Files:
    src/core/state/{task-state-machine,task-lifecycle}.ts
    src/core/events/{event-log,event-builders}.ts
    src/cli/commands/{story,status}.ts
  Acceptance:
    - tk story start <id> mirrors GitHub issue, emits STORY_STARTED
    - tk status shows id + state + last event
  Tests: state transitions, events.jsonl atomic append.

PR 4: tk plan + tk verify + tk review + schema validation + replay
  Title: feat(core): plan/verify/review commands + tk validate
  Files:
    src/cli/commands/{plan,run,verify,review,validate}.ts
    src/core/events/replay.ts
    src/core/checks/{forbidden-glob,events-replay}.ts
    src/core/artifacts/io.ts
  Acceptance:
    - full lifecycle integration test
  Tests: full-lifecycle.test.ts.

PR 5: scope-check + GitHub Actions trace-gate.yml + branch protection docs
  Title: feat(ci): trace-gate workflow + scope check
  Files:
    src/cli/commands/scope-check.ts
    src/core/checks/scope-check.ts
    templates/trace-gate.yml.template
    docs/{CI.md,WORKFLOW.md,INVARIANTS.md}
    .github/workflows/trace-gate.yml  (dogfood)
  Acceptance:
    - tk scope-check compares git-diff vs plan.scope.files
    - tk init now scaffolds trace-gate.yml in consumer repos
    - TK's own repo gates merges via trace-gate.yml
```

PR 1 sets discipline. PR 5 closes the loop. **Pi integration is PR 6+.**

---

# 15. Hard Non-Goals (60-day window)

```text
NOT building:
  - custom memory brain / knowledge DB
  - vector DB / embedding store
  - codebase graph engine
  - generic agent framework
  - multi-agent orchestration
  - workflow-pack engine (no engineering-core, no diagnose-pack)
  - bundled skill library
  - dashboard SaaS / web UI
  - cloud sync / multi-machine state replication
  - enterprise RBAC / SSO / audit-export
  - prompt template library
  - LLM-call accounting / cost tracking
  - "constitution" / governance contract layer
  - declarative phase pipelines in YAML
  - inter-story dependency graphs
  - in-process LLM execution
  - migration of any old Agent_OS v1 user — clean break
  - Pi-specific features that make the kernel only work under Pi
  - monorepo support with multiple .tk/ directories
```

---

# 16. Final Recommendation

```text
Rename to:                TraceKernel  (binary: tk)
Build as:                 npm package + (later) Pi extension peer.
                          Pure TypeScript. AJV + yaml + jiti.
                          Pi-runtime dependency optional.

First user workflow:      gh issue create (story) →
                          tk story start <id> →
                          tk plan (edit + approve) →
                          tk run (stub for MVP / Pi-driven later) →
                          tk verify →
                          tk review approve →
                          tk pr →
                          CI trace-gate → merge.

First PR:                 PR 1 — repo skeleton + CI scaffolding.
                          No agent code. No Pi code. No state machine.
                          Just: builds, lints, tests, prints version.

Defer:                    Pi extension (PR 6+), memory adapter (post-MVP),
                          skill bridging (post-MVP), workflow packs
                          (maybe never), dashboard adapter (post-MVP).

Delete/avoid:             everything from old Agent_OS marked DELETE in
                          audit (constitution, execution/**, binding/
                          authority, permission manifests, 17-state FSM
                          extras, workflow-pack loader, renderer/health/
                          projection runtime UI, recovery module).

Salvage from old Agent_OS:
  src/ccp/task-state-machine.ts                 (prune to ~8 states)
  src/ccp/commands/shared/task-lifecycle.ts     (keep — prepareTransition)
  src/ccp/commands/shared/step-executor.ts      (keep)
  src/ccp/commands/shared/git-checkpoint.ts     (keep)
  src/ccp/artifacts/envelope.ts, io.ts          (keep)
  src/ccp/policy/{decision-flow,tool-registry,tier-resolver}.ts  (keep)
  src/ccp/ccp-events.ts                         (keep; prune event types)
  src/core/event-log.ts, session-store.ts       (keep — atomic JSONL)
  src/core/runtime-paths.ts, lock.ts            (keep)
  src/core/schema.ts                            (keep — AJV wrapper)
  src/pi/extension.ts (tool_call escalation 70-180) (port later)

Success metric (≤90 days):
  A new developer can:
    1. npm i -g tracekernel
    2. tk init in a sample repo
    3. create a GitHub story issue
    4. tk story start <issue-id>
    5. tk plan, edit, approve
    6. make code changes (manually or via Pi)
    7. tk verify produces verification.yaml with result=pass
    8. tk review approve
    9. open a PR
   10. GitHub Actions trace-gate.yml blocks merge if .tk/ artifacts
       are missing, schema-invalid, or files-changed ⊄ plan.scope.files
   11. once green + 1 reviewer approves → merge to protected main

  All of that, end to end, in under 15 minutes of dev time per story
  on a small change, by a developer who has never seen the tool before.
```

---

## Why this design (key audit findings from Agent_OS v1)

Five sharp lessons drove every cut in this document:

1. **`bindProject` never called from Pi runtime.** Constitution was dead weight (Agent_OS `src/index.ts` exports `bindProject`; only `src/core/doctor.ts:289` and tests reference it).
2. **No SCOPE_BREACH enforcement.** Plans declared `expected_files` but executor never compared against `filesChanged`. Highest-leverage missing invariant; v2 elevates it to a first-class event.
3. **Pack validators ran in `advisory` mode** (Agent_OS `src/pi/pi-session.ts:163`). Failures became `ctx.ui.notify`, not blocks. Theater.
4. **17-state FSM was prompt-chains pretending to be states.** Only EXECUTING vs not is read by tool-policy (Agent_OS `src/pi/extension.ts:75`). Pruning to ~8 states removes 0 behavior.
5. **Three permission-manifest schemas, contract-index, signature, B0/B3/B5/B8/B9/B10 contract blocks** — none influenced a single tool call. Pure markdown. Deleted.

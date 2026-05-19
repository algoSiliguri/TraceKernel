# Changelog

All notable changes follow [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- PR0: session-resume scaffolding (AGENTS.md, CLAUDE.md, docs/, scripts/,
  .github/ISSUE_TEMPLATE, PULL_REQUEST_TEMPLATE, stub CI).
- `docs/V2_DESIGN.md`: frozen v2 design from 2026-05-19.
- Story workflow scripts adapted from Agent_OS (`story-start.sh`,
  `story-done.sh`, `story-close.sh`).
- GitHub Project board #2 ("TraceKernel") created and linked to the repo.
  Status options renamed to Inbox / Ready / In Progress / In Review / Done.
  Custom fields added: Type, Epic, Risk, Verification.
- `scripts/_board.sh` wired with real GraphQL (bash 3.2 portable);
  smoke-tested end to end.

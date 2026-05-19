---
name: Story
about: Single deliverable change linked to an epic; fits in one PR
title: "STORY-XXX: "
labels: "type: story"
---

## Epic
<!-- Link to parent epic: #N -->

## Problem
<!-- One paragraph. What is broken or missing? -->

## Desired Behavior
<!-- Exactly what changes. Specific enough to write a test. -->

## Acceptance Criteria
- [ ] AC1
- [ ] AC2

## Files Likely Touched
<!--
List by name. Example:
- src/cli/commands/init.ts
- tests/integration/init.test.ts
-->

## Files Forbidden To Touch
<!--
List files that must not change in this story.
Example: .github/workflows/** (gate-the-gate)
-->

## Risk
<!-- p0 / p1 / p2 / p3 -->

## Verification Required
<!-- Check all that apply -->
- [ ] Unit test
- [ ] Integration test
- [ ] CI workflow run
- [ ] Manual smoke

## Verification Commands
<!-- Exact shell commands a reviewer or CI will run. -->
```bash
npm test
```

## Rollback Plan
<!-- One sentence: how to undo if needed. Default: revert the PR. -->

## Visible Behavior Changed
<!-- yes / no. If yes, describe what changes. -->

## Install Impact
<!-- none / install / update / uninstall / packaging / docs-only -->

## Notes

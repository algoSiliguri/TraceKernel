<!--
PR title should match the story title (or be close enough that intent is clear).
Use "Closes #<issue>" below — that auto-closes the issue on merge.
-->

## Story
Closes #<!-- issue number -->

## What changed
<!-- 1-3 bullets. Focus on observable behavior, not implementation detail. -->
-
-

## Why
<!-- One paragraph. Link back to the issue's "Problem" section if useful. -->

## Trace
<!-- Once PR2+ lands: links to the trace artifacts for this story. -->
- Plan: `.tk/stories/<id>/plan.yaml`
- Execution: `.tk/stories/<id>/execution.yaml`
- Verification: `.tk/stories/<id>/verification.yaml` (result: pass)

## Verification output
<!-- Paste the shell output of the verification commands listed on the issue,
     OR link to a CI run that ran them. -->

```text
$ <verification command>
<output>
```

## Definition of Done
- [ ] Acceptance criteria met
- [ ] Tests added / updated and passing
- [ ] Typecheck clean
- [ ] `CHANGELOG.md` updated under `## [Unreleased]`
- [ ] No drive-by changes
- [ ] Rollback plan still valid
- [ ] When PR5+ lands: `trace-gate.yml` green

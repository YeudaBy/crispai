## What & why
<!-- What does this change and why? Link the issue / PLAN step. -->
Closes #

## How
<!-- Key implementation notes, trade-offs, anything reviewers should look at first. -->

## Screenshots / recordings
<!-- UI changes: LTR + RTL, light + dark. Delete if not applicable. -->

## Checklist
- [ ] PR title follows Conventional Commits
- [ ] `make check` passes locally
- [ ] Tests added/updated (incl. error & permission paths)
- [ ] API changed → `openapi.json` + clients regenerated (`make gen-clients`)
- [ ] DB changed → migration included, reviewed, backward compatible
- [ ] UI strings in the Hebrew message files (no inline text), works in RTL & dark mode, accessible
- [ ] Docs / ADR / PLAN updated if needed
- [ ] No secrets, PII in logs, or new settings missing from `.env.example`

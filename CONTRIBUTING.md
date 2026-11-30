# Contributing to CrispAI

Thanks for helping! This guide covers the workflow. The detailed rules are in [docs/conventions.md](docs/conventions.md).

## Before you start
1. Read [README.md](README.md), [PLAN.md](PLAN.md) and [AGENTS.md](AGENTS.md).
2. Find or open an issue. For anything bigger than a small fix, agree on the approach in the issue first.
3. For architectural changes, write an ADR ([docs/adr/template.md](docs/adr/template.md)).

## Development loop
```bash
cp .env.example .env
make infra-up && make setup
git switch -c feat/<short-description>
# ...code...
make check
git commit -m "feat(web): add servings scaler to recipe viewer"
git push -u origin feat/<short-description>
```
Then open a PR and fill in the template.

## PR checklist
- Follows [Conventional Commits](https://www.conventionalcommits.org/) (the PR title becomes the squash commit).
- Is small and focused, with tests, and CI is green.
- API changes include the regenerated `openapi.json` and clients.
- UI changes include screenshots (LTR + RTL, light + dark) and are accessible.
- Docs are updated.

## Reporting bugs and requesting features
Use the GitHub issue templates. For **security issues**, do not open an issue; see [SECURITY.md](SECURITY.md).

## Code of conduct
This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md).

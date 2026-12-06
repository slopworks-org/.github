# Engineering standard

What every active Slopworks repository has. To bring a repo up to it, go
through the checklists on a branch, add what is missing, and open a PR.
Archived repos are out of scope.

## 1. Every repository

| # | What | Where |
|---|---|---|
| A1 | License: AGPL-3.0-or-later, never bare `AGPL-3.0` or `-only` | `LICENSE` at the root |
| A2 | Minimal agent instructions: check command and irreducible invariants nothing in code, types, lints, or CI enforces (no restating scripts, file trees, or configs) | `AGENTS.md` (no `CLAUDE.md`) |
| A3 | Definition of done, [copied from below](#3-definition-of-done) | `AGENTS.md` |
| A4 | PR title and AI-attribution check, with the repo's scopes (include `deps` if using Dependabot) | `.github/workflows/pr-title.yml` |
| A5 | One check command, run by CI on PRs to `main`. Per-stack setup in [`stacks/`](stacks) | `.github/workflows/ci.yml` |
| A6 | Dependabot, copied from [`templates/dependabot.yml`](templates/dependabot.yml) | `.github/dependabot.yml` |
| A7 | Third-party actions pinned by SHA with a `# vX.Y.Z` comment (`actions/*`, `github/*` and official setup actions are exempt) | all workflows |
| A8 | Merge settings and ruleset, [see below](#4-merge-settings) | GitHub settings |
| A9 | Everything in English, except translations | whole repo |

A4 calls this repo's reusable workflow: copy the snippet from the top of
[`pr-title.yml`](.github/workflows/pr-title.yml). PR and issue templates come
from this repo automatically; a repo adds its own only for project-specific
fields.

Exceptions:

- **Forks** of outside projects keep the upstream `LICENSE`.
- **Copied third-party files** keep their original license notice at the top.

## 2. Deployed services

| # | What | Where |
|---|---|---|
| C1 | Push to main runs the gate, then publishes the image to GHCR (`latest` + SHA tags) | `Dockerfile`, `.github/workflows/release.yml` |
| C2 | Example config and local run | `.env.example`, `docker-compose.yml` |

## 3. Definition of done

Paste into `AGENTS.md`, replacing `bun run check` with the repo's gate. Keep the
file minimal: delete anything code, types, lints, tests, or CI already enforce,
and move release or reference guides out of root `AGENTS.md` into `docs/`.

```markdown
### Definition of done

- **English only** across code, comments, docs, commits, issues, and PRs (except localization).
- **Branching & PRs:** never commit to `main` or merge locally; branch off `origin/main` as `<type>/<short-task>` (`fix/`, `feat/`, `refactor/`, `chore/`), one cohesive change per PR, squash-merge on GitHub.
- **PR title & commits:** conventional commit with a required scope (enforced by `.github/workflows/pr-title.yml`; add new scopes there) and zero AI attribution in commits, PR title, or PR body.
- **Before opening:** `bun run check` green, then open the PR and report its URL.
```

Repos not on GitHub yet (no `origin` remote) may commit straight to `main`, one
logical conventional commit at a time.

## 4. Merge settings

Run once per repo, and again when its check names change:

```bash
scripts/repo-settings.sh <repo> "<required check name>"...
```

It makes every repo merge the same way:

- squash only, auto-merge enabled; the PR title and body become the commit; the
  branch is deleted after merge;
- `main` can't be deleted or force-pushed and changes only through a PR with
  resolved threads and green required checks (admins can bypass).

The two `pr-title` checks are always required. Pass any repo-specific CI job
names as they appear on a PR, e.g. `check / Type check & tests`.

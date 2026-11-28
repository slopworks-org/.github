# Engineering standard

What every active Slopworks repository has. To bring a repo up to it, go
through the checklists on a branch, add what is missing, and open a PR.
Archived repos are out of scope.

## 1. Every repository

| # | What | Where |
|---|---|---|
| A1 | License: AGPL-3.0-or-later, never bare `AGPL-3.0` or `-only` | `LICENSE` at the root |
| A2 | Agent instructions: commands, layout, conventions | `CLAUDE.md`, with `AGENTS.md` a symlink to it |
| A3 | Definition of done, [copied from below](#3-definition-of-done) | `CLAUDE.md` |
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

Paste into `CLAUDE.md`, replacing `bun run check` with the repo's gate.

```markdown
### Definition of done

- **Everything in the repo is written in English** — code, comments, docs, commit messages, issues and PRs (title and body), whatever language the task was discussed in. The only exception is localization: translations into other languages.
- **Branching:** once the repo is on GitHub (`origin` remote exists), never commit to `main` or merge locally — start each task on a fresh branch off `origin/main` named `<type>/<short-task>` (`fix/`, `feat/`, `refactor/`, `chore/`) and squash-merge on GitHub. Before the repo is on GitHub, commit straight to `main`, one logical conventional commit at a time.
- **One cohesive change = one branch = one PR.** Ship a complete feature in one PR rather than splitting by line count, but keep unrelated refactors or separate tasks in separate PRs.
- **PR title is the squash commit subject:** conventional commit with a required scope, enforced by `.github/workflows/pr-title.yml` (`feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `ci`, `perf`, `revert`; lowercase imperative subject, no trailing period). Add new module scopes to that workflow. The body follows the PR template and describes this PR alone.
- **No AI attribution.** No `Assisted-by:` / `Co-Authored-By: <LLM>` trailers, no agent author/committer identities, and no "Generated with …" lines in PRs or commits.
- **Before opening:** `bun run check` green, then open the PR and report its URL.
```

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

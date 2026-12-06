# .github

- Follow [`STANDARD.md`](STANDARD.md) → Definition of done (CI gate: `.github/workflows/ci.yml`).
- Every line must serve a reader need nothing else covers. No restating file headers, no lists that need upkeep (languages, repo names).
- Stack-specific rules go in `stacks/<stack>.md`; files a repo copies as is go in `templates/`.
- `pr-title.yml` is `workflow_call` only; `self-pr-title.yml` runs it on this repo's PRs.
- Other repos call reusable workflows `@main`: renaming or deleting one breaks their CI. Update the callers first.

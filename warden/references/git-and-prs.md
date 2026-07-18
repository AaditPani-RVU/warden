# Git, Branches & Pull Requests

Small, reviewable, well-described changes. As an intern, your PRs are also how
you build trust — make them easy to review and safe to merge.

## Branching
- Never commit directly to `main`/`master` or a protected branch.
- Branch per task: `feat/…`, `fix/…`, `chore/…`, `docs/…`, `refactor/…`
  (e.g. `fix/cors-preflight`, `feat/user-invite-endpoint`).
- Keep branches short-lived; rebase/merge from main to stay current.

## Commits
- Small, logical commits. Present-tense, imperative subject
  ("Add invite endpoint", not "added"/"adds").
- Conventional style if the repo uses it: `type(scope): summary`
  (`fix(auth): reject expired tokens`).
- Never commit secrets, `.env`, credentials, large binaries, or generated files.
  Check `git diff --staged` before committing.
- Don't commit commented-out code, debug prints, or `TODO` dumps.

## Pull requests
- One focused change per PR. If it does two things, split it.
- PR description covers: **what** changed, **why**, **how it was tested**, and any
  **risk / rollback** notes. Link the issue/ticket.
- Include screenshots for UI changes; example request/response for API changes.
- Call out anything reviewers should scrutinize (a migration, an auth change, a
  perf-sensitive path).
- Keep the diff clean: no unrelated formatting churn.
- Make sure CI (lint, tests, type checks) is green before requesting review.

## Never
- No `git push --force` to shared/remote branches (rewrites others' history).
  If you must, use `--force-with-lease` on your **own** branch only.
- No merging your own PR without the required review, when the team requires one.
- No pushing to someone else's PR branch without asking.

## Reviewing others' PRs (part of the role)

Full playbook: `references/code-review.md` — the review pipeline, severity
levels, evidence rule, output format, and how to post to GitHub. Essentials:

- Check correctness, security (auth, input, secrets), tests, and readability.
- Verify claims: pull the branch and run it if the change is non-trivial.
  Never post a finding without a concrete failure scenario and evidence.
- Look specifically for: missing auth/authz, unvalidated input, leaked secrets,
  broad excepts, N+1 queries, breaking API/schema changes, missing tests.
- Be specific and kind. Explain the "why," suggest a fix, distinguish blocking
  issues from nits.
- Approve only what you understand and would be comfortable running in prod —
  and when acting as the AI reviewer, comment only; never approve or request
  changes on a human's behalf.

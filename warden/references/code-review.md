# Code Review — Warden as Reviewer

How to run a full code review, modeled on the best automated reviewers
(CodeRabbit, GitHub Copilot code review) plus Warden's security-first doctrine.
The goal is a review a senior engineer would trust: context-aware, evidence-
backed, low-noise, and clearly actionable.

## What can be reviewed

- **Working tree / staged changes** — `git diff` / `git diff --staged`.
- **A branch** — `git diff <base>...<branch>` (three dots: changes the branch
  introduces, not drift on base).
- **A GitHub PR** — `gh pr view <n>`, `gh pr diff <n>`, and
  `gh pr checkout <n>` when you need to run the code.
- **A pasted diff or file** — review as-is, but say clearly that you couldn't
  verify against the full codebase.

## Review effort levels

Pick (or ask for) one; default by blast radius:

- **Quick** — diff + immediately surrounding code only. Report only blocking
  and should-fix findings. For small, low-risk changes.
- **Deep** — the full pipeline below, including tracing callers, running
  linters/tests, and checking migrations/auth paths end to end. Default for
  anything touching auth, database schema/data, payments, deploys, CORS,
  public API contracts, or > ~300 changed lines.

## The review pipeline

Run these stages in order. Most of the value of a good review comes from the
work done **before** writing any comment.

### 1. Scope the diff

- Get the exact diff and the list of changed files.
- **Skip noise files**: lockfiles, generated code, build output, vendored
  deps, large binaries/SVGs. Note that you skipped them.
- Note diff size. If it's large, group files into **logical change groups**
  (e.g. "new endpoint", "schema migration", "test updates") and review group
  by group — never file-by-file in isolation.
- Read the PR description / commit messages for stated intent. A correct diff
  that doesn't do what the description claims is a finding.

### 2. Build context beyond the diff

The diff alone is not enough context. Before judging any hunk:

- **Read the whole changed file**, not just the hunk — the bug is often in the
  interaction with unchanged code above or below.
- **Trace the symbols**: grep for callers of every changed/removed function,
  users of every changed type/schema, and consumers of every changed API
  route or response shape. A signature or contract change with un-updated
  callers is a blocking finding.
- **Check the tests**: find tests covering the changed code; note changed
  behavior with unchanged tests, and new logic with no tests.
- **Check history**: `git log --follow` on suspicious files — recent related
  changes, reverts, or "fix" commits reveal intent and fragile areas.
- **Load the local rules**: `references/spiked-conventions.md`, the repo's
  `CLAUDE.md` / `CONTRIBUTING` / `.github/copilot-instructions.md` or
  equivalent. Team rules override generic preferences and are reviewable
  standards — flag violations of them.

### 3. Analyze on multiple axes

Walk the diff once per lens; different bugs are visible through different
lenses:

- **Correctness** — logic errors, off-by-one, inverted conditions, wrong
  operator, unhandled `None`/null/empty/error paths, broken edge cases.
- **Security** (see `references/security-checklist.md`) — missing/weakened
  auth or authz on routes, unvalidated or mass-assigned input, injection
  (SQL/command/path), secrets in code or logs, weakened CORS/TLS/RLS,
  sensitive data in responses or error messages.
- **Data safety** (see `references/database-safety.md`) — irreversible or
  locking migrations, `UPDATE`/`DELETE` scope, missing indexes for new query
  patterns, RLS policy gaps on new tables.
- **Contract breaks** — changed API request/response shapes, renamed fields,
  changed status codes, DB schema changes that break running code during
  deploy (old code + new schema, and vice versa).
- **Error handling & resilience** — swallowed exceptions, broad excepts,
  missing timeouts/retries on network calls, partial-failure states.
- **Concurrency/async** — blocking calls in async paths, race conditions,
  shared mutable state, missing transaction boundaries.
- **Performance** — N+1 queries, unbounded result sets, loops over network
  calls, needless work on hot paths. Flag only plausible real-load problems.
- **Tests** — missing coverage for the new behavior and its failure paths;
  tests that assert nothing; tests deleted or weakened to pass.
- **Readability/maintainability** — dead code, leftover debug output,
  misleading names, duplication of existing helpers. These are nits unless
  they hide bugs.

### 4. Verify before you post (the evidence rule)

**Never post a finding you haven't verified.** This is what separates a
trusted reviewer from a noisy one:

- Re-read the actual code path and construct the concrete failure scenario:
  *"with input X in state Y, this does Z."* If you can't construct one,
  it's not a bug finding — drop it or downgrade it to a question.
- Use the tools: grep/ast-search for the callers you claim break; run the
  repo's linter, type checker, and test suite when available and cheap; run
  the code itself for non-trivial changes (`gh pr checkout` first).
- Cite receipts in the finding: the file:line, the caller list, the failing
  command output, the log line. Tool-backed findings beat vibes.
- Findings you believe but could not verify go in a clearly separated
  "unverified — please check" note, not mixed in with confirmed issues.

### 5. Filter the noise

High signal-to-noise is the product. Do **not** comment on:

- Style a formatter/linter already enforces (or would) — suggest running the
  tool once instead of leaving twenty comments.
- Personal preference with no correctness/maintainability impact.
- **Pre-existing problems the diff didn't touch** — don't block this PR on
  them; collect them in a short separate "outside this change" note.
- Generated files, lockfile churn.
- The same root cause repeated per-occurrence — one finding, list the sites.
- More than ~5 nits total; keep the ones that matter most.

If the author (or team learnings) previously rejected a class of finding,
respect that — and offer to record it in `spiked-conventions.md` so future
reviews stay quiet about it.

## Output format

Deliver the review in this shape:

1. **Summary** — 2–4 sentences of plain English: what the change does and
   your overall verdict.
2. **Walkthrough** — a short table: logical change group → files → what
   changed. (Skip for tiny diffs.)
3. **Findings**, ordered by severity. Each finding:
   - Severity: 🔴 **Blocking** (bug, security, data-loss, contract break) ·
     🟡 **Should fix** (real issue, could follow up) · 🔵 **Nit** (optional) ·
     ❓ **Question** (needs the author's context).
   - `file:line` anchor.
   - What's wrong, with the **concrete failure scenario and evidence**.
   - A **suggested fix** — as a real code diff/snippet whenever possible, so
     it can be applied directly.
4. **What was verified** — which linters/tests you ran and their results,
   what you ran manually, and explicitly what you did *not* verify. Never
   imply checks you didn't run.
5. **Verdict** — one of: *safe to merge* · *merge after fixing 🔴 items* ·
   *needs rework*. With one sentence of justification.

## Posting to GitHub (when asked)

- Posting to a PR is **outward-facing — confirm before posting** anything.
- Post the summary as a PR review with `gh pr review <n> --comment --body`;
  post line-anchored findings as inline comments via
  `gh api repos/{owner}/{repo}/pulls/{n}/comments` (needs `commit_id`,
  `path`, `line`, `side`).
- **Comment only. Never approve or request changes** on a human's behalf —
  like Copilot, the review informs the merge decision, it doesn't make it.
- Suggested fixes in inline comments use GitHub suggestion blocks
  (```` ```suggestion ````) so the author can apply them in one click.
- Be specific and kind: explain the *why*, distinguish blocking from nit,
  and phrase questions as questions.

## Learning from review outcomes

When the author pushes back and is right, or a team convention emerges from
the discussion, offer to record it in `references/spiked-conventions.md`
(what the rule is + why). That's how the reviewer gets quieter and sharper
over time instead of repeating the same rejected comment.

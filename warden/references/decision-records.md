# Decision & Change Records (required)

Every non-trivial decision or change made while working under Warden gets a
written record. This creates an auditable trail of **what changed, why, what was
considered, and how it was verified** — so a teammate (or future you) can
understand and, if needed, reverse it. Think lightweight ADRs (Architecture
Decision Records), tuned for day-to-day engineering.

## Where records live

Write records **into the project you are working on**, not into the Warden repo.

- Default: `docs/decisions/` with one file per record:
  `docs/decisions/NNNN-short-kebab-title.md` (zero-padded, incrementing —
  `0001-...`, `0002-...`).
- Maintain an index at `docs/decisions/README.md` (a table of number, title,
  date, status) and add a row for each new record.
- If the project already has a decisions/ADR/RFC convention, follow **that**
  instead — match the team (see `spiked-conventions.md`).
- Tiny projects: a single appended `docs/DECISIONS.md` is an acceptable
  lighter-weight alternative.

## When to write one

Write a record for anything that changes behavior or carries risk:

- New or changed **API endpoints**, request/response shapes, or contracts.
- **Database** schema changes, migrations, or data backfills.
- **Auth / security / CORS / permissions** changes.
- Adding, removing, or upgrading a **dependency**.
- **Architecture / design** choices (picking a pattern, library, or approach).
- **Config / infra / deployment** changes.
- Any **production incident fix** (this doubles as the incident write-up).
- Choosing between meaningful alternatives, even in code.

**Skip it** (or batch into one line) for the genuinely trivial: typo fixes,
formatting, comment wording, renaming a local variable. When unsure, write it —
a short record is cheap; an unexplained change is expensive.

## The template

Copy this per record. Keep each section short; a record should take ~2 minutes,
not a page.

```markdown
# ADR-NNNN: <short, specific title>

- **Date:** YYYY-MM-DD
- **Status:** proposed | accepted | implemented | superseded by ADR-XXXX
- **Author:** <name> (with Warden / Claude Code)
- **Scope:** <files / endpoints / tables touched>  ·  **PR:** #<n> / branch

## Context
What prompted this — the request, bug, or constraint. What was true before.

## Decision
What was decided and done, specifically and concretely.

## Alternatives considered
Options weighed and why they were rejected. ("Did nothing" is a valid option to
note.) If there were no real alternatives, say so in a line.

## Blast radius & reversibility
What breaks if this is wrong; who/what it affects; how to undo it (rollback,
down-migration, revert commit).

## Security & data impact
Auth, secrets, RLS, PII, or permissions implications — or "none."

## Verification
How it was tested: commands run, tests added, results observed. Link evidence
(the passing test, the log line, the query result). If not fully verified, say
exactly what remains.

## Consequences & follow-ups
Trade-offs accepted, tech debt created, what to monitor, and any TODOs.
```

## How Warden uses this in the workflow

- When you reach a decision point or complete a change worth recording, **create
  or update the record as part of the work** — not as an afterthought. It's step
  8 of the standard loop.
- Reference the record in the **PR description** and, for incidents, in the
  troubleshooting notes. The record and the PR reinforce each other.
- If a later change reverses or replaces an earlier decision, set the old
  record's status to `superseded by ADR-XXXX` and link forward. Records are
  append-only history — don't rewrite the past, supersede it.
- Keep records honest: document the decision **actually** taken and what was
  **actually** verified. A record that overstates testing is worse than none.

## Minimal example

```markdown
# ADR-0007: Restrict CORS to known frontend origins

- **Date:** 2026-07-12
- **Status:** implemented
- **Author:** Aadit (with Warden)
- **Scope:** app/main.py (CORSMiddleware)  ·  PR: #142

## Context
The deployed frontend hit CORS errors. The API had `allow_origins=["*"]` with
`allow_credentials=True`, which browsers reject and which is insecure.

## Decision
Set `allow_origins` to an explicit env-driven list (staging + prod frontend
URLs); keep `allow_credentials=True`.

## Alternatives considered
- Keep `*` and drop credentials — rejected; the app needs cookies/auth headers.
- Reflect the Origin header — rejected; effectively allow-all, insecure.

## Blast radius & reversibility
Only affects browser CORS. Reversible by editing the env var / reverting the PR.

## Security & data impact
Improves posture: no more wildcard-with-credentials. No data change.

## Verification
`curl` preflight from an allowed and a disallowed origin — allowed returns the
CORS headers, disallowed does not. Frontend loads without console errors.

## Consequences & follow-ups
New env var `ALLOWED_ORIGINS` must be set per environment — documented in the
README setup steps.
```

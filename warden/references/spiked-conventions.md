# Team / Project Conventions

> Fill this in as you learn how your team actually works. Anything written here
> overrides the generic defaults in the other reference files. Keep it accurate —
> a wrong convention is worse than none. Delete the placeholder notes as you go.

## Environments
- **Local**: _how to run the app locally, required env vars, seed data_
- **Staging**: _URL, how to deploy, what it's safe to test against_
- **Production**: _URL, who can deploy, change-freeze windows_
- How to tell which environment/database a connection points at: _..._

## Repositories & services
- Backend repo(s): _name / path / entry point_
- Frontend repo(s): _name / path / framework_
- Key services & who owns them: _..._

## Git & PR workflow
- Default branch: _main? develop?_
- Branch naming: _e.g. `feat/…`, `fix/…`, ticket prefix?_
- Commit style: _conventional commits? free-form?_
- PR rules: _required reviewers, CI checks that must pass, who merges, squash vs merge_
- Protected branches / anything you must never push to directly: _..._

## Backend (FastAPI / Python)
- Project layout & where business logic lives: _..._
- Auth mechanism (how a request is authenticated): _..._
- Logging/observability tooling: _..._
- Lint / format / type-check commands: _e.g. ruff, black, mypy_
- Test command: _e.g. `pytest`_

## Database (Supabase / Postgres)
- Which project/instance is prod vs staging: _..._
- Migration tool & workflow: _..._
- Who may run prod data changes, and the approval process: _..._
- RLS conventions / where policies live: _..._
- Backup / restore procedure: _..._

## Deployment (GCP / other)
- How code reaches production: _CI/CD pipeline? manual? which service (Cloud Run, etc.)_
- How to roll back a bad deploy: _..._
- Where logs & metrics live and how to read them: _..._
- Secret management: _Secret Manager? .env in CI? where do keys come from_

## Escalation & communication
- Who to ping for: prod incidents / DB access / deploy approval / product questions
- Incident / on-call process: _..._
- Where to document things (release notes, runbooks, troubleshooting): _..._

## Gotchas & tribal knowledge
- _Add the surprising, hard-won things here as you hit them:_
- _"X looks broken but is actually Y", "always run Z before W", etc._

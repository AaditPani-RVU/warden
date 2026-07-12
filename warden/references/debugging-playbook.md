# Production Debugging Playbook

For API errors, CORS failures, broken deploys, downtime, auth failures, bad
data, and "why isn't this working." The goal is **root cause**, not a patch that
makes the symptom disappear.

## 0. Stabilize first (if prod is down or degraded)
If users are actively impacted, reducing blast radius beats a perfect fix:
- Is a recent deploy the cause? **Rolling back** is usually faster and safer than
  fixing forward. Propose it.
- Note the start time and what changed around it (deploy, migration, config,
  traffic, third-party outage).
- Communicate status to whoever owns the incident. Don't debug in silence.

## 1. Observe — gather evidence before theorizing
- **Exact symptom**: error message, HTTP status, which endpoint/screen, which
  users, how often (always vs intermittent).
- **Logs, in this order**:
  - Browser **console + network tab** (for frontend/CORS/4xx) — look at the
    actual request, response, status, and headers.
  - **FastAPI / uvicorn** application logs — the traceback and the request that
    triggered it.
  - **GCP Cloud Logging** — for infra, cold starts, OOM, timeouts, 502/503.
  - **Supabase logs** (API, Postgres, Auth) — for DB errors, RLS denials, auth.
- **When did it start?** Correlate with the last deploy / PR merge / migration /
  env change. `git log`, deploy history, and migration history are your friends.

## 2. Localize — cut the search space
Walk the request path and find which layer fails:
`browser → DNS/network → CORS/preflight → load balancer/gateway → FastAPI app →
auth → business logic → database → external services`.

Quick discriminators:
- **CORS error in console** but the server logs show the request arriving →
  it's a response-header/preflight config issue, not the app logic.
- **401/403** → auth/authz layer: token missing, expired, wrong audience, or an
  RLS policy denying the row.
- **500** → app or DB exception → read the traceback.
- **502/503/timeout** → infra: crashed process, cold start, OOM, DB connection
  exhaustion, or a slow downstream call.
- **Works locally, fails in prod** → environment difference: env vars, secrets,
  DB data, network egress, versions, or a service-account permission.
- **Intermittent** → race condition, connection pool limits, a bad instance, or
  caching.

## 3. Hypothesize & confirm — one variable at a time
- Form a specific, testable hypothesis ("the preflight fails because
  `allow_credentials` is set with a wildcard origin").
- Test it as cheaply as possible (a curl with the exact headers, a single query,
  a log line). Reproduce in local/staging, not by experimenting on prod.
- **Confirm the root cause before fixing.** If a change makes the symptom vanish
  but you can't explain why, you're not done — you may have masked it.

## 4. Fix minimally
- Smallest change that addresses the *cause*. Don't refactor unrelated code in a
  hotfix.
- Consider whether other call sites / endpoints share the same bug.
- If it's a data problem, fix the data **and** the code path that produced it, so
  it doesn't recur.

## 5. Test
- Reproduce the original failure, apply the fix, watch it pass.
- Verify the failure path too, not just the happy path.
- **Add a regression test** capturing this bug.
- For data fixes: dry-run the query as a `SELECT` first, confirm the affected row
  count, back up, then run the write (see database-safety.md).

## 6. Ship & watch
- Deploy through the normal path (branch → PR → review → deploy). Avoid hand
  edits on prod servers.
- After deploy, watch logs/metrics for the specific symptom before declaring it
  resolved.

## 7. Document
Write a short note: **symptom → root cause → fix → how to detect/prevent it**.
Update troubleshooting docs and release notes. Future-you and teammates will hit
something similar.

## Common Spiked-stack failure modes
- **CORS**: wildcard origin + credentials; missing preflight handling; the API
  URL differs between env and the browser's origin.
- **Auth**: expired/again-refreshed token; wrong JWT audience/issuer; Supabase
  RLS policy denying access the app assumes it has; service key vs anon key mixup.
- **Deploy broke it**: env var missing in the new revision; a dependency bumped;
  a migration that ran (or didn't) out of order.
- **Bad data**: a nullable column the code assumes is set; timezone/encoding; a
  partial write from a failed transaction; duplicate rows from a missing unique
  constraint.
- **Downtime**: DB connection pool exhausted; unbounded query; cold start
  timeout; OOM on a large payload.

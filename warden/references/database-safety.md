# Database Safety (Supabase / Postgres)

Data is the least reversible thing you touch. A bad deploy rolls back; a bad
`UPDATE` on prod may not.

## Golden rules
- **Never** run a manual write on prod without: (1) a `SELECT` preview of exactly
  which rows are affected, (2) a backup or a transaction you can roll back, and
  (3) a human's go-ahead for anything non-trivial.
- **Never** `UPDATE`/`DELETE` without a `WHERE`. Never `DROP`/`TRUNCATE` prod.
- Test every migration and data change on **local/staging with prod-like data**
  first.
- Prefer additive, reversible changes. Have a rollback (down migration) ready.

## Safe data-change procedure
1. Write the change as a `SELECT` with the same `WHERE` first. Confirm the row
   count and inspect a sample. Is it what you expect? Too many rows = stop.
2. Wrap writes in a transaction where possible:
   ```sql
   BEGIN;
   UPDATE ... WHERE ...;   -- check the reported row count
   -- SELECT to verify the result looks right
   COMMIT;  -- or ROLLBACK; if anything is off
   ```
3. For large or risky changes, back up the affected table/rows first
   (`CREATE TABLE backup_x AS SELECT ...`, or a snapshot/export).
4. Batch very large updates to avoid long locks.

## Migrations
- One logical change per migration; give it a clear name.
- Every migration has a tested **down** (rollback) path.
- Watch for locking: adding a NOT NULL column with a default, creating an index,
  or rewriting a big table can lock it. Use safe patterns (add nullable →
  backfill in batches → add constraint; `CREATE INDEX CONCURRENTLY`).
- Run migrations through the project's migration tool/flow, not by hand on prod.
- Deploy code and migrations in a compatible order (usually: migrate to be
  backward-compatible, deploy code, then clean up in a later migration).

## Supabase specifics
- **Row Level Security**: keep RLS **enabled** on user-facing tables. Write and
  test policies; a missing/loose policy is a data breach. Don't disable RLS to
  "fix" an access problem — fix the policy.
- **Keys**: the **anon** key is public and RLS-gated — safe for the browser. The
  **service-role** key bypasses RLS — server-side only, in a secret manager,
  never shipped to the client or committed.
- Test access as an actual user role, not just as the service role, or you'll
  miss RLS denials that real users hit.
- Use Supabase migrations / SQL editor deliberately; the SQL editor runs against
  the real project — know which one.

## Query quality
- Parameterize everything; never format user input into SQL.
- Watch for N+1 queries; fetch in sets. Add indexes for common filters/joins,
  but measure — every index costs writes.
- Set sane timeouts and limits; never return unbounded result sets to an API.
- Use connection pooling; don't exhaust the pool with per-request connections.

## Before running anything against prod
- [ ] Am I pointed at prod or staging? (Confirm the connection/project.)
- [ ] Do I have a preview `SELECT` and expected row count?
- [ ] Is there a backup or a rollback?
- [ ] Has a human approved this if it's destructive or large?

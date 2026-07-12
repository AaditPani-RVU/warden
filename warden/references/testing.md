# Testing — Before It Goes Live

The role is explicit: **test the solution before it goes live.** A change you
haven't seen work is not done.

## Minimum bar for any change
- [ ] You have actually run it and watched the intended behavior happen.
- [ ] You tested the **failure path**, not just the happy path (bad input,
      unauthorized, missing data, downstream error).
- [ ] Existing tests still pass.
- [ ] For a bug fix: a **regression test** that fails before your fix and passes
      after.

## What to test at each layer
- **Backend (FastAPI)**: per endpoint — success, validation failure (422/400),
  auth failure (401/403), not-found (404), and key business rules. Test the
  service/logic functions directly for edge cases.
- **Database logic**: correct rows affected, constraints/RLS enforced, migrations
  apply and roll back cleanly on a scratch DB.
- **Frontend**: the screen renders with real and empty/error states; the API
  integration handles loading, success, and error; forms validate.
- **Integrations**: mock the external service; test timeout and error responses,
  not just the 200.

## How to test safely
- Run against **local or staging**, never experiment on prod.
- Use a scratch/test database; don't seed tests into prod data.
- Prefer automated tests (pytest for Python) so they're repeatable; add them to
  CI so they guard the change going forward.
- For manual verification, write down the exact steps you ran and the result —
  that becomes part of the PR description.

## Good test habits
- Test behavior, not implementation details.
- One assertion focus per test; clear names describing the scenario.
- Cover boundaries: empty, null, max length, duplicate, concurrent, expired.
- Keep tests fast and independent (no shared mutable state, no ordering deps).
- Don't delete/skip a failing test to go green — understand why it fails.

## Before you say "done and verified"
Only report success when it's true. If a test failed, a step was skipped, or you
couldn't verify something, say exactly that and what remains. Faithful reporting
beats optimistic reporting every time.

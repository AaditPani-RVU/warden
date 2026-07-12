# FastAPI / Python Backend Patterns

Conventions for endpoints, validation, auth, errors, and structure. Always match
the existing project's patterns first; use these where the project is silent.

## Endpoints & schemas
- One Pydantic model for the **request** and one for the **response**. Set
  `response_model` so you never accidentally leak internal fields.
- Validate at the edge: types, ranges, lengths, enums, formats. Reject early with
  `422`/`400` and a clear (non-leaking) message.
- Use correct status codes: `200/201/204`, `400` (bad input), `401`
  (unauthenticated), `403` (unauthorized), `404`, `409` (conflict), `422`
  (validation), `429` (rate limit), `500` (unexpected).
- Keep handlers thin: parse/validate → call a service/function → return. Put
  business logic in testable functions, not in the route.

## Auth
- Enforce auth with a dependency (`Depends(get_current_user)`), applied to every
  protected route — not re-implemented ad hoc.
- Derive the user from the verified token, never from a client-supplied id.
- Check per-object authorization inside the handler/service (does this user own
  this resource?).

## Errors & logging
- `try/except` around fallible I/O. Log the full detail **server-side**; return a
  generic message to the client. Never return tracebacks/SQL/internal paths.
- Catch specific exceptions; avoid bare `except:` that swallows everything.
- Use structured logging with a request/correlation id. Never log secrets,
  tokens, passwords, or full PII.
- Raise `HTTPException` (or a custom handler) for expected error conditions.

## Async & performance
- Don't block the event loop: use async DB/HTTP clients, or run truly blocking
  work in a threadpool. A synchronous DB call in an `async def` route stalls the
  server under load.
- Reuse clients/connection pools across requests; don't create a new client per
  call.
- Paginate list endpoints; enforce a max page size. No unbounded queries.
- Add timeouts to every outbound call to an external service.

## Config & secrets
- Config via environment (e.g. Pydantic `BaseSettings`); no hardcoded URLs, keys,
  or credentials.
- Fail fast at startup if a required env var is missing.
- Separate settings per environment; never point local at prod by default.

## Structure & quality
- Type-hint everything; keep functions small and single-purpose.
- Keep routers modular (by resource/domain). Shared logic in services/utils.
- Write docstrings for non-obvious behavior; keep names descriptive.
- Add tests for each endpoint: happy path, validation failure, auth failure.
  See testing.md.

## Quick pre-ship checklist
- [ ] Request + response models, `response_model` set.
- [ ] Auth dependency on protected routes; object-level authz checked.
- [ ] Input validated; correct status codes; errors don't leak internals.
- [ ] No blocking calls in async routes; external calls have timeouts.
- [ ] No secrets/PII in logs; config from env.
- [ ] Tests cover success + failure paths and pass.

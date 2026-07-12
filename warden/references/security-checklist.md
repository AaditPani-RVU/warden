# Security Checklist

Run through the relevant sections before shipping anything that handles input,
auth, secrets, or data. Security is not a final step — build it in.

## Secrets & configuration
- [ ] No secrets in source: keys, tokens, passwords, connection strings,
      service-account JSON all come from env vars or a secret manager.
- [ ] `.env`, `*.pem`, `*-service-account.json`, credentials are in `.gitignore`.
- [ ] Client-side code contains **only** public keys (e.g. Supabase anon key).
      The service-role key never reaches the browser or a public repo.
- [ ] Secrets are not written to logs, error responses, analytics, or commit
      messages.
- [ ] Rotate any secret that has been exposed (committed, pasted, logged). Assume
      exposed = compromised.

## Input validation & injection
- [ ] Every external input (request body, query params, headers, webhooks,
      uploaded files) is validated — type, range, length, format. Use Pydantic.
- [ ] SQL uses parameterized queries / an ORM. Never string-concatenate or
      f-string user input into SQL.
- [ ] No `eval`, `exec`, `pickle` on untrusted data; no shell commands built from
      user input.
- [ ] Output is encoded for its context (HTML-escape in the UI) to prevent XSS.
- [ ] File uploads: validate type/size, store outside the web root, generate
      names, never trust the client-provided filename or content-type.

## Authentication & authorization
- [ ] Every protected endpoint verifies the caller server-side (token/JWT/session)
      — identity is never taken from a client-supplied field like `user_id` in
      the body.
- [ ] Authorization is checked per resource: can *this* user act on *this* object?
      (Prevents IDOR / broken object-level access.)
- [ ] Tokens are short-lived; refresh + expiry handled; tokens never logged.
- [ ] Passwords hashed with a strong adaptive hash (bcrypt/argon2), never stored
      plaintext or reversibly encrypted.
- [ ] Sensitive actions (password reset, email change, payments) re-verify identity.

## Transport & CORS
- [ ] HTTPS everywhere in prod; no TLS verification disabled.
- [ ] CORS allows an explicit list of origins. `allow_credentials=True` is
      incompatible with `allow_origins=["*"]` — use specific origins.
- [ ] Preflight `OPTIONS` handled; only the methods/headers actually needed are
      allowed.
- [ ] Security headers where relevant (HSTS, X-Content-Type-Options, CSP).

## Data exposure & errors
- [ ] Error responses to clients are generic; full detail goes to server logs.
      No stack traces, SQL, or internal paths returned to the client.
- [ ] Endpoints return only the fields needed — no dumping full DB rows with
      internal or sensitive columns.
- [ ] PII is minimized in logs; sensitive fields are redacted.
- [ ] Rate limiting / abuse protection on auth and expensive endpoints.

## Dependencies & supply chain
- [ ] New dependencies are reputable and actually needed; check for known CVEs.
- [ ] Lockfiles committed; versions pinned. Don't blindly upgrade in a fix PR.
- [ ] Don't copy-paste code from untrusted sources without understanding it.

## Before you call it secure
- [ ] Re-read the diff hunting specifically for: a missing auth check, a query
      with unvalidated input, a logged secret, an overly-broad CORS/IAM change,
      an error that leaks internals.

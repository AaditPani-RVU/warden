<div align="center">

# 🛡️ warden

### A Claude Code skill that makes your AI pair-programmer ship — and review code — like a careful senior engineer.

*Security-first workflow, production guardrails, a battle-tested debugging playbook, and a CodeRabbit-style code-review pipeline — for full-stack work with **FastAPI · Python · Supabase · GCP · GitHub**.*

![Claude Code](https://img.shields.io/badge/Claude_Code-Skill-8A63D2)
![Platform](https://img.shields.io/badge/platform-macOS_·_Linux_·_Windows-informational)
![License](https://img.shields.io/badge/license-MIT-green)
![No dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)

</div>

---

## Why this exists

AI coding assistants are fast — sometimes recklessly so. They'll happily wipe a
production table, commit a secret, disable an auth check to "make it pass," or
patch a symptom without finding the bug. That's fine on a toy project and
dangerous on a real one.

**`warden` changes how Claude works, not just what it knows.** When you
invoke it, Claude treats every task as if it touches real users and real
production data: it establishes context first, respects hard guardrails, tests
before shipping, keeps changes small and reviewable, and documents what it did.

Built for real day-to-day full-stack engineering: building endpoints and UIs,
wiring integrations, fixing production incidents, and reviewing PRs.

## ✨ What you get

- 🚦 **Hard guardrails** — Claude stops and asks before prod DB writes, pushing
  to `main`, force-pushing, committing secrets, disabling auth/RLS, wildcard
  CORS with credentials, or destructive shell commands.
- 🔍 **A production debugging playbook** — *observe → localize → confirm root
  cause → fix minimally → test → document.* Read the logs first; change one
  thing at a time; never guess-and-patch.
- 🔐 **A security checklist** baked into the workflow — input validation,
  secrets hygiene, authn/authz, CORS, injection, data exposure.
- 🧾 **A full code-review mode** — point it at a PR, a branch, a diff, or your
  working tree and it reviews the way CodeRabbit / Copilot code review do:
  context beyond the diff (callers, tests, history, your team's rules),
  multi-axis analysis, **evidence-backed findings only** (every issue comes
  with a concrete failure scenario — no vibes), severity-ranked output
  (🔴 blocking / 🟡 should-fix / 🔵 nit / ❓ question) with suggested fixes,
  and optional posting to GitHub — comment-only, never approving for you.
- 🧱 **Stack-specific guidance** — FastAPI/Python patterns, Supabase RLS &
  migration safety, GCP deploy/rollback discipline, and a clean GitHub PR flow.
- 🧪 **Test-before-ship** — "a change you haven't seen work is not done," plus
  faithful reporting (it won't claim *done & verified* unless it is).
- 📝 **Decision records for every change** — Warden writes a short ADR-style doc
  (*what changed · why · alternatives · blast radius · how verified*) into your
  project's `docs/decisions/`, so there's an auditable trail behind every change.
- ⚙️ **Yours to shape** — a `spiked-conventions.md` file for your team's real
  rules, which override the generic defaults.
- 🪶 **Zero dependencies** — pure markdown. Nothing to build, nothing to run.

## 🚀 Install

> Requires [Claude Code](https://claude.com/claude-code). The skill installs into
> your user-level skills directory (`~/.claude/skills/`), so it works across
> **every** project on that machine.

### macOS / Linux

```bash
git clone https://github.com/AaditPani-RVU/warden.git
cd warden
./install.sh
```

### Windows (PowerShell)

```powershell
git clone https://github.com/AaditPani-RVU/warden.git
cd warden
.\install.ps1
```

Then **restart Claude Code**. That's it.

<details>
<summary>Install options & manual install</summary>

```bash
./install.sh --link     # symlink instead of copy — edits in this repo apply live
./install.sh --force    # overwrite an existing install without prompting
```

**Manual:** just copy the `warden/` folder into your skills directory:

```bash
cp -R warden ~/.claude/skills/
```

Honors `$CLAUDE_CONFIG_DIR` if you keep Claude's config somewhere non-default.
</details>

## 🧭 Usage

In any project, invoke it:

```
/warden
```

Claude will then operate under the doctrine for the rest of your session —
setting context, respecting guardrails, and pulling in the right reference
playbook (debugging, security, database, etc.) as the task demands. It also
activates automatically when your request clearly matches (API/endpoint/auth/DB
changes, production debugging, PR reviews).

**Try it with prompts like:**
- *"The `/api/users` endpoint returns 500 in prod — help me find the root cause."*
- *"Add a POST endpoint to invite a teammate."*
- *"This CORS error only happens from the deployed frontend."*
- *"Review PR #42 before I merge it."*
- *"Review my uncommitted changes."*
- *"Do a deep review of this branch and post the findings on the PR."*

## 📂 What's inside

```
warden/
├─ SKILL.md                         # operating doctrine + hard guardrails (entry point)
└─ references/                      # deep playbooks, loaded on demand
   ├─ spiked-conventions.md         # ← YOUR team's rules (fill this in; overrides defaults)
   ├─ security-checklist.md         # secrets, input validation, authn/authz, CORS
   ├─ debugging-playbook.md         # full production-incident methodology
   ├─ database-safety.md            # Supabase RLS, migrations, safe prod data ops
   ├─ fastapi.md                    # FastAPI/Python endpoint & auth patterns
   ├─ git-and-prs.md                # branching, commits, PRs
   ├─ code-review.md                # full review pipeline: context → evidence → severity-ranked findings
   ├─ testing.md                    # what & how to test before it goes live
   └─ decision-records.md           # document every decision (ADR-style records)
```

The design follows **progressive disclosure**: `SKILL.md` stays lean and always
loads; the detailed references are read only when relevant, keeping context
focused.

## 🚦 The guardrails at a glance

| Claude will **stop and ask** before… | Why |
|---|---|
| Manual prod DB writes / migrations / `DELETE` without `WHERE` | Least reversible thing you can do |
| Pushing to `main` or force-pushing shared branches | Protects shared history |
| Committing `.env`, keys, tokens, service-account JSON | Secrets = compromised once exposed |
| Disabling auth, RLS, or TLS "to make it work" | Turns a bug into a breach |
| Wildcard CORS (`*`) with credentials in prod | Classic security hole |
| Deploying untested code / infra changes without rollback | Prevents outages |
| `rm -rf` and other destructive shell on things it didn't create | Obvious, but worth stating |

## 🎨 Make it yours

The single highest-value tweak: open
`warden/references/spiked-conventions.md` and fill in how your team
*actually* works — environments, branch rules, migration process, deploy &
rollback steps, who to escalate to. Those notes **override** the generic
defaults, so the more you add, the sharper Claude gets.

Everything is plain markdown — edit any file to taste, then re-run the installer
(or use `--link` so your edits are always live).

## 🔄 Updating

```bash
cd warden
git pull
./install.sh --force
```

## 🧹 Uninstall

```bash
rm -rf ~/.claude/skills/warden
```

## 📝 License

MIT — see [LICENSE](LICENSE). Use it, fork it, adapt it for your own stack.

---

<div align="center">
<sub>Built for real-world full-stack engineering. Ship fast — but ship safe.</sub>
</div>

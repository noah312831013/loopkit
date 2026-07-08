# AGENTS.md — loopkit loop contract (OpenCode edition)

This repo runs long-lived agent sessions. Every session shares one contract:
**Plan → Act → Verify**, single-feature per session, clean state at the end.

This file is the cross-agent voice (Claude Code, Cursor, Codex CLI, Gemini CLI, Amp, OpenCode).
OpenCode reads `AGENTS.md` at the repo root natively — no import or `.claude/CLAUDE.md` needed.

## OpenCode-specific

- Skills live in `.opencode/skills/` and are discovered natively by OpenCode's skill tool.
  `.opencode/skills/using-loopkit/SKILL.md` is the bootstrap — read it first in any new session
  so skill routing is loaded from turn 1 (OpenCode has no SessionStart hook, so this has to be
  a deliberate first step instead of an automatic injection).
- Slash commands live in `.opencode/commands/`. `/spec` and `/verify` are the primary entry points.
- The `verifier` subagent (`.opencode/agents/verifier.md`) is dispatched by `/verify` — invoke it
  by name in a prompt (e.g. "verifier check this diff against PROMPT.md"), not with `@` (that
  prefix is for manual user invocation only).
- Format-on-write and command/bash permissions are native OpenCode config in `opencode.json`
  (the `formatter` and `permission` keys) — there is no separate hooks file to maintain.
- MCP servers are configured under the `mcp` key in `opencode.json`.

## The three-step loop

Every session, in order:

1. **Plan.** Read `PROMPT.md` (goal), `IMPLEMENTATION_PLAN.md` (state), and `git log --oneline -20` (history). If the last session claimed a feature done, smoke-test it before picking new work.
2. **Act.** Implement exactly one feature. Not two. Not "one and a small one".
3. **Verify.** Run `/verify` (adversarial pass against the diff) BEFORE claiming done or committing. Non-zero from `/verify` blocks the commit.

If `IMPLEMENTATION_PLAN.md` and the git log disagree, trust the git log. Git is append-only; the plan is rewritten each turn.

## Single-feature rule

One feature per session. Sessions that pack multiple features ship them all half-done — we have measured this. The next session takes the next feature. There is no reward for finishing more in one session; there is a real cost to leaving things half-done.

## Clean-state contract (end of every session)

- All code committed to git. Prefer `scripts/committer "<msg>" <files>` — it refuses `.` and empty messages.
- No uncommitted changes in the working tree.
- `IMPLEMENTATION_PLAN.md` updated: what was done, what is next, known open issues.
- Dev server killed (`./stop.sh` if the project has one).
- A feature is only "done" after end-to-end verification (`/verify`), not after unit tests alone.

## Skills vs rules

- **Skills** (`.opencode/skills/*/SKILL.md`) — invoked on demand via OpenCode's native skill tool, matched against trigger phrases in their `description`. Read the skill's SKILL.md before acting on a matching task.
- **Rules** — project-wide instructions listed under `instructions` in `opencode.json`, auto-loaded every turn. Use these sparingly; they are a tax on every turn, unlike skills which load on demand.

Full skill routing table: `.opencode/skills/using-loopkit/SKILL.md`.

## Slash-command entry points

- `/spec` — write `PROMPT.md` before implementing. Refuses to run if `PROMPT.md` exists without `--force`.
- `/verify` — adversarial pass against the current diff. Treat any failure as "not done".

## Never

- Weaken or delete a test to make red go green. If a test is wrong, fix the test in its own commit with justification.
- Mark work done without running `/verify`.
- Edit a merged migration. Migrations are additive-only.
- Add a dependency without justifying it in the commit body.
- Run `npm update`, `pip install -U`, or equivalents unless the feature is literally "upgrade dependencies".
- Push to `main` from an agent session. Humans push.

## Verify before you commit

The maker's-head reviewer always agrees with itself. `/verify` is a separate, hostile pass. Every code change goes through it. See `.opencode/skills/adversarial-verify/SKILL.md` for the 11 shortcuts that fake "done".

## When user instructions and this file disagree

User instructions win. This file is the default when the user has not said otherwise.

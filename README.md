# loopkit — OpenCode edition

A port of [Archive228/loopkit](https://github.com/Archive228/loopkit) — 41 battle-tested skills
plus a minimal harness for coding agents — adapted to run natively under **OpenCode**, instead
of the Claude-Code-shaped `.claude/` layout the upstream project ships.

Original: 33 skills across 9 tracks + a `.claude/` harness (CLAUDE.md, settings.json permissions,
a PostToolUse prettier hook, a verifier subagent, slash commands). See `README-UPSTREAM.md` for
the full upstream documentation (skill list, philosophy, "why skills" — all of that is unchanged).

## What's different from upstream

| Upstream (Claude Code)                          | This port (OpenCode)                                  |
| ------------------------------------------------ | ------------------------------------------------------ |
| `skills/*/SKILL.md`, installed via `install.sh` into `.claude/skills/` | `.opencode/skills/*/SKILL.md` — native, discovered automatically, no install step needed once you have this repo |
| `.claude/CLAUDE.md` importing `AGENTS.md`         | Plain `AGENTS.md` at repo root — OpenCode reads this natively |
| `.claude/agents/verifier.md` (Claude subagent format) | `.opencode/agents/verifier.md` — `mode: subagent`, native `permission` block instead of a bare `tools` list |
| `.claude/commands/{spec,verify}.md`               | `.opencode/commands/{spec,verify}.md` — same intent, using OpenCode's `$ARGUMENTS` / `` !`cmd` `` / `agent:` frontmatter syntax |
| `.claude/settings.json` (`permissions` + a `PostToolUse` prettier hook) | `opencode.json` — `permission` block (same allow/deny intent) + a native `formatter` block (no hook needed for format-on-write) |
| `.claude/hooks/session-start` (auto-injects the `using-loopkit` skill via a SessionStart hook) | No native SessionStart hook in OpenCode. Read `.opencode/skills/using-loopkit/SKILL.md` yourself as the first step of a new session (`AGENTS.md` says so) — or write an OpenCode plugin if you want it automatic |
| `.mcp.json`                                       | `mcp` key inside `opencode.json` |
| `run.sh` calling `claude -p "..."`                | `run.sh` calling `opencode run --auto -q "..."` |

Everything skill-content-wise (the actual `SKILL.md` bodies — debugging, security, testing,
refactor, docs, data, git/ops, review) is byte-for-byte unchanged. Only the harness plumbing
around the skills was rewritten for OpenCode's native mechanisms.

## Quickstart

1. Open this directory with OpenCode:
   ```bash
   cd loopkit-opencode
   opencode
   ```
   OpenCode will discover `.opencode/skills/*`, `.opencode/agents/verifier.md`, and
   `.opencode/commands/{spec,verify}.md` automatically — nothing else to configure.

2. To use this as a harness for a *different* project, copy it in:
   ```bash
   DEST=/path/to/your-project ./install-opencode.sh
   ```
   Pass `FORCE=1` to overwrite existing files, `BACKUP=1` to snapshot the target's existing
   `.opencode/` first.

3. Start a loop:
   ```bash
   echo "STATUS: not-started" > IMPLEMENTATION_PLAN.md
   ./run.sh
   ```

## Layout

```
AGENTS.md                  cross-agent contract (Plan → Act → Verify), read by OpenCode natively
opencode.json               permissions, formatter (replaces the old prettier hook), MCP servers
run.sh                      Plan → Act → Verify loop runner, calls `opencode run`
install-opencode.sh          copies .opencode/, opencode.json, AGENTS.md, MEMORY.md into another project
MEMORY.md                   cross-session memory index (prune every session)
docs/                        checklists (red-flags, rationalizations, definition-of-done) — unchanged
scripts/                     committer, validate-skills, sync-skills — unchanged, agent-agnostic bash
hooks/pre-commit             git hook: runs scripts/validate-skills before a commit lands
.opencode/
├── skills/                  41 skill dirs, each a SKILL.md — unchanged content, native OpenCode location
├── agents/verifier.md        adversarial verifier subagent (mode: subagent, read-only permission block)
└── commands/
    ├── spec.md                /spec — write PROMPT.md before implementing
    └── verify.md               /verify — adversarial pass against the diff, dispatches verifier
```

## Notes / things worth knowing

- **No hooks.** OpenCode's comparison to Claude Code lists hooks as unsupported natively. The
  one hook upstream relies on (format-on-write) has a first-class replacement (`formatter` in
  `opencode.json`). The other (auto-injecting the `using-loopkit` skill on session start) does
  not — it's called out in `AGENTS.md` as a manual first step instead. If you want it automatic,
  OpenCode's plugin system (`.opencode/plugins/`) can hook `session.start`/`session.compacted`
  events the same way the upstream bash hook does.
- **Model IDs** in `.opencode/agents/verifier.md` use OpenCode's `provider/model-id` format
  (`anthropic/claude-haiku-4-5-20251001`). Change it if you use a different provider.
- `scripts/validate-skills` now only scans `.opencode/skills/` (the single source of truth in
  this repo) — run it before committing to catch duplicate or malformed skill names.

## Verified against opencode 1.17.15

This port was tested with the real `opencode` CLI (installed from npm), not just by reading docs:

- `opencode debug config` — `opencode.json` parses; `permission`, `formatter`, and `mcp` blocks all resolve.
- `opencode debug config` — the `verifier` agent resolves with `mode: subagent`, the read-only permission block, and the markdown body as its prompt. Both `/spec` and `/verify` appear in the resolved command list.
- `opencode debug skill` — **all 41 skills discovered.** Three upstream skills (`bisect-regression`, `coverage-gaps`, `revert-surgical`) originally had invalid YAML in their `when_to_use` frontmatter (`when_to_use: "phrase", more text` — a quoted scalar followed by trailing junk). Claude Code's looser parser tolerated it; OpenCode's YAML parser silently dropped those three skills entirely. Fixed here by single-quoting the whole value.
- `opencode run --help` — the upstream `run.sh` flags were wrong for the current CLI (`-q` doesn't exist). `run.sh` now uses `opencode run --auto "..."` and `opencode run --auto --command verify`.
- MCP servers ship `enabled: false` by default — the GitHub MCP server alone can add ~20k tokens of context; flip `enabled: true` per-server when you actually need one.

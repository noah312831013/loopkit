#!/usr/bin/env bash
# loopkit installer — OpenCode edition
#
#   curl -fsSL https://raw.githubusercontent.com/<you>/loopkit-opencode/main/install-opencode.sh | bash
#
# Env vars:
#   FORCE=1        overwrite existing files (default: skip)
#   BACKUP=1       snapshot existing .opencode/ to .opencode.bak-<ts>/ first
#   DEST=/path     install target (default: $PWD)
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${DEST:-$PWD}"
FORCE="${FORCE:-0}"
BACKUP="${BACKUP:-0}"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  C_DIM=$'\033[2m'; C_BOLD=$'\033[1m'; C_GREEN=$'\033[32m'
  C_YELLOW=$'\033[33m'; C_CYAN=$'\033[36m'; C_RESET=$'\033[0m'
else
  C_DIM=""; C_BOLD=""; C_GREEN=""; C_YELLOW=""; C_CYAN=""; C_RESET=""
fi

step() { printf "${C_CYAN}==>${C_RESET} ${C_BOLD}%s${C_RESET}\n" "$*"; }
ok()   { printf "  ${C_GREEN}✓${C_RESET} %s\n" "$*"; }
skip() { printf "  ${C_DIM}·${C_RESET} ${C_DIM}%s (exists, skipped)${C_RESET}\n" "$*"; }
warn() { printf "  ${C_YELLOW}!${C_RESET} %s\n" "$*"; }

step "loopkit installer (OpenCode edition)"
echo "  src  : ${C_BOLD}${SRC}${C_RESET}"
echo "  dest : ${C_BOLD}${DEST}${C_RESET}"

if [ "$BACKUP" = "1" ] && [ -d "$DEST/.opencode" ]; then
  ts="$(date +%Y%m%d%H%M%S)"
  cp -r "$DEST/.opencode" "$DEST/.opencode.bak-$ts"
  ok "backed up existing .opencode/ -> .opencode.bak-$ts/"
fi

copy_file() {
  local rel="$1"
  local from="$SRC/$rel"
  local to="$DEST/$rel"
  mkdir -p "$(dirname "$to")"
  if [ -e "$to" ] && [ "$FORCE" != "1" ]; then
    skip "$rel"
    return
  fi
  cp "$from" "$to"
  ok "$rel"
}

copy_tree() {
  local rel="$1"
  local from="$SRC/$rel"
  local to="$DEST/$rel"
  if [ -d "$to" ] && [ "$FORCE" != "1" ]; then
    skip "$rel/ (exists — use FORCE=1 to overwrite)"
    return
  fi
  mkdir -p "$(dirname "$to")"
  rm -rf "$to"
  cp -r "$from" "$to"
  ok "$rel/ (39 skills, agents, commands)"
}

step "writing OpenCode-native files"
copy_tree ".opencode"
copy_file "opencode.json"
copy_file "AGENTS.md"
copy_file "MEMORY.md"

if [ -f "$DEST/AGENTS.md" ] && [ "$FORCE" != "1" ] && ! grep -q "loopkit loop contract" "$DEST/AGENTS.md" 2>/dev/null; then
  warn "existing AGENTS.md doesn't look like loopkit's — merge manually, or re-run with FORCE=1"
fi

step "done"
echo "Next: open this directory with OpenCode. It will discover .opencode/skills,"
echo ".opencode/agents/verifier.md, and .opencode/commands/{spec,verify}.md automatically."
echo "Run \`opencode run \"echo hi\"\` once to confirm the CLI + config load cleanly."

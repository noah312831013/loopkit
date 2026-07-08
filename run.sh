#!/usr/bin/env bash
# loopkit loop runner (OpenCode edition): fresh context each turn, state on disk.
# Requires: opencode CLI on PATH, opencode.json + .opencode/ in this directory.
# Verified against opencode 1.17.15: `opencode run --help` for flags.
set -euo pipefail
while true; do
  opencode run --auto "Read PROMPT.md and IMPLEMENTATION_PLAN.md. Do the next step. Commit on green."
  opencode run --auto --command verify || echo "verify failed, will retry"
  grep -q "^STATUS: done$" IMPLEMENTATION_PLAN.md && { echo "done"; break; }
  sleep 5
done

---
description: Run adversarial verification on the current diff before claiming done. Loads adversarial-verify and dispatches the verifier subagent.
agent: build
subtask: false
---

# /verify — adversarial verification pass

Assume the diff is broken. Prove it isn't.

Current diff:
!`git diff HEAD`

Recent history:
!`git log --oneline -5`

## Steps

1. Load the goal spec:
   - Read `PROMPT.md` if it exists. If it does not, read `IMPLEMENTATION_PLAN.md`.
   - If neither exists, stop and tell the user to run `/spec` first. Do not verify against an absent contract.
2. Load the `adversarial-verify` skill (`.opencode/skills/adversarial-verify/SKILL.md`) and walk the 11
   shortcut checklist verbatim against the diff above, plus the 4 environmental tells in
   `docs/checklists/red-flags.md`.
3. Invoke the `verifier` subagent for a second, cold-context pass on the same diff — mention it by name,
   e.g. "verifier check this diff against PROMPT.md."
4. Return a single JSON verdict, and nothing else:

   ```
   {"passes": bool, "failures": [{"file": str, "line": int, "shortcut": str, "why": str}]}
   ```

5. If `passes` is false: do NOT commit, do NOT mark the task done, print the failure list, and stop.

## Never

- Propose fixes in this pass. Verification is separate from repair — mixing them lets the model rationalize.
- Run application code. Read-only tools only.
- Be polite. Politeness is how "fake done" ships.
- Skip the shortcut checklist because "the diff is small".

## Exit contract

Treat any failure as "not done". `run.sh` re-runs the next turn when this command doesn't confirm a pass.

---
name: uddyssey-greet
description: Session-start orientation — read the latest handoff, git status and when the project's intent last changed, then greet with a short state summary. Use at the start of every session before anything else; AGENTS.md's session-start instruction points here.
---

# uddyssey-greet

Orients a session at near-zero cost. Read exactly three things, nothing
else:

1. The latest handoff: the last file, sorted, in
   `$(git rev-parse --show-toplevel)/handoffs/`
2. `git status -sb`
3. When the intent last changed:
   `git log -1 --format='%ad %s' --date=short -- docs/intent.md`

Then greet in the user's language: 3–4 lines — current task and branch
from the handoff, notable git state — ending with "what are we working
on?".

## Flag, don't fix

- The intent changed after the latest handoff's date → say so in one
  line, with the date and subject.
- No handoff → fresh start; say so.
- `AGENTS.project.md` is missing or has no `Setup: done` line → the
  project hasn't been set up; offer uddyssey-setup in one line.
- No `docs/intent.md` (the log comes back empty) → one line offering uddyssey-intent, once the
  setup offer is out of the way. Never run it on your own.
- Missing input is reported, never reconstructed — no exploring the
  codebase to fill gaps.

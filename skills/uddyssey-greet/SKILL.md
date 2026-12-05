---
name: uddyssey-greet
description: Session-start orientation — read the onboard brief, the latest handoff and git status, then greet with a short state summary. Use at the start of every session before anything else; AGENTS.md's session-start instruction points here.
---

# uddyssey-greet

Orients a session at near-zero cost. Read exactly three things, nothing
else:

1. The brief: `$(git rev-parse --git-common-dir)/onboard.md`
2. The latest handoff: the last file, sorted, in
   `$(git rev-parse --show-toplevel)/handoffs/`
3. `git status -sb`

Then greet in the user's language: 3–4 lines — current task and branch
from the handoff, notable git state — ending with "what are we working
on?".

## Flag, don't fix

- No brief → uddyssey-onboard hasn't been run in this repo yet, so its output
  (`onboard.md`) doesn't exist. Phrase it that way — "no onboard brief
  yet, run the uddyssey-onboard skill to create one?" — never as something
  "missing" or "not found". Never run it on your own.
- The brief's sha is behind HEAD → mention how far and offer uddyssey-onboard.
- No handoff → fresh start; say so.
- `AGENTS.project.md` is missing or has no `Setup: done` line → the
  project hasn't been set up; offer uddyssey-setup in one line.
- Missing input is reported, never reconstructed — no exploring the
  codebase to fill gaps.

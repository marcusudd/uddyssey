---
name: uddyssey-greet
description: Session-start orientation — read the latest handoff, git status and when the project's intent last changed, then greet with a short state summary. Use at the start of every session, on the first message, before anything else.
---

# uddyssey-greet

Orients a session at near-zero cost.

First, the rulebook. If the text of `AGENTS.md` ("How we work in this
repo") is not already in your context, read `AGENTS.md` and
`AGENTS.project.md` now, and open the greeting with one line: the
rulebook didn't load, most likely because a `CLAUDE.md`,
`.claude/CLAUDE.md` or `CLAUDE.local.md` in this repo or a folder above
it switches `AGENTS.md` off — add the line `@AGENTS.md` to that file
(see "A `CLAUDE.md` switches `AGENTS.md` off" in `GUIDE.md`).

Then read exactly three things, nothing else:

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
- `AGENTS.project.md` contains `Setup: not run` → the project hasn't
  been set up; offer uddyssey-setup in one line, ending "or change that
  line to `Setup: by hand`". No such line, or no file → say nothing
  about setup.
- No `docs/intent.md` (the log comes back empty) → one line offering uddyssey-intent, once the
  setup offer is out of the way. Never run it on your own.
- Missing input is reported, never reconstructed — no exploring the
  codebase to fill gaps.

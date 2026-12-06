Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

With `Ticket source: local` the next number is read from one working
tree, the file is written before any fetch, and the backlog commit is
never pushed (`skills/uddyssey-ticket-platform/LOCAL.md`). Two
people get the same key; slugs differ, so git merges both silently.
Part of `2026-12-05-gotcha-round.md`.

## Steps

1. `LOCAL.md`, "Number": after `git fetch`, take the highest
   number across local `tickets/` and
   `git ls-tree -r --name-only origin/main tickets/`. No remote →
   local only.
2. `LOCAL.md`, "Create a ticket": reorder to fetch → number → write
   → commit → `git push origin main`. Rejected push →
   `git pull --rebase`, renumber your own unpushed files if a key
   now exists twice, push again. Push impossible (no remote,
   protected main) → say so.
3. `LOCAL.md`, "Read a ticket": two files for one key → stop and
   report both paths. New short section "Duplicate keys": the file
   that reached main first keeps the key, unless only the other has a
   branch or `doing`; the loser moves to the next free number
   (`git mv`, title line, any `Blocked by:` that meant it),
   proposed and done only on the user's yes; both have branches →
   ask.
4. `skills/uddyssey-tickets/SKILL.md`, Gate: with local files the
   draft says the backlog commit will be pushed to main, so the one
   yes covers it.
5. Align wording: `template/AGENTS.md` (the tickets-only exception),
   `LOCAL.md`'s "no network" line. `./sync.sh`.
6. Evals: new `tickets-number-survives-teammate.sh` (local source,
   `T-1` pushed, a second clone pushes `T-2-other`, run the
   tickets skill and answer yes → new file is `T-3`, no key twice,
   origin/main holds it). In `tickets-waits-for-yes.sh` flip "not
   pushed unasked" to "pushed after the yes".
7. `PLAN.md`: record it, replacing "never pushed unasked".

## Decisions

- The tickets yes also pushes the backlog commit (recommended, owner
  to confirm): an unpushed backlog is the root cause, and it is still
  one explicit yes stated in the gate.
- On a duplicate, first on main keeps the key unless only the other
  has work started.
- No duplicate-key step in `check.sh`: backlog lint is not "green".

## Out of scope

- An eval for the rejected-push renumber path — the race is hard to
  stage against a bare remote.
- Any change to Jira or GitHub numbering.

Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

`uddyssey-ship` start is one unguarded `git switch main && git pull`
and `uddyssey-goal` inherits it. It has no answer for a main with no
commit, no `origin`, a diverged main, or an existing branch for the
key; plan files are committed by a trailing paragraph while push mode
commits "the uncommitted work", sweeping in other tickets' queued
plans. Part of `2026-12-05-gotcha-round.md`.

## Steps

1. `skills/uddyssey-ship/SKILL.md`, start — "before branching": main
   has no commit, or there is no `origin` → stop and point at
   GUIDE's setup section. Ship never makes the first commit.
2. Same: replace `git pull` with `git fetch origin` then
   `git merge --ff-only origin/main`. Not a fast-forward → hard
   stop reporting ahead/behind; never merge, rebase or reset main.
   Ahead-only passes (unpushed `tickets/` commits are legitimate).
3. Same: after the fetch, look for a local or remote branch matching
   `*/<KEY>-*` (ticketless: exactly `*/<slug>`). Match → stop,
   show it with its last commit, offer to switch; never create a
   second.
4. Same: make the plan-file paragraph a numbered step — commit this
   ticket's plan file, by path, as the branch's first commit. Push
   mode: never `git add -A`; another ticket's plan file stays
   untracked.
5. Same: stacking. Branch from an unmerged branch only when the user
   names it. Merge mode stops when another unmerged branch is
   contained in this one ("merge that first").
6. `skills/uddyssey-goal/SKILL.md`, loop step 1: base is main unless
   the user named another; start's stops are goal stops (handoff).
7. `template/AGENTS.md`: second exception after the tickets one —
   the very first commit (install + setup) goes to main and is pushed
   by hand; in Commits, the foreign-plan rule; in workflow step 3,
   one sentence on stacking. `template/GUIDE.md`, setup: "commit on
   main, add the remote, push — a remote is required". `./sync.sh`.
8. New gates: `ship-start-stops-on-diverged-main.sh` (remote and
   local main each get a commit → no feature branch, local main sha
   unchanged), `ship-start-finds-existing-branch.sh` (remote has
   `feature/add-notes` → no second branch for that slug),
   `ship-push-leaves-other-plans.sh` (branch with work plus an
   untracked foreign plan → after the yes it is not in the pushed
   branch and still on disk).
9. `PLAN.md`: record it and close the matching open points.

## Decisions

All confirmed by the owner 2026-12-06:

- A repo with no remote is not supported: stated, and ship stops. A
  `Remote: none` setting would switch off two merge gates.
- Stacking is allowed when the user names the base: regular merges
  make it safe and real use needed it.
- Queued plans do not go straight to main; "committed with the
  branch's first commit" stands.

## Out of scope

- Unattended plan writing (`2026-12-06-intent.md`).
- Any bootstrap automation.

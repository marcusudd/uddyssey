---
name: uddyssey-ship
description: Take a ticket from branch to merged work on main — start the branch, push work, or merge into main through the safety gate. Use when someone wants to start on a ticket, push, or merge finished work — offer it when work on a ticket seems done.
---

# uddyssey-ship

The delivery wrapper around the workflow in AGENTS.md: ticket → branch →
main. Three modes, one skill — they share the gates below. Every mode
needs a ticket key; without a ticket, stop and offer the uddyssey-tickets skill
instead. Platform calls (ticket fetch, key rules):
`../uddyssey-ticket-platform/PLATFORM.md`.

In ticketless mode (`Ticket source: none` in `AGENTS.project.md`, see AGENTS.md)
there is no ticket and no platform call: every mode needs a plan file in
`plans/` instead, and its slug stands in for the key.

Offering uddyssey-ship — when work on a ticket branch seems done — is a
question; the user can decline.

## Gates

- **Check gate** — before anything is pushed or merged, run the uddyssey-check
  skill and stop on failure: report, don't fix. Only the user's explicit
  "push anyway" overrides a red check.
- **Confirmation gate** — show what is about to leave the machine
  (commit messages; in merge mode the diffstat, the commit list and the
  word "main"), plus "nothing was verified" when the check said `NONE`
  and every `PARKED` line it printed, and wait for a yes given at that
  moment — a standing "always do it" never counts. Committing locally is fine before the
  gate; push and merge happen only after it.

## start — begin work on a ticket

1. Fetch the ticket (platform file) and show its summary. Ticketless:
   show the plan file's header and Steps instead.
2. Before branching: main has no commit, or there is no `origin`
   remote → stop and point at the setup section of `GUIDE.md`. Ship
   never makes the first commit.
3. `git switch main`, `git fetch origin`, then
   `git merge --ff-only origin/main`. Not a fast-forward → hard stop:
   report how far main is ahead and behind
   (`git rev-list --left-right --count main...origin/main`) and leave
   it to the user. Never merge, rebase or reset main. Ahead only is
   fine — unpushed `tickets/` commits are legitimate.
4. Look for a branch that already exists for this ticket, local or
   remote: `git branch -a --list '*/<KEY>-*'` (ticketless: exactly
   `'*/<slug>'`). A match → stop, show it with its last commit
   (`git log -1 --oneline <branch>`) and offer to switch to it. Never
   create a second branch for the same ticket.
5. Branch off main: `feature/<KEY>-short-slug`, or `fix/` when the
   ticket is clearly a bug fix. The key stays uppercase — that is what
   links the branch and its commits to the ticket. Ticketless:
   `feature/<slug>` from the plan file's name. Branch from an unmerged
   branch instead of main only when the user names it as the base.
6. If this ticket's plan file in `plans/` is not yet committed, commit
   it by path (`git add plans/<file>`) as the branch's first commit.
   With local ticket files (`Ticket source: local`), that commit also
   sets the ticket's status to `doing`. Another ticket's plan file
   stays untracked — it goes with that ticket's branch.

## push — push the current branch

1. Check gate.
2. Commit the uncommitted work, following the commit rules in
   AGENTS.md (conventional commits). Propose a split into logical
   commits when the diff is clearly several changes; otherwise one
   commit. No ticket key in subjects — the branch name carries the
   link. Add files by path, never `git add -A`: another ticket's plan
   file in `plans/` stays untracked.
3. Confirmation gate, then push the current branch to origin.

Recommend a push when something is achieved — a plan step done, a plan
completed — never push unasked.

## merge — take the branch into main

Entered only when the user explicitly asks for it — never offered as a
default next step, never run from uddyssey-goal. Four gates, in order, no
exceptions — and the user's yes comes before main changes at all:

1. Check gate on the branch.
2. The branch is pushed and its latest CI run is green — verify
   remotely (`gh run list --branch <branch>` or the API). No CI signal,
   or a red run → stop and report.
3. `git switch main && git pull`. Another unmerged branch contained
   in this one (`git branch -a --no-merged main --merged <branch>`,
   apart from this branch itself) → stop: merge that first. Then the
   confirmation gate, while main is still untouched: show the diffstat
   (`git diff --stat main...<branch>`), the commit list
   (`git log --oneline main..<branch>`) and the word "main", and wait.
   When the diff touches `docs/intent.md`, name it separately, with
   the new entries quoted, before the yes.
   Only the user's yes, given at that moment, unlocks the rest — a no
   leaves main exactly as it was.
4. `git merge --no-ff <branch>` — with GitHub issues the merge message
   carries the closing keyword, see the platform file. The merge must
   be clean: any conflict
   is a hard stop — abort with `git merge --abort`, report, and never
   resolve conflicts yourself.
5. Write the outcome line into the ticket's plan file header
   ("Merged to main YYYY-MM-DD") — with local ticket files, also set
   the ticket's status to `done` — commit it on main, then
   `git push origin main`. With GitHub issues, check after the push
   that the issue closed and close it if not (platform file).

Merges are regular merges (no squash, no rebase): every branch commit
stays reachable from main, so old branches are always safe to delete —
that housekeeping is the user's own. `git log --first-parent main`
gives the one-line-per-plan view.

## Boundary

Ship ends when the push or merge result is reported. It never merges
without the four gates, never resolves conflicts, never force-pushes,
and never moves a Jira ticket's status — the team moves cards on the
board. A local ticket file's status line is the one exception: start
and merge keep it current, because no board exists to do it.

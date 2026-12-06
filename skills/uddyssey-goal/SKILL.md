---
name: uddyssey-goal
description: Drive a readied ticket's plan to a pushed branch in one run — branch, work the plan file's steps, check and commit after each, then push through uddyssey-ship's gates. Use when someone wants a ticket run to completion or asks for goal; the plan file must already exist in plans/.
---

# uddyssey-goal

The completion mode: once a ticket has a plan file in `plans/`
(usually from uddyssey-rubberduck), uddyssey-goal owns finishing it — branch to pushed
branch without stopping for input. It stops for decisions, never for
reassurance.

Needs a ticket key — or, in ticketless mode (`Ticket source: none` in `AGENTS.project.md`, see AGENTS.md),
a plan slug or plan file path. Without one, stop: a loose goal goes
through uddyssey-tickets (and uddyssey-grill-me) first — in ticketless mode through
uddyssey-grill-me and a plan file — uddyssey-goal is not a way around the workflow.
Find the plan file in `plans/` — files are named
`<YYYY-MM-DD>-<KEY>-<slug>.md` (ticketless: `<YYYY-MM-DD>-<slug>.md`);
the latest date for the key (or slug) wins. The
plan file is the only source uddyssey-goal reads the plan from — never the
ticket's description. No plan file → offer uddyssey-rubberduck
(`../uddyssey-rubberduck/SKILL.md`) and take over once the plan has landed.
Nobody there to answer → stop with a handoff; never write the plan
yourself.

## The loop

1. **Start** — uddyssey-ship's start mode (`../uddyssey-ship/SKILL.md`): branch off main,
   named with the ticket key (ticketless: the slug). The base is main
   unless the user named another branch. Commit the plan file first if it is
   uncommitted. Every stop in start mode is a goal stop (see Stopping).
2. **Work the plan's Steps, one by one** — delegate as in uddyssey-in-loop's
   Delegation section (`../uddyssey-in-loop/SKILL.md`). After each step, run
   uddyssey-check (`../uddyssey-check/SKILL.md`); when green, commit locally (commit
   rules in AGENTS.md). Red check → the fork in uddyssey-check's Boundary,
   routed without asking: cause known → fix inline; cause unknown →
   uddyssey-in-loop's Debugging discipline (red repro before fix). Either way
   the step is done only when the same check reruns green. Debugging
   stuck after honest attempts → stop.
3. **Push** — uddyssey-ship's push mode. Its gates stand: the check gate, and
   the confirmation gate on the commits is uddyssey-goal's one planned stop.
   Report the pushed branch and any deviations from the plan.

Goal ends at the pushed branch. Merging to main is never uddyssey-goal's move —
that is uddyssey-ship's merge mode, entered only when the user asks for it.

## Deviations

Plans rarely survive contact with the code. Goal may change the *how*,
never the *what*: a step already done, a file named differently, a
step that needs splitting — adapt, continue, note it in the final
report. Anything that needs a new decision — a different approach than
the plan's, work outside the ticket, a plan assumption that turns out
wrong — stop. A step that would change the project's intent
(`docs/intent.md`) is a stop too.

## Stopping

Every stop that isn't the exit writes a handoff
(`../uddyssey-handoff/SKILL.md`): exact state plus what blocks. Never a dead
session.

## Boundary

- Never bypass uddyssey-ship's gates — nothing is pushed without a green check
  and the user's yes on the commits.
- Never merge to main.
- Never touch ticket status — the team moves the cards.
- Never widen scope — new work discovered goes to uddyssey-tickets (ticketless:
  a new plan file), not into the branch.

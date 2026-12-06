Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

Overview of the gotcha round: eight plans, one branch, one goal run.
This file is the plan uddyssey-goal runs (slug `gotcha-round`). Each
step below is one detail plan in this folder; work its Steps in order,
then verify and commit before the next. The owner confirmed the
decisions in the detail plans on 2026-12-06.

Rules for the whole run:

- Edit skills in `skills/` only, then run `./sync.sh`. Generated
  copies under `template/.claude` need `git add -f`.
- This repo has no check of its own. A step is verified by the eval
  cases its plan names: `RUNS=1 evals/run.sh gate <case>`, one run
  at a time, never two eval runs at once.
- One commit per detail plan, in this repo's commit style. Each plan
  ends by recording its decision in `PLAN.md`.
- The branch's first commit holds all nine plan files of this round
  (this file and the eight it names), added by path.
- No private repo names, ticket keys or commit hashes from `notes/`
  in anything tracked.

## Steps

1. `2026-12-05-ci-full-check.md` — CI runs the same full check as a
   local run.
2. `2026-12-05-legacy-install.md` — a first re-install without a
   record keeps what it can't recognise.
3. `2026-12-05-green-means-verified.md` — "no checks ran" is red
   unless recorded, a dated park for a known-red step, mypy pinned.
   Do this before step 4–7: it changes the eval fixture.
4. `2026-12-05-ticket-numbers.md` — local ticket numbers can't
   collide silently.
5. `2026-12-05-ship-start.md` — ship start's preconditions, plan
   file by path, stacking.
6. `2026-12-06-intent.md`, steps 1–11 — uddyssey-onboard becomes
   uddyssey-intent: a frozen original intent with approved changes
   appended; the unattended-plan limit.
7. `2026-12-05-session-start.md` — greet repairs a missing rulebook
   and stops nagging about setup. After step 6: both edit greet.
8. `2026-12-05-verification.md`, steps 1–3 only — the `all` tier,
   the Codex single-turn gate, and the full three-run pass over
   everything above.
9. Push through uddyssey-ship's gates. Report deviations per plan.

## Decisions

- One branch for the round, not eight: the plans touch the same files
  (`uddyssey-greet`, `install.sh`, `template/AGENTS.md`,
  `evals/lib.sh`) and goal branches off main, so eight branches
  would stack or conflict.
- Order: mechanical fixes first, then behaviour changes, then the
  full eval pass last so it measures the final state.
- A detail plan whose decision the owner turned down is skipped, not
  reworked — a different approach is a new plan.

## Out of scope

- The live tests against GitHub and Jira (`verification.md` steps
  4–5): they touch real accounts and need the owner present.
- Writing this repo's own intent (`intent.md` step 12): it is an
  interview with the owner.
- Migrating any installed repo.
- Rewording or rewriting published commits.

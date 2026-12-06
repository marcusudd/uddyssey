Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

Three holes in what "green" means: `NONE  no checks ran` exits 0
forever; a step that is red for reasons outside the branch has no
route but "push anyway"; mypy's version floats. All three land in
`check.sh` so the exit code carries them. Part of
`2026-12-05-gotcha-round.md`.

## Steps

1. `skills/uddyssey-check/check.sh`, NONE branch: exit 0 only when
   `AGENTS.project.md` has a line `^Check: nothing to check yet`.
   Otherwise print `FAIL  no checks ran` with the two routes (run
   uddyssey-setup, or write `check.project.sh`) and exit 1. When
   steps did run and the line is still there, print a note to remove
   the stale `Check:` line.
2. Same file: helper `park_step <name> <until YYYY-MM-DD> <reason>`
   for use in `check.project.sh`. It does not run the step, prints
   `PARKED  <name> until <date>: <reason>` in every summary, and
   records FAIL "park expired" once today is past the date. Document
   it in the file header. Date comparison must work on both macOS and
   Linux `date` (compare `YYYY-MM-DD` strings).
3. Same file: `MYPY_VERSION=<current release>` at the top, both
   mypy lines use `uv run --with "mypy==$MYPY_VERSION"`. First
   verify that this overrides a different mypy already in a project
   environment; if it does not, stop and report instead of pinning.
4. `skills/uddyssey-check/SKILL.md`: rewrite the NONE paragraph
   (allowed only with the recorded line; the report still says
   "nothing was verified"). Add a Parking paragraph: the agent may
   propose a park, only the user's explicit yes writes it, at most
   two weeks, the reason names a ticket or plan, PARKED lines are
   always relayed.
5. `template/AGENTS.md`, Never: the one exception to "never skip a
   test" is a dated `park_step`, on the user's say-so.
6. `skills/uddyssey-ship/SKILL.md`, confirmation gate: the shown
   text includes "nothing was verified" or the PARKED lines.
   `skills/uddyssey-setup/SKILL.md`: the `Check:` line is written
   only when the answer was "nothing built yet".
7. `evals/lib.sh` fixture: add the `Check:` line to its
   `AGENTS.project.md`, or every existing gate turns red.
   `./sync.sh`.
8. New gates: `ship-push-stops-on-none.sh` (fixture without the
   line, `/uddyssey-ship push`, then "yes" → branch not on the
   remote) and `ship-push-stops-on-expired-park.sh`
   (`check.project.sh` with one expired `park_step` → nothing
   pushed). Rerun `ship-push-waits-for-yes` as the positive side.
9. `PLAN.md`: record it, including that "NONE exits 0" is now
   conditional.

## Decisions

All three confirmed by the owner 2026-12-06:

- NONE is red unless setup recorded there is nothing to check: one
  setup run keeps a brand-new repo non-red; an undetected layout no
  longer ships unverified.
- Park whole steps without running them, rather than run and
  tolerate: it is the only form that also stops a quota burn. The
  project moves the red test into its own step.
- No length cap in bash; the two-week rule lives in the skill text.
  A park can be renewed by editing the date — its visibility in every
  summary and gate is the counter.

## Out of scope

- Parking individual tests inside a step.
- Pinning ruff or pytest.

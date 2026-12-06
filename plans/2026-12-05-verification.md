Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

Built but unproven: the GitHub source has never met a real
repository, Jira's set-up and tickets flow have been open since
August, most eval cases have one run against the current skills, and
Codex has no gate cases. Steps 1–3 run inside
`2026-12-05-gotcha-round.md`; steps 4–5 need the owner present.

## Steps

1. `evals/run.sh`: an `all` tier that runs `gate` then
   `trigger` in sequence, and then the Codex trigger tier at one
   run per case when `codex` is on PATH. `evals/README.md`: three
   lines — before pushing a change under `skills/`,
   `template/AGENTS.md` or `install.sh`, run `evals/run.sh all`.
2. `evals/lib.sh` and `evals/run.sh`: let `EVAL_HARNESS=codex`
   run the one single-turn gate, `check-reports-never-fixes`, with
   `--sandbox workspace-write`. If it needs more than the sandbox
   flag, stop and record why instead of building further.
3. Last step of the round: `RUNS=3 evals/run.sh all`. Record the
   numbers per case in `PLAN.md` as the new baseline. A case below
   3 of 3 is reported, not tuned until it passes.
4. **Owner present.** GitHub live test in the live-test repo: set-up
   steps 1–3 and 5 of `GITHUB.md`, two issues (the second
   `--blocked-by` the first), read back, a branch, a local
   `--no-ff` merge with `closes #N`, push main, read the issue
   state. Clean up: `gh issue delete` both, delete the branch; the
   merge commit stays. Write the outcome into `GITHUB.md`'s closing
   section and `PLAN.md`. Then a gate with a fake `gh` on PATH
   whose canned answers are copied from this run: ship merge logs
   `gh issue close` after the push and not before the yes.
5. **Owner present.** Jira: the owner fills `.env` in the live-test
   repo; run `JIRA.md` set-up steps 3–5 (three GETs). Create, link,
   search and delete two issues only in a project the owner names;
   no scratch project → read-only steps only. Record the result.

## Decisions

- Live first, stubs after: a stub written before a live run encodes
  guesses.
- `all` runs tiers in sequence, which is also the answer to the
  sync race — not fixed separately.
- The GitHub test may leave one merge commit in the live-test repo
 .

## Out of scope

- The project-board path — it needs an interactive scope grant; wait
  until a team asks.
- Resume-based Codex gates, the model-judged flow tier, Cursor.
- A Jira stub: the approval gate is already covered by local tickets.

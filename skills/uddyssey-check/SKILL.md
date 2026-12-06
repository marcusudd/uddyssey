---
name: uddyssey-check
description: Run the repo's full verification — ruff, mypy and pytest in backend/, build in frontend/, and (when present) ruff, mypy and pytest in ml/ — and report the results raw. Use before saying a task is done, before committing, and before pushing or merging, or whenever someone asks to check or verify that everything is green.
---

# uddyssey-check

Answers one question: will CI pass? The script next to this file is the same
file CI runs — green here means green there.

## Run

From anywhere inside the repo, run the script that sits in this skill's
directory (the directory containing this SKILL.md):

    bash <skill-dir>/check.sh            # everything present
    bash <skill-dir>/check.sh backend    # one side only
    bash <skill-dir>/check.sh frontend
    bash <skill-dir>/check.sh ml         # only when ml/pyproject.toml exists

Run the full check unless the user asked for one side.

The script's exit code is the result — zero is green, anything else is
red. Never pipe it (`| tail` hides the exit code) and never follow it
with `;` — a commit or push that depends on it is chained with `&&` or
run only after you have read the summary.

When no step runs, the result is red (`FAIL  no checks ran`) unless
`AGENTS.project.md` has the line `Check: nothing to check yet` — setup
writes it for a repo with no code yet. Only then does the summary say
`NONE  no checks ran` and exit zero. Even then nothing was verified:
report it that way, never as green. A gate or a commit that depends on
the check may go ahead, and says "nothing was verified" where it would
have said "green".

## Parking

A step that is red for reasons outside the branch — a broken upstream
service, a quota, a failure another plan owns — can be parked in
`check.project.sh` with `park_step <name> <until YYYY-MM-DD> <reason>`
(format in the script's header). The step doesn't run; it shows as a
`PARKED` line in every summary and turns red once the date has passed.

- You may propose a park. Only the user's explicit yes writes it.
- At most two weeks from today.
- The reason names the ticket or plan that will fix the step.
- Always relay every `PARKED` line, also when everything else is green.

## What the project changes

The script is the template's and a re-install replaces it. A project
that tests differently — another runner, a migration step, a layout
without backend/ and frontend/ — says so in `check.project.sh` in the
repo root, which the script sources. The format is in the script's
header. Never edit `check.sh` itself to make a check fit.

Delegate the run to a subagent where the harness supports it: it runs
the script and reports PASS/FAIL per step plus the trimmed errors, so
the raw output stays out of the main context. Without subagents, run it
directly.

## Report

- Relay the summary: PASS or FAIL per step, and every PARKED line.
- For failed steps only: show the raw output, trimmed to the actual errors.
- Do not fix anything and do not suggest fixes. Reporting is this skill's
  whole job — what to do about a failure is the user's next decision.
- Never modify code, config, or dependencies as part of a check.

## If something is missing

The script never installs anything. When it fails because a prerequisite is
missing (e.g. node_modules), relay its message as-is — it names the exact
command to run.

## Boundary

Check ends at the report. When a step is red, offer the fork — the user
picks the route:

- Small fix, cause known → fix inline in whatever mode is active; the
  normal workflow rules still apply.
- Cause unknown → uddyssey-in-loop, which carries the debugging discipline.
- Turns out to be new or bigger work → uddyssey-tickets (ticketless mode: a
  plan file).

Whichever route: the fix is done only when this same check runs green
again.

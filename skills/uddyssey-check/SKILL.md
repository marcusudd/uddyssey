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

Delegate the run to a subagent where the harness supports it: it runs
the script and reports PASS/FAIL per step plus the trimmed errors, so
the raw output stays out of the main context. Without subagents, run it
directly.

## Report

- Relay the summary: PASS or FAIL per step.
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

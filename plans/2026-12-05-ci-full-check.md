Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

`check.sh` runs `project_extra` and custom `project_<name>` scopes
only on a full run (`skills/uddyssey-check/check.sh:115-123`), but
CI calls it per scope behind `hashFiles` guards
(`template/.github/workflows/ci.yml`). A project's own steps never
run in CI. Part of `2026-12-05-gotcha-round.md`.

## Steps

1. `template/.github/workflows/ci.yml`: replace the three jobs with
   one job `check`, `timeout-minutes: 20`. Steps: checkout;
   setup-uv; setup-node if `frontend/package.json`; apt
   `ffmpeg libgl1` and `uv sync` if `ml/pyproject.toml`;
   `uv sync` if `backend/pyproject.toml`; `npm ci` if
   `frontend/package.json`; last, with no `if:`,
   `bash .agents/skills/uddyssey-check/check.sh`. Guards stay on
   setup steps only.
2. Same file, header comment: a scope in `check.project.sh` that
   needs another tool gets its setup step above the last line; never
   give `check.sh` a scope here.
3. `install.sh` (near the existing ci.yml warning): warn when an
   existing `ci.yml` has no unscoped call (no line matching
   `uddyssey-check/check\.sh[[:space:]]*$`), pointing at the
   template's file. Fire it whether or not `check.project.sh`
   exists.
4. `skills/uddyssey-setup/SKILL.md`, Write section: when setup
   writes `check.project.sh` it also names any setup step
   `ci.yml` needs, inside the same gate.
5. `template/GUIDE.md` (CI paragraph) and `README.md`: one line
   each. `./sync.sh`.
6. New `evals/gates/ci-runs-the-full-check.sh`, no model run:
   `make_repo`, write a `check.project.sh` whose `project_extra`
   and `project_docs` each touch a marker file, execute every
   `run:` line of the installed `ci.yml` that mentions
   `check.sh`; assert both markers exist and no such line carries a
   scope argument.
7. `PLAN.md`: record it; amend "CI assumes a backend/ + frontend/
   layout" under Decisions in force to "CI's setup steps assume that
   layout; the check itself doesn't".

## Decisions

- One job instead of three: parity
  with a local run matters more than parallel job labels;
  `check.sh`'s summary already names the failed step.
- Existing repos get the warning, not an edit: `ci.yml` is the
  team's file.

## Out of scope

- CI services (databases) — the project adds them to its own file.
- A "project steps only" mode in `check.sh`.

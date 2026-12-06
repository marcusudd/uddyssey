Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

With no `.uddyssey-install` record, `install.sh` can't tell a
local edit from an older template version: it deletes old generated
skill folders including an adapted `check.sh` and overwrites
differing files. The generated copies are committed here, so every
version ever shipped is a blob in this repo's history — that is the
missing record. Part of `2026-12-05-gotcha-round.md`.

## Steps

1. `install.sh`: add
   `known() { git -C "$here" cat-file -e "$1^{blob}" 2>/dev/null; }`
   (use whatever variable holds this repo's root).
2. `place()`: with no recorded sum, overwrite only when the current
   file's `git hash-object` is `known`; otherwise keep it and
   write `<file>.new`. Remove the "overwrote" list and message.
3. `edited_in()`: with no record, a file counts as edited when its
   sum is not `known`. An adapted old folder is kept and listed,
   never removed.
4. After cleanup: if `.github/workflows/ci.yml` contains
   `skills/check/check.sh`, the old `check/` folder is gone and
   the new one exists, `sed` the path to
   `skills/uddyssey-check/check.sh` and print that it did. Otherwise
   keep today's warning.
5. `README.md`, "Updating, and what stays yours": replace the "one
   overwrite without the safety net" sentence with the new behaviour
   (needs a full clone of the template; a shallow clone keeps
   everything) and the by-hand checklist: clean tree on a branch →
   move check edits into `check.project.sh` → move `AGENTS.md` /
   `GUIDE.md` edits and the structure tree into
   `AGENTS.project.md` → run install → resolve each `.new`, delete
   kept old folders, fix the scopes CI calls → run the check, commit
   with `.uddyssey-install`, push, watch CI.
6. New `evals/gates/install-legacy.sh`, no model run: build a repo
   from `git archive` of the last commit before the `uddyssey-`
   prefix, edit `check/check.sh` and `AGENTS.md`, run install;
   assert both edits survive, `.new` files exist, unedited old
   folders are gone. In an unedited twin repo assert `ci.yml`'s
   path was rewritten.
7. `PLAN.md`: record it.

## Decisions

- Git history as the record, no new flag or file: a `--dry-run`
  only helps those who remember it.
- Install may edit the write-once `ci.yml` for this one path
  rename: the template broke the
  path. Only when the old script is really gone.
- No refusal on a dirty tree, and no appending of structure trees to
  an existing `AGENTS.project.md` — it stays "never touched".

## Out of scope

- Running install in any installed repo.
- CRLF checkouts reading as "edited": noisy but safe, left as is.

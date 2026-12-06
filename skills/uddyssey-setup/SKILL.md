---
name: uddyssey-setup
description: Set a project up for these skills — a short questionnaire about where tickets live, how the repo is laid out and what counts as green, written into AGENTS.project.md and verified. Use right after the template is installed, when uddyssey-greet reports that setup hasn't been run, or when someone asks to set up the project or to change its ticket source, layout or check.
---

# uddyssey-setup

The skills are the same in every repo; this is where one repo says how
it differs. Five questions, one file of answers, then proof that the
answers work.

Everything lands in `AGENTS.project.md` in the repo root — the file the
installer never overwrites. Secrets go in `.env` and nowhere else.
Write down what the user answered, not what you came across on the way:
no account names, emails, tokens or URLs. A board is recorded by its
title, a Jira project by nothing at all (its key is in `.env`).

## Look first

Before asking anything, read what is already there, so every question
comes with a recommendation that fits this repo:

- `AGENTS.project.md` — earlier answers. On a re-run, show them and ask
  only which ones to change.
- The remote (`git remote -v`), whether `gh auth status` passes, whether
  `.env` exists — which ticket sources are within reach.
- Top-level folders and manifests (`pyproject.toml`, `package.json`, a
  test folder) — what layout this is and how it is tested.

## Ask

One numbered round, each question with a recommended answer and a
one-line reason, in the user's language:

1. **Where do tickets live?**
   - `jira` — the team already works from a Jira board. Needs an API
     token per person in `.env`.
   - `github` — issues in this repo's GitHub repository, optionally on
     a project board. Needs the `gh` CLI logged in.
   - `local` — markdown files in `tickets/`. Needs nothing; the
     recommendation when neither of the others is already in use.

   If `AGENTS.project.md` already says `Ticket source: none`, that is a
   deliberate choice — leave it unless the user asks to change it.
2. **How is the repo laid out?** The default `backend/` + `frontend/`
   (FastAPI + React), another layout, or nothing built yet.
3. **What proves it works?** Skip when the layout is the default. For
   another layout: the exact commands for lint, types, tests and build,
   and the folder each runs in.
4. **Which language for commits and docs?**
5. **Commit style?** Conventional commits (`feat: …`, the default) or
   plain imperative subjects without a prefix.

Follow-up questions belong to the ticket source and are in its
reference (a key prefix for local files, a board for GitHub).

## Gate

Show exactly what is about to be written — the lines for
`AGENTS.project.md`, and `check.project.sh` in full when there is one —
and wait for a yes. Nothing is written before it.

## Write

`AGENTS.project.md`, keeping everything else in the file as it is:

    Ticket source: local
    Ticket prefix: ABC          (local only)
    Ticket board: <title>       (github only, when a board is used)
    Language: English
    Commit style: conventional
    Setup: done 2026-01-31

Another layout than the default also replaces the file's "Project
structure" section with this repo's real tree, and writes
`check.project.sh` in the repo root — the format is in the header of
`../uddyssey-check/check.sh`: one function per scope, each calling
`run_step <name> <dir> <command...>`. Never edit `check.sh` itself.
CI runs the same full check, so name any setup step a scope needs in
`.github/workflows/ci.yml` (a tool to install, a `uv sync` in another
folder) and show it at the gate with `check.project.sh`.

Nothing built yet: leave the structure section as the starter has it,
add the line `Check: nothing to check yet` under the setup line, and
say that the check will have nothing to run until there is code. Write
that line for this answer only — on any other layout, a check that runs
nothing is red, as it should be.

## Verify

1. **The ticket source.** Open `../uddyssey-ticket-platform/PLATFORM.md`,
   follow it to the reference for the chosen source, and run its
   "Set up" section step by step. A step that fails is reported with
   what the user has to do; setup is not done until it passes.
2. **The check.** Run uddyssey-check. It has to run real steps and come
   back green — or, for "nothing built yet", say `NONE  no checks ran`.
   If it is red, report it — a red check is the project's state, not a
   setup failure — and still finish. `FAIL  no checks ran` on another
   layout means `check.project.sh` doesn't reach the code; say so.

Only then write the `Setup: done <date>` line.

When `docs/intent.md` is missing, offer uddyssey-intent
(`../uddyssey-intent/SKILL.md`) in one line — an offer, not a step of
setup.

## Boundary

- No application code, no scaffolding of `backend/` or `frontend/` —
  setup records and verifies, it doesn't build.
- Never commits. End by listing the files it wrote and saying they need
  committing.
- Never creates or changes anything on a ticket platform; the set-up
  steps are read-only.

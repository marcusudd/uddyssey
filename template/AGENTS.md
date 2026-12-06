# How we work in this repo

Read this before making changes. Applies to humans and AI agents alike.

New here? `GUIDE.md` is the friendlier map — setup per tool, the workflow
end to end, and what each skill does. This file is the rulebook it points
back to.

## Session start

Agents: at session start, use the uddyssey-greet skill before anything else — it
reads the latest handoff and git state and tells you where things
stand. When the session is winding down, offer the uddyssey-handoff skill.

This repo's skills live in `.claude/skills/` (`.agents/skills/` for Codex
and Cursor). If a personally installed skill shares a name with one of
them, the repo's copy governs — read it from that path instead.

## Project settings

Project-specific rules and settings live in `AGENTS.project.md` in the
repo root — read it right after this file. The installer writes a
starter once and never touches it again, so what's written there
survives a reinstall. Where it conflicts with this file, it wins for
this project.

The uddyssey-setup skill fills it in with a short questionnaire and
checks that the answers work — run it once after the template is
installed. What the skills read from it:

- `Ticket source: jira` — the default, also when the file or the line
  is missing.
- `Ticket source: github` — tickets are issues in this repo's GitHub
  repository, keyed by issue number. `Ticket board: <title>` puts new
  issues on that project board.
- `Ticket source: local` — tickets are markdown files in `tickets/`,
  named `<KEY>-<slug>.md`. Same workflow as Jira, no account needed.
  `Ticket prefix: ABC` sets the key prefix (default `T`).
- `Ticket source: none` — ticketless mode, below.
- `Language:` — the language for commit messages and docs.
- `Commit style: imperative` — plain imperative subjects with no
  `type:` prefix, instead of the conventional commits under Commits.
- `Setup: not run` — the starter's line; uddyssey-greet offers setup
  while it's there. uddyssey-setup replaces it with `Setup: done <date>`;
  `Setup: by hand` means the file was filled in by hand, and the offer
  stops.

## Intent

What the project is for lives in `docs/intent.md`, committed. Its
`## Original intent` is frozen; a change of direction or scope is a new
dated entry under `## Changes`, appended only on the user's yes and
committed on its own (agents: the uddyssey-intent skill). Every plan
file states how it relates to the intent — `Intent: fits`,
`Intent: changes it — <how>`, or `Intent: none recorded`.

## Ticketless mode

For solo projects without Jira. The workflow below stays the same —
grill, plan file, branch, check after each step, uddyssey-ship's gates — minus
the ticket:

- No Jira calls and no uddyssey-tickets skill. Work starts with a grill
  (uddyssey-grill-me) or uddyssey-rubberduck on a loose description and lands as a
  plan file.
- Plan files: `plans/<YYYY-MM-DD>-<slug>.md`, header `Ticket: none`.
  The slug stands in for the ticket key everywhere a skill asks for one.
- Branches: `feature/<slug>` or `fix/<slug>`.
- Work discovered along the way becomes a new plan file, not a ticket.

## Workflow: ticket → plan → branch → main

1. Every change starts with a ticket in the backlog — a Jira issue, a
   GitHub issue or a file in `tickets/`, whichever the ticket source
   says (agents: the
   uddyssey-tickets skill drafts and creates them; Jira needs
   credentials, see `.env.example`).
2. Ticket not fully thought through? Optional: run uddyssey-rubberduck first — the
   uddyssey-rubberduck skill researches the codebase, settles the open decisions
   with you and lands them as a dated plan file in `plans/` before any
   branch is cut. The ticket keeps the what and why; the plan file owns
   the how. Plan files are committed (with the branch's first commit)
   and stay as history — a re-grill writes a new dated file.
3. Branch off main, named after the ticket's key. The key must be in
   the branch name and uppercase — that is what links the commits
   to the ticket (and how Jira finds them): `feature/PROJ-123-short-description` or
   `fix/PROJ-123-short-description` (e.g. `feature/PROJ-123-login-endpoint`).
   (Agents: the uddyssey-ship skill's start mode creates the branch.)
   Branch off another unmerged branch only when you name it as the
   base; that branch then merges to main first.
4. Work the plan. Agents commit to the branch automatically after each
   green check (`/uddyssey-check` if you use an agent, otherwise
   `bash .agents/skills/uddyssey-check/check.sh` — CI runs the same script on
   every branch push). The script's exit code decides: chain the commit
   with `&&` or read the summary first, never `check.sh; git commit`
   and never pipe the script. Pushes to the branch are proposed — when a plan
   step or the plan is done — and always check-gated.
5. Merging to main happens only through the uddyssey-ship skill's merge mode,
   only when you explicitly ask for it, and only through its gate:
   local check green, branch CI green, your yes with the diff in front
   of you — before main changes at all — and a clean merge (any
   conflict stops the run). Merges
   are regular merges — no squash, so branch history stays reachable
   from main and old branches are always safe to delete. Never push to
   main by hand. No PRs — CI on every branch push replaces them.
   One exception to "main only through merge mode": a commit that
   holds nothing but local ticket files under `tickets/` goes straight
   to main and is pushed, on the yes that created the tickets, so the
   backlog never lives on a feature branch or one machine. A second
   exception: the very first commit (the template install and setup)
   goes to main and is pushed by hand — there is no main to merge into
   yet, and ship needs a commit and an `origin` before it starts.

In ticketless mode, steps 1 and 3 change as described above.

Once a ticket's plan file exists, agents can run steps 3–4 in one go:
the uddyssey-goal skill branches, works the plan with a check and a commit after
each step, then pushes the branch through uddyssey-ship's normal gates —
stopping only when a real decision comes up. Merging to main stays
yours, always.

Stopping mid-ticket? Agents: the uddyssey-handoff skill saves the session state to
`handoffs/` (gitignored) so the next session can resume where you left off.

Hit a question the codebase can't answer — library behavior, API facts,
what a spec says? Agents: the uddyssey-research skill sends a background agent to
primary sources and saves the answer as a note in `research/`, keeping
your main session's context lean.

## Commits

- One logical change per commit
- Conventional commits: `<type>: <subject>` where type is one of `feat`,
  `fix`, `docs`, `refactor`, `test`, `chore`. A scope (`feat(auth): ...`)
  is allowed, never required.
- Subject: imperative mood, lowercase after the colon, hard limit 72
  chars, no period, no emojis
- No ticket key in the subject — the branch name carries the ticket link
- Add files by path, never `git add -A`. Another ticket's plan file in
  `plans/` stays untracked until that ticket's branch commits it
- Body only when the why isn't obvious from the diff
- No AI attribution (`Co-Authored-By: Claude`, "Generated with", etc.)
- Never `--no-verify`, never force-push shared branches

## Gotchas

A trap that cost real time goes into `docs/gotcha/<category>.md`, in the
same commit as the fix — what happened, not only what to do. One file
per category, lowercase ASCII names; add a file when none fits. Read the
folder before you start on an area you haven't touched, and when
something fails without an obvious cause. The conventions are in
`docs/gotcha/README.md`.

## Feedback on this setup

When a skill, this file, the check script or CI gets in the way — it
misfires, you work around it, you edit it locally, or it lacks something
the work needed — propose one line for `docs/uddyssey-feedback.md` and
add it once the user says yes: date, which part, what happened. Keep
project detail out of it.

Never raise it in the same message as a gate question (a push, a merge,
creating tickets) — a "yes" must have one meaning. Bring it up once the
gate is settled, or at the handoff.

## Project structure

Where files go is this project's call, not the template's: the trees
are in `AGENTS.project.md` under "Project structure". When you're unsure
where something belongs, that section decides, not taste. If it's
missing, ask before inventing a layout.

## Code style

Backend (FastAPI / Python):
- async/await throughout — no blocking calls inside async functions
- Type hints on all signatures; `X | None`, `list[str]` — modern syntax
- Services never import from `fastapi`; routers convert exceptions to
  `HTTPException`
- Ruff is the source of truth for formatting (line length 88)

Frontend (React / Tailwind):
- Function components only, one component per file, hooks at the top
- Tailwind utility classes inline — no CSS modules or styled-components
- API calls in `api/` files, not inline in components
- No `console.log` in committed code

## Never

- Never commit `.env`, credentials, `*.pem` or anything secret
- Never skip or disable a test to make CI pass — fix it or delete it
  deliberately. The one exception is a dated `park_step` in
  `check.project.sh`, written only on the user's say-so (see the
  uddyssey-check skill)
- Never edit applied migration files — create a new migration
- Never edit `## Original intent` in `docs/intent.md` — a change is a
  new entry under `## Changes`

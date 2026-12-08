# Uddyssey ⛵

![Uddyssey: thought comes before code. Every change sails from idea through grill, ticket, plan, branch and check to main.](assets/social-preview.png)

A way of working for AI-assisted coding — and the setup that enforces it.
Thought comes before code: an idea is questioned until it holds, becomes a
ticket, gets a plan, and only then touches a branch. The skills in this
repo make your agent follow that road, whichever tool you or your
teammates use — Claude Code, OpenAI Codex or Cursor.

It was built for one group project, but nothing in it is specific to one.
If you're starting out with AI-coding and want structure from day one —
guardrails, a workflow, an agent that asks before it assumes — install
this into your repo and everyone who clones gets the same setup. No
per-person configuration.

The name is a nod to the Odyssey: every ticket is a small voyage, and
`main` is Ithaca 🏝️ — nothing lands there without passing the gates.

## Why every skill exists twice

A skill is one markdown file: `SKILL.md`, with `name` and `description` in
the frontmatter. All three tools read that same format — they just don't
look in the same folder.

| Tool | Where it looks for skills |
|---|---|
| Claude Code | `.claude/skills/`, and nowhere else |
| Codex | `.agents/skills/` (its primary path), also `.codex/skills/` |
| Cursor | `.agents/skills/` and `.cursor/skills/`, plus `.claude/skills/` for compatibility |

Claude Code is the one that won't look outside its own folder, so two
generated copies is the floor, not a workaround. Write the skill once in
`skills/`, run `./sync.sh`, and both copies are rebuilt from it.

Paths confirmed against Codex's and Cursor's own documentation on
2026-09-01. Since 2026-12-05 the evals also run the trigger tier
through Codex, and the skills fire there on their descriptions alone
(26 of 26 on 2026-12-06, one run per case). The gate tier runs on
Claude Code only. Cursor hasn't been run at all.

## Layout

```
skills/        Source for all skills — the only place you edit one.
               skills/<name>/SKILL.md, plus any files it bundles.
template/      Exactly what lands in the target repo root:
  AGENTS.md                 how we work — read by all three tools
  GUIDE.md                  the team's how-to: setup per tool, the
                            workflow, what each skill does
  .claude/skills/           generated copy, read by Claude Code
  .agents/skills/           generated copy, read by Codex and Cursor
  .github/                  CI (ruff + pytest, frontend build) on every push
  plans/                    dated plan files, one per readied ticket
  .env.example              Jira credentials, when tickets live in Jira
  .gitignore                merged into the target's own on install
  .pre-commit-config.yaml   local ruff hooks
starters/      Written into the target once, never overwritten:
               AGENTS.project.md (project structure, ticket source)
evals/         Trigger and gate evals for the skills — see evals/README.md
sync.sh        skills/ → the two generated skill folders
install.sh     template/ → a target repo
```

Working files for this repo itself, not shipped anywhere: `PLAN.md`
(backlog, decisions, open points — read it before planning work),
`CLAUDE.md` (how agents should behave in *this* repo), and two gitignored
folders — `research/` (notes from background agents) and `handoffs/`
(session state).

## Install into your repo (once, by one person)

```bash
./install.sh /path/to/your-repo
```

Then in that repo: review with `git status`, and ask your agent to run
`uddyssey-setup`. It asks where tickets live — Jira, GitHub issues, or
markdown files in `tickets/` — how the repo is laid out and what proves
it works, writes the answers to `AGENTS.project.md` and checks them.
Commit, push. Everyone else gets everything on clone.

Every skill is named `uddyssey-<something>` so it doesn't clash with a
tool's built-in skills. The install still warns if a skill on your machine
has the exact same name as one of this repo's — a same-named skill can
shadow ours completely. Rename or remove your copy.

### Updating, and what stays yours

Running it again is how a repo gets a newer version of the template. It
won't run over what the team has made its own:

| File | What install does |
|---|---|
| Skills, `AGENTS.md`, `GUIDE.md` | Updated. If you edited one, yours is kept and the new version lands next to it as `<file>.new`. |
| `AGENTS.project.md` | A starter the first time (project structure, ticket source). Never touched again. |
| `check.project.sh` | Never written. Create it to change what "green" means here — another test runner, a migration step, a layout that isn't backend/ + frontend/. The format is in the header of `check.sh`. |
| `.github/workflows/ci.yml`, `.env.example` | Written once. Add your database or system packages to the CI file freely. CI runs the full `check.sh`, `check.project.sh` included; install warns when an older CI file runs it per scope. |
| `docs/uddyssey-feedback.md` | Written once, then yours. |
| `.gitignore` | Merged. |
| Old skill folders, a `CLAUDE.md` that only says `@AGENTS.md` | Removed. Claude Code reads `AGENTS.md` directly since v2.1.277, and only while no `CLAUDE.md` exists. |

Install knows what you edited from `.uddyssey-install`, a list of
checksums it writes into the target — commit it. A repo installed before
that file existed has no record, so install checks each file against
every version this repo's history holds: a match is updated, anything
else is kept as edited, with the new version as `<file>.new`. That
needs a full clone of the template; from a shallow clone nothing
matches and everything is kept.

Moving such a repo over by hand:

1. Start from a clean tree on a branch.
2. Move your edits to `check.sh` into `check.project.sh`.
3. Move your `AGENTS.md` / `GUIDE.md` edits and the project structure
   tree into `AGENTS.project.md`.
4. Run install.
5. Resolve each `.new`, delete the old skill folders install kept, and
   fix the scopes CI calls.
6. Run the check, commit with `.uddyssey-install`, push, and watch CI.

Optional per machine: `uv tool install pre-commit`, then `pre-commit install`
in the target repo.

## The voyage, step by step 🧭

Once installed, every change follows the same road. Each step is a skill —
ask your agent for it by name.

1. **Set up, once per person** 🗺️ — copy `.env.example` to `.env` and fill
   in your Jira credentials and run `gh auth login`. Once per project,
   `uddyssey-intent` writes down what the project is for, so plans can
   be held up against it.
2. **Sharpen the idea** — `uddyssey-grill-me` asks you rounds of questions until
   nothing is left vague. No building yet.
3. **Make it a ticket** — `uddyssey-tickets` drafts it and creates it in Jira after
   your approval. Every change starts with a ticket.
4. **Plan it** 🦆 — `uddyssey-rubberduck` researches the code, asks only what the
   code can't answer, and writes a dated plan file in `plans/`. The ticket
   keeps the what and why; the plan owns the how.
5. **Set sail** ⛵ — `uddyssey-ship start` cuts the branch, named with the ticket
   key so Jira links the commits.
6. **Do the work** — hands-on with `uddyssey-in-loop`, or unattended with `uddyssey-goal`,
   which works the plan step by step and commits after each green check.
7. **Prove it** — `uddyssey-check` runs the same linters and tests CI runs. Green
   here means green there.
8. **Push** 🌊 — `uddyssey-ship push` shows you the commits, then pushes the
   branch. CI runs on every push.
9. **Come home** 🏝️ — `uddyssey-ship merge` takes the branch into `main`, only
   when you explicitly ask, and only through its four gates: local check
   green, branch CI green, your yes with the diff in front of you, and a
   clean merge.

Bracketing every session: `uddyssey-greet` at the start tells you where things
stand, `uddyssey-handoff` at the end writes down where you stopped. The installed
`GUIDE.md` tells the same story in more detail, and `AGENTS.md` is the
rulebook behind it.

## Adding or changing a skill

1. Create or edit `skills/<name>/SKILL.md`. Frontmatter needs `name` and
   `description`; keep to those two and the file stays portable across all
   three tools. Extra files (`references/`, a script) sit next to it.
2. Run `./sync.sh` — regenerates both copies in `template/`.
3. Run `./install.sh /path/to/your-repo` and commit there.

New skills get a grill session first: rounds of questions until nothing is
left assumed, then build. See `PLAN.md` for what's decided and why.

Never edit the copies under `template/.claude/skills/` or
`template/.agents/skills/` — they're overwritten on every sync, and each
file carries a marker saying so.

# The agent guide

This repo ships a set of **skills** — small instruction files your AI agent
reads so that everyone on the team works the same way, whatever tool they
use. This page is the map: how to set it up, what the workflow is, and
which skill to reach for when.

`AGENTS.md` is the rulebook (how we commit, where files go). This is the
how-to.

---

## 1. Setup

### Once per project, by one person

The template is already installed if you can see this file. One thing
is left:

- **Ask your agent to run `uddyssey-setup`.** It asks five questions —
  where tickets live (Jira, GitHub issues, or markdown files in
  `tickets/`), how the repo is laid out, what proves it works, which
  language you write in, and the commit style — writes the answers to
  `AGENTS.project.md`, and checks that they work. Commit the result
  on main, add the remote and push — a remote is required: ship
  won't start a branch without a commit on main and an `origin`.
- **Optional: ask your agent to run `uddyssey-intent`.** It asks four
  questions — what the project is, who it is for, what it is not, what
  "done" looks like — and writes the answers to `docs/intent.md`.
  That original stays frozen; a later change of direction is added
  under it, on your yes. Plans are checked against it.
- **Jira only:** switch on the Jira–GitHub integration at the org
  level. Without it, branch names don't link commits to tickets.

There are no PRs and no branch protection in this workflow — main is
guarded by the uddyssey-ship skill's merge gate instead (see the workflow below).

### Once per person, after you clone

Three steps. The first two take a minute; skip them and your first ticket
command fails.

1. **Jira credentials** — skip this if the project's tickets are
   GitHub issues or local files. `cp .env.example .env`, then fill in
   the four values. The token comes from
   <https://id.atlassian.com/manage-profile/security/api-tokens>.
   `.env` is gitignored — never commit it.
2. **GitHub CLI.** `gh auth login`. Ship's merge mode uses it to
   verify the branch's CI run is green before anything reaches main,
   and it is how tickets are read and created when they are GitHub
   issues.
3. **Optional:** `uv tool install pre-commit && pre-commit install` for
   local lint hooks.

You also need `uv` (backend) and Node 22 (frontend) on your machine — the
same tools CI uses.

### Making it fit this project

The skills and `AGENTS.md` come from a template and get replaced when
someone re-installs it. What's specific to this repo goes in files the
install never overwrites:

- **`AGENTS.project.md`** — where files go, any rule of your own, and
  the ticket source: `jira` (default), `local` for tickets as markdown
  files in `tickets/` with no account needed, or `none` for no tickets
  at all. It wins over `AGENTS.md` where they disagree.
- **`check.project.sh`** — what "green" means here, if it isn't the
  default (uv + ruff + mypy + pytest in `backend/`, a build in
  `frontend/`). Another test runner, a migration before the tests, a
  repo with a different layout: define it there. The header of
  `.agents/skills/uddyssey-check/check.sh` shows the format.
- **`.github/workflows/ci.yml`** — yours after the first install. A
  database service or a system package the tests need goes here.
  Its last step runs the full `check.sh`, so CI checks what you check.

Don't edit the skill files or `check.sh` directly. If you do, the next
install keeps your version and puts the new one beside it as `.new` —
safe, but then you merge by hand every time.

### Per tool

| Tool | What it reads | What you do |
|---|---|---|
| **Claude Code** | `AGENTS.md` at the repo root, skills in `.claude/skills/` | Be on v2.1.281 or later (`claude --version`). |
| **Codex** | `AGENTS.md` at the repo root, skills in `.agents/skills/` | Nothing to configure. |
| **Cursor** | `AGENTS.md`, skills in `.agents/skills/` | Nothing to configure. |

`SKILL.md` is an open format all three tools implement — the same file
works everywhere, only the folder they look in differs. That's why the
repo ships two copies of every skill: Claude Code reads `.claude/skills/`
and nothing else, Codex reads `.agents/skills/`, and Cursor reads both.

Three honest caveats:

- **Only Claude Code has been run end to end.** The paths above come from
  Codex's and Cursor's own docs, but nobody has watched a skill fire in
  those two yet. If one doesn't trigger, point your tool at the file
  directly: "read `.agents/skills/uddyssey-ship/SKILL.md` and follow it."
- **Personal skills can hide the repo's.** Every skill here is named
  `uddyssey-<something>` so it doesn't clash with a tool's built-in skills
  or with your own. If you still have a personal skill with the exact
  same name, it may shadow this repo's copy completely. The repo's copy
  governs — rename or remove your personal one.
- **A `CLAUDE.md` switches `AGENTS.md` off in Claude Code.** Claude Code
  reads `AGENTS.md` only while there is no `CLAUDE.md` or
  `CLAUDE.local.md` in the repo or above it. If you keep a personal
  `CLAUDE.local.md`, put the line `@AGENTS.md` in it, or the rulebook
  and the session-start greeting silently disappear for you.

---

## 2. The workflow

Every change follows the same road:

```
   idea  →  uddyssey-grill-me  →  uddyssey-tickets  →  [ uddyssey-rubberduck → plan file ]
                                                                  ↓
                                                         uddyssey-ship start
                                                                  ↓
                                                              the work
                                              (uddyssey-in-loop or uddyssey-goal)
                                                                  ↓
   uddyssey-handoff  ←  uddyssey-ship merge  ←  uddyssey-ship push  ←  uddyssey-check
                        (only when you ask)
```

Two skills run *inside* others rather than beside them: uddyssey-grill-me powers
uddyssey-rubberduck's question rounds, and uddyssey-ship's start/push/merge modes are what
uddyssey-goal calls at its edges. If two skills feel like they do the same thing,
that is usually why.

In words:

1. **An idea gets sharpened before it becomes work.** `uddyssey-grill-me` asks you
   the questions you skipped.
2. **`uddyssey-tickets` turns the settled plan into Jira tickets.** Nothing is
   created until you approve the exact wording. Jira is the only ticket
   source — we don't use GitHub issues.
3. **If a ticket is vague, `uddyssey-rubberduck` makes it ready** before any branch
   exists: it researches the code, asks only what the code can't answer,
   and lands the outcome as a dated plan file in `plans/` — the ticket
   keeps the what and why, the file owns the how.
4. **`uddyssey-ship start` creates the branch**, named with the Jira key in
   uppercase (`feature/PROJ-123-csv-export`). That key is what links your
   commits to the ticket — get it wrong and the link silently never
   happens.
5. **Do the work.** Either hands-on (`uddyssey-in-loop` when you're exploring) or
   unattended (`uddyssey-goal`, if the ticket already has a plan file). Agents
   commit to the branch automatically after each green check.
6. **`uddyssey-check` before you claim anything works.** It runs the same script CI
   runs, so green here means green there.
7. **`uddyssey-ship push` gets the branch to origin.** Proposed when something is
   achieved, always check-gated — and you see the commits before anything
   leaves your machine. CI runs on every branch push.
8. **`uddyssey-ship merge` takes it into main — only when you ask.** Four gates,
   all mandatory: local check green, branch CI green, your yes with the
   diff on screen — given before main changes at all — and a clean
   merge (any conflict stops it). Regular merges, no squash — old
   branches stay safe to delete.

Bracketing all of it: **`uddyssey-greet`** at the start of a session tells you where
things stand, **`uddyssey-handoff`** at the end writes down where you stopped.
**`uddyssey-research`** can be called at any point for an outside fact, and
**`uddyssey-explain`** whenever an answer didn't land. A trap that cost you real
time goes into `docs/gotcha/<category>.md` with the fix, so the next
person doesn't pay for it twice.

You move the Jira card across the board yourself. No skill does it for you
— the one exception is `uddyssey-tickets`, which can close an obsolete ticket, and
only after you approve.

### Solo project without Jira

Working alone, Jira is overhead. Create `AGENTS.project.md` in the repo
root with the line `Ticket source: none` and the road gets shorter:

```
   idea  →  uddyssey-grill-me  →  plan file  →  uddyssey-goal (or uddyssey-ship start + the work)
```

Plan files are named `plans/<YYYY-MM-DD>-<slug>.md`, branches
`feature/<slug>`, and the slug is what you hand to `uddyssey-goal`. Everything
else stays: check after each step, uddyssey-ship's push and merge gates, the
handoff. `uddyssey-tickets` does nothing in this mode. `AGENTS.project.md` is
also where project-specific rules go — the installer never touches it.

---

## 3. The skills

**Every session**

| Skill | What it does |
|---|---|
| `uddyssey-greet` | Reads your last handoff, git status and when the intent last changed, then tells you in a few lines where things stand. Run it first, always. |
| `uddyssey-handoff` | Writes down exactly where you stopped, so the next session resumes without re-digging. Ask for it before you close the laptop. |

**Deciding what to build**

| Skill | What it does |
|---|---|
| `uddyssey-grill-me` | Interviews you round by round about a plan, pressing on everything left vague, until nothing is silently assumed. |
| `uddyssey-tickets` | Turns an agreed plan — or a rough idea — into properly worded Jira tickets. Creates nothing without your go-ahead. |
| `uddyssey-rubberduck` | Takes a ticket that isn't thought through, researches the code, settles the open decisions with you, and writes them into the ticket. |

**Doing the work**

| Skill | What it does |
|---|---|
| `uddyssey-in-loop` | A no-ticket, no-process mode for poking around, chasing a bug, or trying an idea out. |
| `uddyssey-goal` | Runs a ticket that already has a plan file from branch to pushed branch unattended, stopping only for a real decision. Never merges to main. |
| `uddyssey-check` | Runs the project's linters and tests — the same ones CI runs — and reports pass or fail. Never fixes anything itself. |
| `uddyssey-ship` | Gets the work in: creates the branch, pushes, and — only on your explicit ask — merges into main through the four-point gate. |

**Support**

| Skill | What it does |
|---|---|
| `uddyssey-research` | Answers a question the code can't — how a library behaves, what an API supports — and saves the answer in `research/`. |
| `uddyssey-explain` | Takes the agent's last answer and explains it more simply, one step at a time, until it lands. Cursor users: Option+Enter pins it for the whole chat instead of one message. |
| `uddyssey-setup` | Asks where tickets live, how the repo is laid out and what proves it works, writes it to `AGENTS.project.md` and verifies it. Run once per project. |
| `uddyssey-intent` | Writes down what the project is for in `docs/intent.md`, then records each later change of direction under the frozen original — always on your yes. |
| `uddyssey-ticket-platform` | Not a skill you invoke. It's the reference sheet of Jira calls the other skills use. |

---

## 4. Which one do I use?

Three pairs are easy to mix up.

**`uddyssey-ship` or `uddyssey-goal`?**
Both move a ticket forward. `uddyssey-ship` does one step at a time and you drive.
`uddyssey-goal` does the whole run by itself — but only if the ticket already has a
plan file in `plans/`. No plan file, no `uddyssey-goal`. Both end at a pushed
branch: merging to main is always a separate, explicit ask.

**`uddyssey-grill-me` or `uddyssey-rubberduck`?**
`uddyssey-grill-me` questions *anything* — a plan, an architecture choice, a library
pick. `uddyssey-rubberduck` is specifically a ticket that isn't ready: it researches
the code first and only asks you what the code couldn't answer. Got a
ticket key? Use `uddyssey-rubberduck`. No ticket yet? `uddyssey-grill-me`.

**`uddyssey-in-loop` or `uddyssey-goal`?**
`uddyssey-in-loop` is for when you don't know the answer yet and want to explore
together. `uddyssey-goal` is for when the answer is already written down and you
want it executed.

**A test went red — now what?**
`uddyssey-check` reports, never fixes. If you know the cause, just fix it. If you
don't, go to `uddyssey-in-loop`, which insists on reproducing the bug before
touching a fix. If it turns out to be bigger work, it becomes a ticket.

---

## 5. Words we use

- **Gate** — a stop where the agent shows you what it's about to do and
  waits for a yes. Nothing reaches Jira, GitHub or `main` without passing
  one.
- **Frontier** (`uddyssey-grill-me`) — the questions that can be asked right now,
  because everything they depend on is already settled.
- **Vertical slice** (`uddyssey-tickets`) — a ticket you can demo on its own,
  cutting through route, service and UI. A ticket nobody can demo is two
  half-tickets.
- **Reconcile** (`uddyssey-tickets`) — re-checking open tickets against a plan that
  has since changed, and proposing what to create, update or close.
- **Plan file** (`plans/`) — a dated, committed file
  (`2026-09-01-PROJ-123-csv-export.md`) owning a ticket's "how": Steps,
  Decisions, Out of scope. Written by `uddyssey-rubberduck`, worked by `uddyssey-goal`,
  closed by `uddyssey-ship merge` with a "Merged to main" line. A re-grill writes
  a new dated file; old ones stay as history.
- **Intent** (`uddyssey-intent`) — `docs/intent.md`: what the project is
  for, as first written, with every approved change appended below.
  The original is never edited, so drift shows in the file itself.
- **Handoff** — your personal end-of-session note in `handoffs/`. It is
  gitignored, so it never reaches your teammates. Anything *they* need
  belongs in Jira or the repo (the ticket, the plan file, the branch).
- **Gotcha** (`docs/gotcha/`) — a committed, shared trap: what happened,
  what the wrong first guess was, what fixed it. One file per category.
  The handoff keeps what rots; this keeps what stays true.
- **Feedback** (`docs/uddyssey-feedback.md`) — one line when the setup
  itself got in your way: a skill that misfired, a rule you had to work
  around. A gotcha is about this project; feedback is about the skills,
  and goes back to whoever maintains them.

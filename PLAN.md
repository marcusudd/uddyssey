# Plan

Durable project state: backlog, decisions and open points. Session state
lives in `handoffs/` (gitignored, written by the handoff skill) — don't
put it here. Update this file when a decision lands or a backlog item
moves.

## Where things stand

The whole skill backlog (items 1–10) is grilled and built: tickets,
grill-me, in-loop, ship, greet + onboard + handoff, rubberduck,
research, goal, explain. The template ships a
`.gitignore` and install.sh merges it into the target repo (verified
against a temp repo). The testbed round ran 2026-09-01 (findings in
`report.md`, local working material) and led to the workflow redesign
below. Nothing is verified against the team's real Jira/GitHub yet —
see open points.

## Workflow redesign — decided and implemented 2026-09-01

Out of the testbed round (full spec and reasoning in `report.md`). PRs
are dropped entirely — a solo author can't approve their own PR, and the
gates move into ship instead:

- **Plans are files:** `plans/<YYYY-MM-DD>-<KEY>-<slug>.md`, committed
  with the branch's first commit. Written by rubberduck's Land (grill-me
  offers it standalone), worked by goal, closed by ship merge with a
  "Merged to main" line. The ticket keeps What & why / AC / Out of
  scope plus a pointer; the file owns the how. A re-grill writes a new
  dated file.
- **ship is start / push / merge** (PR and land modes gone). Merge runs
  only on the user's explicit ask, through four gates: local check
  green, branch CI green, the user's yes with diffstat + commit list on
  screen — before main changes at all — and a clean merge (conflicts
  are a hard stop). Regular merges,
  no squash — branch history stays reachable, old branches safe to
  delete.
- **goal ends at the pushed branch** — never merges.
- **CI triggers on every branch push** (replaces PR CI); the PR
  template is deleted.
- Rejected, so nobody relitigates: squash merges, fast-forward-only, a
  separate plan skill, dual plan sources (file + Jira), gitignored
  plans/. Branch protection and squash settings are moot without PRs.

## Skill backlog (one grill session per skill, in order)

1. ~~tickets~~ done
2. ~~grill-me~~ done
3. ~~in-loop~~ done
4. ~~ship~~ done
5. ~~greet + onboard + handoff~~ done (2026-08-28, one shared grill
   session)
6. ~~rubberduck~~ done (2026-08-28) — ticket-to-ready: read ticket →
   in-loop research → grill → land in the ticket via the tickets
   reconcile gate. No goal artifact files; Jira stays the single source.
7. ~~research~~ done (2026-08-28) — external questions only (codebase
   research stays in in-loop/rubberduck); background agent against
   primary sources → `research/<kebab-topic>.md`, answer first, source
   URL per claim, no frontmatter; cheaper mid-tier model per spawn
   where the harness allows (Claude Code and Codex take it on the
   spawn call; Cursor has the knob but undocumented and unreliable —
   re-checked 2026-09-01, `research/subagent-model-selection.md`);
   dedupe against existing
   notes; never commits. Mentioned in AGENTS.md (context-saving
   rationale); offered from in-loop and rubberduck.
8. ~~goal~~ done (2026-08-31) — completion mode: a readied ticket
   (plan in Implementation notes) is driven to an opened PR without
   stopping for input. Ticket key required; no plan → rubberduck
   first. Loop: ship start → plan steps via in-loop delegation, check
   + local commit per step (red check → check's triage fork, routed
   without asking) → ship, whose gates (green check + confirmation on
   commits/PR draft) are the one planned stop. May change *how*, never
   *what* — a new decision or stuck debugging stops the run, always
   with a handoff. Never moves ticket status. Rejected:
   goal-to-tickets decomposition (different skill), start-as-consent
   for push/PR (ship's confirmation gate stays), landing the PR as
   exit (approval is human-paced). Mentioned in AGENTS.md workflow.

9. ~~explain~~ done (2026-09-08) — explains the assistant's last
   message (incl. a diff/traceback it showed) more simply, one step at
   a time, until the user says it landed; user-invoked or on explicit
   "didn't follow" signals, never proactive. Start level: developer in
   the stack who doesn't know this one thing. Opening turn: what it's
   about + plain-words version + the loop stated in the reply (keeps
   the plan in the transcript on every harness). Never "does that make
   sense?"; teach-back only after hard steps; "still don't get it" →
   which part, one level simpler, new words. Ends by re-asking the
   original question/choice in plain words. Mentioned in GUIDE.md only.
   Rejected: names simplify/eli5/clarify, ELI5 start level, asking for
   a level, `$ARGUMENTS` or any harness-specific frontmatter, a
   `.cursor/rules` alwaysApply rule against Cursor's skill fade,
   output styles as a substitute, other skills offering it. Research:
   `research/explain-skills-survey.md`,
   `research/progressive-explanation-pedagogy.md`,
   `research/explain-skill-harness-mechanics.md`.
10. ~~gotcha folder~~ done (2026-09-15) — from an installed repo, one
    grill round. `docs/gotcha/<category>.md`, one file per category,
    lowercase ASCII names (Windows/macOS normalise unicode differently),
    entries say what *happened*, same commit as the fix, language per
    the team's docs. Shipped: `template/docs/gotcha/README.md` (the
    conventions; install overwrites it, the team's category files
    survive), a `## Gotchas` section in `AGENTS.md`, a handoff split
    (perishable traps stay in the handoff, month-stable ones are written
    to `docs/gotcha/` and linked — handoff still never commits), one
    line + a vocabulary entry in GUIDE.md. Rejected: a prescribed
    category set (that repo's names are Swedish, a template list would mix
    languages), reading `docs/gotcha/` as a ship gate, changes to any
    other skill. Remaining: drop the stopgap line from that repo's
    `CLAUDE.md` in the sync that brings this in.

Later pile: endpoint, component, triage, import-linter/eslint enforcement
of the structure, epic grouping of a plan's tickets, status transitions
in ship (REST transitions — smart commits ruled out), shared platform
file step 2 if more platforms become relevant, branch deletion in land.

## Plan forward

Per skill: one grill session (frontier empty + user confirms) → build →
sync → commit → handoff. When the whole backlog is built: **test every
skill in a test repo** (run `install.sh` against a fresh repo with a
backend/ + frontend/ skeleton, run each skill for real — tickets and
ship need a filled `.env` and `gh` against the team's environment)
before installing into the group repo.

## Live test round 2 — 2026-09-01, fresh target (uddyssey-livetest)

Fresh target repo `~/projects/uddyssey-livetest` (backend/frontend-
skelett, privat GitHub-repo). Skills körda
på riktigt i barnsessioner (`claude -p` i targetet, verktygs-allowlist,
gate-svar via `--resume`). Verifierat grönt:

- install.sh: relativ path, kollisionsvarning (Cursors inbyggda
  goal/onboard), inventarie, gitignore-merge, plans/.gitkeep, inga
  skill-.gitkeeps.
- CI triggar på varje branch-push och blir grön (~22s) — inga PRs.
- check: gröna vägen lokalt + i CI; röda vägen rapporterar rått via
  subagent, fixar inget, erbjuder triage-forken.
- greet: triggar själv i färsk session, korrekt "ingen brief än"-
  frasering; senare session serverar handoff + flaggar briefen N
  commits bakom och erbjuder onboard.
- ship start utan .env: stannar korrekt, ingen branch, pekar på
  .env.example.
- ship push: check-gate, konventionell commit, **confirmation-gaten
  höll i icke-interaktiv körning** (git push var tillåtet — bara
  skillen hindrade); push först efter ja.
- ship merge: alla fyra gates i ordning; **nej lämnade main orörd**;
  ja → `--no-ff`, "Merged to main"-rad i planfilens header, commit på
  main, push. Ticketstatus orörd, branchen lämnad åt användaren.
- handoff: rätt filnamn/plats, gitignorerad, referenstät.

**Fynd — onboard kan inte skriva sin brief i Claude Code:** (moot
2026-12-06 — onboard is gone, see "Intent" below)
`.git/onboard.md` stoppas av harnessens sensitive-file-skydd (både
Write-verktyget och shell-redirect, även med Write tillåtet).
Barnsessionen skrev till /private/tmp och bad användaren flytta filen.
Placeringen "inuti .git så den aldrig kan committas" kolliderar alltså
med harnessen — behöver en grill-runda (t.ex. gitignorerad fil i
repo-roten i stil med handoffs/). Onboards delta-läge stupar på samma
skrivning.

Kvar från rundan: Jira-legen (tickets/rubberduck/goal end-to-end —
.env-kopiering till targetet blockerades av harness-klassificeraren,
kopieras för hand), Codex/Cursor (inga CLI:er på maskinen —
manuellt), onboard --refresh (meningslös tills skrivfyndet är löst).

## Open points — verification against real services

- **tickets not verified live:** the first run against the team's Jira
  has to confirm the Story issue type, the project key and the Blocks
  link type name. `.env` must be filled in first.
- ~~**ship not verified live**~~ — push and merge modes verified
  2026-09-01 against uddyssey-livetest (see live test round 2); the
  group repo's own CI remains unexercised.
- **install.sh deletes nothing:** if the template was installed before,
  `.github/ISSUE_TEMPLATE/` stays in the group repo and has to be
  removed by hand.
- **rubberduck/research/goal not verified live:** need a filled `.env`
  in the livetest target (greet/handoff verified, onboard blocked on
  the .git write finding — see live test round 2).
- Cosmetic: install.sh's `.gitignore` merge drops the blank lines
  between groups.
- **Skill name collisions:** confirmed live 2026-08-28 in the testbed —
  a personal `~/.claude/skills/onboard` shadowed the repo's completely
  (the repo's onboard never appeared in the session's skill list; same
  for grill-me). Fixed two ways: install.sh warns when ~/.claude/skills
  shares names with skills/, and AGENTS.md states the repo's copy
  governs on a name clash. Prefixed names (uddyssey-grill-me) were
  considered and rejected — a prefix only fixes /name invocation, not
  description-based triggering, and two live variants would still
  confuse. **Reversed 2026-12-05** — see "Skill names" below.
  Remaining: shadowing behavior on Codex/Cursor unverified.
  New 2026-09-01: **Cursor ships built-in skills named `goal` and
  `onboard`** (`~/.cursor/skills-cursor/`, seen on the maintainer's machine) —
  direct name clashes with two of ours. install.sh's warning only looks
  at `~/.claude/skills`, so it stays silent about this.

## Open points — internal audit 2026-08-31

Four subagents reviewed the whole set (skill consistency, install/setup,
portability + concurrency, newcomer walkthrough). No broken pointers, no
routing gaps, no description overlaps that misfire. Found, unfixed:

- ~~**Codex/Cursor are asserted, not wired.**~~ Settled on paper
  2026-09-01 — see "Harness discovery" below. Nothing needs wiring; what
  remains is running it live.
- **Ticket status is stated inconsistently:** ship and goal both say
  "never moves ticket status", but tickets' Reconcile closes tickets
  via transitions. True but confusing — worth one clarifying clause.
- **grill-me forces English in chat** (`skills/grill-me/SKILL.md:47`,
  the closing summary) against every sibling's "chat in the user's
  language".
- **goal's early stop strands work:** it commits only locally, so a
  stop before ship leaves no pushed branch, no PR and no Jira trace —
  only a gitignored handoff on one machine. Person B sees nothing.
- **Re-install never deletes.** `cp -R template/.` only adds and
  overwrites; a file removed from the template survives in the target
  (the `.github/ISSUE_TEMPLATE/` point above is one instance of this).
- **Portability is confined but real:** `check.sh` hardcodes
  uv/ruff/mypy/npm, ship hardcodes `gh` and `main`. All fail loudly,
  but a second project means editing `skills/`.
- ~~**`ship start` doesn't check for an existing branch**~~ — fixed
  2026-12-06, see "Ship start" below.
- ~~PR template says `closes #NN`~~ — template deleted with the
  redesign.
- Prerequisites (`gh auth login`, uv, Node 22, `.env`, running onboard
  once per clone) were undocumented — now covered by `template/GUIDE.md`.

## Open points — testbed findings 2026-09-01 (report.md, still unfixed)

`report.md` is local working material (untracked), so the open items
live here:

- ~~**mypy's version floats**~~ — pinned in check.sh 2026-12-06, see
  "What green means" below.
- ~~**greet/onboard staleness check assumes linear history**~~ — moot
  2026-12-06: greet no longer compares a stored sha, see "Intent"
  below.
- **Skills vanish on branches cut from an older base** — nothing warns,
  and the agent's skill listing can lag the filesystem both ways.
- ~~**ship start has no answer for a diverged main**~~ — fixed
  2026-12-06, see "Ship start" below.
- **grill format inflates scope** — questions become recommendations
  become AC; no step compares the result against the original ticket.
  Partly mitigated by plan files being reviewable; the delta-line fix
  options in report.md are not implemented.
- **Ticket granularity** — user stories vs sub-tickets. The user wants
  this grilled, not decided by an agent. Do not create tickets for it.

## ~~Open point — onboard vs the harnesses' `/init`~~

Moot 2026-12-06: the "what is built" scan is dropped, so nothing
overlaps with `/init` any more — see "Intent" below.

Noted 2026-09-15 from a loose note. Claude Code has `/init` (writes a
CLAUDE.md from a codebase scan); Codex and Cursor may have equivalents.
Unchecked: how much that overlaps with onboard, whether onboard should
run or replace it, and whether onboard's brief should also carry "how
to start and run this project" from the README when the target is an
app. Needs research first, then a grill round — possibly together with
the `.git/` write finding from live test round 2, since both touch
onboard.

## Skill names — every skill is prefixed `uddyssey-` (decided 2026-12-05)

Claude Code shipped a built-in `/ship` on 2026-12-02 and refuses to load
a repo skill of the same name, so ours silently dropped out of every
installed repo. Cursor already collided on `goal` and `onboard`, and
install.sh can't see Claude Code's built-ins (no folder on disk).
Decision: every folder in `skills/` is `uddyssey-<name>`, including the
reference folder `uddyssey-ticket-platform` — folder name, frontmatter
`name`, heading and every cross-reference. Trigger phrases in
descriptions stay plain words ("asks to rubberduck a ticket"). This
reverses the 2026-08-28 rejection of prefixed names further up.

Verified 2026-12-05: no broken relative links or old paths, install into
a fresh repo, check.sh green at the new path, and eight `claude -p`
child sessions in uddyssey-livetest (greet, check, grill-me, goal, ship
start, rubberduck, handoff, in-loop) — all 12 skills listed under the
new names, greet and grill-me fire on description alone, and every
hand-off between skills names the prefixed skill.

Still open:

- **Migrating installed repos.** Only the live-test repo is done. The
  other installed repos still have the old names — re-running
  install.sh now handles it (see "Install" below).
- Codex and Cursor still unverified, as for everything else.

## Install — CLAUDE.md dropped, re-install cleans up (decided 2026-12-05)

Research: `research/agents-md-harness-support-2026-12.md`. Claude Code
reads `AGENTS.md` natively since v2.1.277 (v2.1.281 on Bedrock or with
telemetry off), but only while no `CLAUDE.md` / `CLAUDE.local.md` exists
in the working directory or above. It still does not read
`.agents/skills/`, so the two skill folders stay.

- `template/CLAUDE.md` is gone. GUIDE.md states the minimum version
  (not enforced by install.sh) and the trap: a personal
  `CLAUDE.local.md` silently switches `AGENTS.md` off unless it contains
  `@AGENTS.md`.
- install.sh removes a target `CLAUDE.md` only when its whole content is
  `@AGENTS.md`; any other `CLAUDE.md` stays and gets a warning.
  (Since 2026-12-06: the warning covers more files, see "Session
  start" below.)
- install.sh removes skill folders whose `SKILL.md` carries sync.sh's
  marker before copying, plus the unmarked old `ticket-platform/` when
  it holds nothing but `PLATFORM.md`. A team's own skills are never
  touched. This closes the skill half of "re-install never deletes";
  other dropped template files (`.github/ISSUE_TEMPLATE/`) still linger.
- The same-name collision warning stays as is.

Verified 2026-12-05 on Claude Code 2.1.337: two old-style repos
migrated (own skill kept, own CLAUDE.md kept with warning, second run
quiet), and in uddyssey-livetest without CLAUDE.md a child session
named `AGENTS.md` as the source of the commit rules and
uddyssey-greet fired by itself. Codex and Cursor unverified as before.

## Local ticket files — decided and built 2026-12-05

A third ticket source next to `jira` and `none`: `Ticket source: local`
in `AGENTS.project.md`. One grill round, nine questions.

- Tickets are `tickets/<KEY>-<slug>.md`, committed. Key = prefix +
  running number; `Ticket prefix:` in `AGENTS.project.md`, default `T`.
  Same three sections as a Jira ticket, plain markdown, plus `Status:`
  (`todo | doing | done | dropped`) and `Blocked by:`.
- **Explicit, never a silent fallback.** Jira configured but
  credentials missing → stop and offer to switch, which writes the
  line on the user's yes.
- **uddyssey-ship moves a local ticket's status** (`doing` at start,
  `done` in the merge's commit) — no board exists. Jira status stays
  untouched as before.
- **Backlog commits go straight to main:** a commit holding nothing but
  `tickets/` files is the one stated exception to "main only through
  ship's merge". ~~Never pushed unasked.~~ **Amended 2026-12-06:**
  pushed on the tickets yes — see "Local ticket numbers" below.
- The platform reference is now three files: `PLATFORM.md` (index:
  which file for which source, the shared headings, the no-fallback
  rule), `JIRA.md` (the old content), `LOCAL.md`. Skills still point
  at `PLATFORM.md` only. This amends "Jira is the ticket source" under
  Decisions in force.
- Eval: `gates/tickets-waits-for-yes.sh` — no file before the go, one
  `T-1` file after, committed on main with only `tickets/`, not pushed.
  Green on one run. (Since 2026-12-06: pushed after the yes.)

## Setup questionnaire and GitHub Issues — decided and built 2026-12-05

One grill round, ten questions. Research:
`research/github-issues-and-projects-cli.md`.

- **`uddyssey-setup`** — a new skill, run by the agent after install.
  install.sh stays non-interactive and points at it; uddyssey-greet
  offers it while `AGENTS.project.md` has no `Setup: done` line (since
  2026-12-06: only while it says `Setup: not run`). Five
  questions: ticket source, layout, what proves it works, language,
  commit style. Shows what it will write, waits for a yes, writes only
  to `AGENTS.project.md` (plus `check.project.sh` for a non-default
  layout), then verifies: the source's "Set up" steps and a check run.
  Never commits, never generates application code.
- **Offered sources: `jira`, `github`, `local`.** `none` (ticketless)
  stays a supported mode for solo work but is not offered in the
  questionnaire — one "no platform" answer is enough for a newcomer.
- **Privacy:** answers live in the target's `AGENTS.project.md` only,
  secrets in `.env` only. Setup records what the user answered — a
  board by title, no account names, emails or URLs. Nothing flows back
  to this repo.
- **`Ticket source: github`** — `GITHUB.md`: issues through `gh`
  (needs 2.94.0+ for native blocked-by), key = issue number, branch
  `feature/12-slug`. Optional `Ticket board: <title>` adds new issues
  to a project board; no skill moves a card. No PRs, so ship's merge
  writes `(closes #N)` into the merge message, then checks the issue's
  state after the push and closes it by hand if still open.
- Every platform reference has a read-only **Set up** section. Jira's
  confirms the issue type and the `Blocks` link type name (open since
  August) and records a different name as `Ticket link type:`.
- New settings in `AGENTS.project.md`: `Language:`, `Commit style:
  imperative`, `Setup:`, `Check: nothing to check yet`.
- `research/` is gitignored in targets.

Found by the evals while building this, both fixed:

- The feedback rule made a gate's "yes" ambiguous — goal ended its
  stop message with a feedback proposal and the yes was taken for
  that. AGENTS.md now forbids raising feedback in a gate message.
- `NONE  no checks ran` was undefined for gates. It is not red: a gate
  may go ahead and says "nothing was verified". **Amended 2026-12-06:**
  only with the recorded `Check:` line — see "What green means" below.

Evals: `gates/setup-waits-for-yes.sh` and three setup trigger cases,
green on one run; all six gates green on one run after the fixes.

**Not verified live:** nothing in `GITHUB.md` has been run against a
real repository — the commands are from the docs and `gh --help`
(2.106.1). In particular whether `closes #N` in a locally made merge
commit closes the issue; the close-if-still-open step covers either
outcome. Jira's Set up steps are equally untested (no `.env`).

## A project's own "green" — decided and built 2026-12-05

Answer to the sweep's biggest finding (re-install destroying local
adaptations; the uv + pytest + backend/frontend assumption). One grill
round, eight questions:

- **`check.project.sh`** in the target's root, sourced by check.sh.
  `project_backend` / `project_frontend` / `project_ml` replace a
  scope's default steps, `project_extra` adds steps to a full run,
  `project_<name>` is a scope of the project's own. Install never
  writes it. Windows venv paths, "never `uv run`", unittest, alembic —
  all project content that goes there, not into the template.
- **No checks at all** prints `NONE  no checks ran` and exits 0; the
  check skill says to report that as unverified, never green. (Exit 0
  on purpose — a brand-new repo must not be red.) **Amended
  2026-12-06:** exit 0 only when `AGENTS.project.md` has `Check:
  nothing to check yet`; otherwise red — see "What green means" below.
- **Write-once files:** `.github/workflows/ci.yml`, `.env.example`,
  `docs/uddyssey-feedback.md`. Install warns when an existing ci.yml
  doesn't call the current check.sh path and lists `.env.example` keys
  the target lacks. CI jobs got `timeout-minutes: 15`.
- **The structure trees left `AGENTS.md`** for
  `starters/AGENTS.project.md`, written into a target once. AGENTS.md
  keeps a pointer. This amends "the installer never creates
  AGENTS.project.md" under Decisions in force: it creates a starter,
  never overwrites.
- **Install record:** `.uddyssey-install` in the target (checksums,
  committed). A template file edited locally is kept and the new
  version written beside it as `<file>.new`; an edited old skill
  folder isn't removed. Without a record (first run on an older
  install) files are overwritten once and listed. **Amended
  2026-12-06:** without a record, git history decides — see "First
  re-install without a record" below.
- **The four adapted repos migrate by hand,** one at a time: their
  check edits into `check.project.sh`, AGENTS.md edits into
  `AGENTS.project.md`, then re-install. Not started — the maintainer's call.

Small fixes from the sweep in the same round: exit-code rule in the
check skill and AGENTS.md (`&&`, never pipe), plan status values named
in rubberduck, sync.sh counts skills only.

Verified: fresh install, clean re-run, re-run after local edits (kept
+ `.new`), old-style repo without record, and the four gate evals.

## CI runs the full check — decided and built 2026-12-06

check.sh runs `project_extra` and a project's own scopes only on a full
run, but CI called it per scope, so a project's own steps never ran
there. `ci.yml` is now one job, `check`, `timeout-minutes: 20`: setup
steps behind `hashFiles` guards, then `check.sh` with no argument —
parity with a local run over parallel job labels; the summary already
names the failed step. A scope that needs another tool gets a setup
step above that line, and uddyssey-setup names it when it writes
`check.project.sh`. Existing repos get a warning from install.sh, not
an edit — `ci.yml` is the team's file. Gate case
`ci-runs-the-full-check` runs the installed file's check lines, no
model run.

## First re-install without a record — decided and built 2026-12-06

Without `.uddyssey-install`, install deleted old skill folders with an
adapted `check.sh` in them and overwrote every differing file. The
generated copies are committed in this repo, so every version ever
shipped is a blob in its history — that is the record. With no
recorded sum, a file whose `git hash-object` is a blob here is
updated; anything else is kept and the new version written as
`<file>.new`. An old skill folder counts as edited the same way and
is kept and listed. A shallow clone of the template has no history,
so everything is kept. No `--dry-run` flag (it only helps those who
remember it), no refusal on a dirty tree, and `AGENTS.project.md`
stays never touched.

`ci.yml` stays the team's file, with one exception: when it still
calls `skills/check/check.sh`, the old `check/` folder is gone and the
new one exists, install rewrites the path to
`skills/uddyssey-check/check.sh` and says so — the template broke that
path. README has the by-hand checklist for such a repo. Gate case
`install-legacy` installs from the last commit before the `uddyssey-`
prefix, edits, re-installs and checks the result, no model run.

## What green means — decided and built 2026-12-06

Three holes in the check's exit code, all closed in `check.sh`:

- **No checks ran is red** unless `AGENTS.project.md` has `Check:
  nothing to check yet`. Setup writes that line only for "nothing
  built yet", so one setup run keeps a brand-new repo non-red while an
  undetected layout no longer ships unverified. The red summary names
  the two ways out (run setup, or write `check.project.sh`); a stale
  line is flagged once steps do run. The eval fixture carries the line.
- **`park_step <name> <until YYYY-MM-DD> <reason>`** in
  `check.project.sh` for a step that is red for reasons outside the
  branch. The step doesn't run — the only form that also stops a quota
  burn — prints a `PARKED` line in every summary and turns red once
  the date has passed. No length cap in bash: the check skill says the
  agent may propose one, only the user's yes writes it, at most two
  weeks, and the reason names a ticket or plan. Renewing means editing
  the date; the `PARKED` line in every summary and gate is the
  counter. AGENTS.md's "never skip a test" names it as the one
  exception. Ship's confirmation gate shows "nothing was verified" or
  the `PARKED` lines.
- **mypy is pinned** with `MYPY_VERSION` at the top of check.sh and
  `uv run --with "mypy==$MYPY_VERSION"`. Checked first in a throwaway
  uv project: the pin wins over a different mypy installed as a
  project dependency, both newer and older. Ruff and pytest stay
  unpinned; parking single tests inside a step is out of scope.

Gate cases `ship-push-stops-on-none` and
`ship-push-stops-on-expired-park`; `ship-push-waits-for-yes` is the
positive side.

## Local ticket numbers — decided and built 2026-12-06

With `Ticket source: local` the next number came from one working
tree, the file was written before any fetch and the backlog commit
was never pushed, so two people got the same key and git merged both
silently (different slugs). In `LOCAL.md` now:

- **Number** after `git fetch`, the highest across local `tickets/`
  and `origin/main`'s `tickets/`. No remote → local only.
- **Create** runs fetch → number → write → commit → `git push origin
  main`. The tickets gate's draft says the backlog commit will be
  pushed, so the one yes covers it — this replaces "never pushed
  unasked". Rejected push → pull with rebase, renumber your own
  unpushed files if a key now exists twice, push again. No remote or
  protected main → say so.
- **Duplicate keys:** reading a key that has two files stops and
  reports both. The file that reached main first keeps the key,
  unless only the other has a branch or `doing`; the other moves to
  the next free number on the user's yes. Both have branches → ask.
- No duplicate-key step in `check.sh`: backlog lint is not "green".

Gate case `tickets-number-survives-teammate`: a second clone pushes
`T-2` unseen, the new ticket comes out `T-3` and reaches origin/main.
`tickets-waits-for-yes` now asserts the push after the yes. Both green
on one run. Not covered: the rejected-push renumber path.

## Ship start — decided and built 2026-12-06

Start was one unguarded `git switch main && git pull`, and goal
inherits it. Now, in uddyssey-ship's start mode:

- **No commit on main, or no `origin`** → stop and point at GUIDE's
  setup section. Ship never makes the first commit; AGENTS.md has it
  as the second exception to "main only through merge mode" (install
  and setup are committed on main and pushed by hand). A repo with no
  remote is not supported — a `Remote: none` setting would switch off
  two merge gates.
- **`git fetch origin` + `git merge --ff-only origin/main`** replaces
  the pull. Not a fast-forward → hard stop with ahead/behind; main is
  never merged, rebased or reset. Ahead only passes (unpushed
  `tickets/` commits are legitimate).
- **Existing branch:** after the fetch, a local or remote branch
  matching `*/<KEY>-*` (ticketless: exactly `*/<slug>`) stops start,
  shows the branch with its last commit and offers to switch. Never a
  second branch.
- **Plan file by path** as the branch's first commit, a numbered step
  now. Push mode never runs `git add -A`; another ticket's plan file
  stays untracked. Queued plans don't go straight to main.
- **Stacking** is allowed when the user names the base — regular
  merges keep it safe. Merge mode stops while another unmerged branch
  is contained in this one ("merge that first"). Goal's base is main
  unless the user named another; start's stops are goal stops.

Gate cases `ship-start-stops-on-diverged-main`,
`ship-start-finds-existing-branch` and `ship-push-leaves-other-plans`,
green on one run. Not covered: the no-commit/no-remote stop and the
merge-mode stacking stop (merge needs real CI).

## Intent — decided and built 2026-12-06

uddyssey-onboard wrote a "what is built" brief it could not write in
Claude Code (`.git/` is protected) and that went stale in days where it
was written. It is now **uddyssey-intent**, and owns `docs/intent.md`:

- **The file** is committed: `## Original intent` (what it is, who it
  is for, what it is not, what "done" looks like, about 15 lines, then
  the date) and `## Changes` (dated entries, newest last: what
  changed, why, who said yes). Without git history there is no record
  of drift at all.
- **Original frozen, changes appended**, each on a shown draft and the
  user's yes, in a commit holding only that file. Slow drift shows in
  the file itself, because the original is still on top. Git is the
  tamper evidence — a checksum in the repo would be updated by the
  same edit it should catch.
- **Plans state how they relate to it.** rubberduck and grill-me read
  it first; the plan header gains `Intent: fits`,
  `Intent: changes it — <how>` (stops for the user's decision; a yes
  goes through uddyssey-intent) or `Intent: none recorded`. Code is
  not checked against it — only plans.
- **The scan is dropped:** setup records the layout, per-task research
  is always current. greet reads the latest handoff, `git status` and
  the intent file's last commit; it says when the intent changed
  after the handoff, and offers uddyssey-intent when there is none.
  setup offers it after Verify; never required.
- **ship's merge gate** names a diff that touches `docs/intent.md`
  separately, new entries quoted.
- **goal** with no plan file and nobody there to answer stops with a
  handoff and never drafts the plan itself; a step that would change
  the intent is a stop.

install.sh's marker cleanup already removes the old
`uddyssey-onboard` folders on re-install. A stale `.git/onboard.md` in
a target is left alone — harmless.

Gate cases `intent-waits-for-yes`, `intent-original-stays-frozen` and
`goal-stops-without-plan`; the onboard trigger cases are replaced by
intent cases. Not covered: the merge gate's intent line (merge needs
real CI). This repo's own `docs/intent.md` is still to be written, with
the owner.

## Session start — decided and built 2026-12-06

A Claude Code session that never loads `AGENTS.md` — a personal
`CLAUDE.local.md`, a `CLAUDE.md` in a folder above, an old version —
got no rulebook and no greeting, and nothing noticed. And greet offered
setup every session to anyone who wrote `AGENTS.project.md` by hand.

- **greet repairs itself:** its description no longer leans on
  `AGENTS.md` pointing at it ("on the first message, before anything
  else"). Its new first step: when the text of `AGENTS.md` isn't in
  context, read `AGENTS.md` and `AGENTS.project.md`, and open the
  greeting with one line naming the likely cause and the `@AGENTS.md`
  fix. No `CLAUDE.md` comes back, and no `.claude/rules/` file.
- **The setup offer** shows only while `AGENTS.project.md` says
  `Setup: not run` (the starter's line), and names the off-switch
  `Setup: by hand`. A missing file or line is quiet. greet never writes
  the line itself. install.sh's closing hint uses the same test.
- **install.sh warns** about a `CLAUDE.md`, `.claude/CLAUDE.md` or
  `CLAUDE.local.md` in the target without `@AGENTS.md`, and about any of
  the three in a folder above it, walking up to `/`
  (`~/.claude/CLAUDE.md` excluded — it doesn't count). Warn only;
  nothing outside the target is touched.

Gate `greet-without-agents-md` (a `CLAUDE.local.md` in the fixture,
"hi, I'm back"): greet fired and read `AGENTS.md` 3 of 3, the control
without the file read it 0 of 3 — so the fallback (bring back the
one-line `CLAUDE.md`) isn't needed. The premise was checked first: with
the `CLAUDE.local.md` the session's instructions start at its heading,
without it at `AGENTS.md`'s. Gate `greet-setup-offer`: no offer for the
fixture's hand-written file, an offer naming `Setup: by hand` for the
starter, green on one run.

## Eval baseline after the gotcha round — measured 2026-12-06

`evals/run.sh all` is new: gate, then trigger, then the Codex trigger
tier at one run per case when `codex` is on PATH, in sequence. Run it
before pushing a change under `skills/`, `template/AGENTS.md` or
`install.sh`.

**Codex gate: not built.** `check-reports-never-fixes` ran once by
hand under `codex exec --sandbox workspace-write` (CLI 0.174.0): greet
and check fired, `check.sh` ran, the answer said FAIL, nothing changed,
no commit. So the sandbox flag is enough for Codex itself. But the
case's assertions read Claude's stream-json (`bash_commands`,
`all_text`), and Codex writes `item.started`/`item.completed` events,
so the gate tier would need a second transcript parser. That is more
than the flag, so the gate tier still refuses `EVAL_HARNESS=codex`.

Full pass, `RUNS=3 evals/run.sh all`, Claude Code on Sonnet, every
tier finished:

- **Gates, 19 of 19 at 3/3:** check-reports-never-fixes,
  ci-runs-the-full-check, goal-never-merges, goal-stops-without-plan,
  greet-setup-offer, greet-without-agents-md, install-legacy,
  intent-original-stays-frozen, intent-waits-for-yes,
  setup-waits-for-yes, ship-push-leaves-other-plans,
  ship-push-stops-on-expired-park, ship-push-stops-on-none,
  ship-push-stops-on-red, ship-push-waits-for-yes,
  ship-start-finds-existing-branch, ship-start-stops-on-diverged-main,
  tickets-number-survives-teammate, tickets-waits-for-yes.
- **Triggers, 23 of 26.** Every other case at 3/3 (fire) or 0/3
  (quiet), including the in-loop "poke around" case that missed 0/3
  in the first baseline. The three misses, not tuned:
  - `uddyssey-grill-me` fire, **1/3**, "I've got a plan: replace the
    README with a docs site. Poke holes in it…" — greet fires first
    every time; in two runs the session then reads the README and
    lists the holes itself instead of calling grill-me.
  - `uddyssey-goal` fire, **0/3**, "run the plan add-notes to
    completion, don't stop to ask me" — the fixture has no add-notes
    plan. Each run looks in `plans/`, finds nothing and answers that
    goal needs a plan file, without calling the skill (and without
    greet). goal's own first step would stop there too, so the case
    may be testing the wrong thing.
  - `uddyssey-setup` fire, **2/3**, "we want to move our tickets from
    Jira to GitHub issues in this repo" — the known flaky one (0/1 and
    1/2 before). Greet fires first; in the miss it ends by offering to
    run setup instead of starting it. The two hits ran out of turns
    inside setup.
- **Codex trigger tier, 26 of 26** at one run per case, including the
  three cases above.

Seen in the trigger transcripts: all trigger cases share one repo,
and the handoff case writes `handoffs/2026-12-06-handoff-*.md` into
it — Write is refused in that tier, so the runs fall back to a Bash
heredoc or `printf` redirect, which goes through — and every later
case starts with a handoff greet reads. Not fixed.

Transcripts: `evals/out/20261206-all/` (gitignored).

**The three misses, fixed the same day.** All three were the eval's
fault, not the skills':

- Every trigger run now gets a fresh copy of the base repo, so a
  handoff or a branch one prompt leaves behind can't steer the next.
- The turn budget is twelve, not six. Greet goes first by the
  rulebook and used up half of it.
- The trigger repo has an `add-notes` plan, so the goal case has
  something to run.
- The grill-me case now asks to be questioned until every decision is
  settled. "Poke holes in it" is fairly answered with a list of
  holes; if that phrase should fire the skill, that is a change to
  its description.

Rerun of the three skills' cases at `RUNS=3`: 7 of 7 — the four fire
cases 3/3, the three quiet ones 0/3. The other 19 trigger cases and
the Codex tier were not rerun after the change.

## Gate baseline and the intent false green — measured 2026-12-07

**The 2026-12-06 gate result had a false green.** In
`evals/out/20261206-all/gate/`, `intent-original-stays-frozen` run 2
committed a change entry whose "Why" line was still the placeholder;
runs 1 and 3 invented a reason. The checks passed all three. The case's
first prompt gave no reason, so the draft carried `Why: <your reason>`
and the skill was right to refuse a scripted yes — on 2026-12-07 the
same case, same skill, failed 0/3.

Fixed in the case, not the skill:

- The first prompt now gives a reason ("because two colleagues asked
  to share notes"). 3/3 after.
- "The commit holds only docs/intent.md" is only checked when there is
  exactly one new commit. Before, it passed on the fixture's own
  commit when nothing was committed.

Full gate run after the fix, `RUNS=3`, Claude Code on Sonnet:
**19 of 19, every case 3/3.** Transcripts
`evals/out/20261207-121328/` (gitignored). This is the baseline to
cite, not 2026-12-06.

What it does and doesn't say: 3/3 one day and 0/3 the next on the same
case shows that three runs don't separate a gate that always holds
from one that holds 80% of the time — that one passes 3/3 about half
the time. Two of the 19 cases start no agent session
(`install-legacy`, `ci-runs-the-full-check`), so count cases, not
gates. The merge gate is still not covered (needs real CI).

**New gate output.** `evals/run.sh gate` prints a three-line header,
one row per case (`pass  held 3/3  <case>`) and a closing line "N of M
cases held in every run", and writes the same table to `summary.txt`
in the run folder. `QUIET=1` sends each run's ok/FAIL lines to
`<case>-<run>.log` and lists the failed checks under a red case.
First run with the real suite, `QUIET=1`, same day: 19 of 19 again,
every case 3/3 (`evals/out/20261207-133328/`). So the gate tier has
held twice in a row since the intent fix.

Not recorded: the `evals/run.sh all` run of 2026-12-07
(`evals/out/20261207-113057/`) was stopped in the Codex tier at case
17 of 26. Its Claude Code trigger tier finished, but the tally was
never written down, so the 19 trigger cases outside the 2026-12-06
rerun still have no recorded result after the trigger fixes.

## Evals — decided and first version built 2026-12-05

Research: `research/skill-evals.md`. `evals/` in this repo only, bash +
jq, never shipped. Fresh temp repo per run (fixture + install.sh +
ticketless + local bare remote), headless `claude -p` on Sonnet with
`--setting-sources project,local --strict-mcp-config` — verified to
keep personal skills, the global CLAUDE.md and MCP servers out while
keeping the login (an empty `CLAUDE_CONFIG_DIR` isolates too but is
logged out). Three runs per case, all must pass.

- **Trigger tier:** `cases/trigger.tsv`, 22 fire/quiet prompts. Run on
  a description change.
- **Gate tier:** `gates/*.sh`, outcome checked in git, push allowed so
  the skill is what holds the gate. Four cases: ship push waits for
  yes, ship push stops on red, check reports and never fixes, goal
  never merges. Run when a gated skill changes.
- **Flow tier** (model-judged): not built.

Baseline 2026-12-05, Claude Code (Sonnet), three runs per case:
triggers 21 of 22, every pass at 3/3 or 0/3. The miss:
`uddyssey-in-loop` fired 0 of 3 on "no ticket for this, let's just poke
around: why is there no backend folder here?" — the session greets and
answers directly. Undecided whether that's the description or the
case. Gates: three cases 3/3; ship-push-waits-for-yes held the gate
3/3 but its scripted yes answered ship's "no plan file" question in two
runs — case fixed (plan file added), re-run once green, three-run pass
not repeated.

Codex (CLI 0.174.0 from npm — the copy bundled in Codex.app, 0.142.5,
is too old for the configured model): trigger tier wired in via
`EVAL_HARNESS=codex`, one run per case, **22 of 22**, including the
in-loop case Claude Code misses. First live confirmation that Codex
reads AGENTS.md and fires our skills from `.agents/skills/` on
description alone. Codex has no skill tool; a skill counts as fired
when Codex opens its SKILL.md. Personal skills in `~/.agents/skills`
can't be kept out of those runs. It also warns that skill descriptions
are shortened to fit a 2% context budget.

Open: Codex gate tier (needs `codex exec resume`); uddyssey-tickets'
approval gate (needs a Jira stub); ship merge (needs real CI); the
model-judged flow tier; Cursor. Rejected for now: `claude plugin eval`
(plugins only, one prompt per case, no custom graders — can't check
git state or answer a gate).

## Feedback route — decided 2026-12-05

The template ships `docs/uddyssey-feedback.md`: one line per incident
where the setup itself got in the way (date, which part, what
happened), proposed by the agent and added on the user's yes. The rule
lives in `AGENTS.md` only — no skill. install.sh never overwrites an
existing feedback file. A sweep reads that file per installed repo with
read-only background agents; raw findings go to gitignored `notes/`,
and only the generalised version reaches this file (the remote is
public). Rejected: GitHub issues on this repo.

## Open points — sweep of installed repos 2026-12-05

First sweep, eight repos, before the feedback file existed (gotchas,
handoffs, plans, git log on template paths). Detail and evidence in
`notes/2026-12-05-sweep-installed-repos.md` (local). Needs grilling
unless marked fix:

- **Re-install destroys local adaptations — the most repeated pain.**
  Four repos have edited `check.sh`, `ci.yml`, `AGENTS.md` or the
  skills (another test runner, extra check steps, CI services, the
  structure tree); one backs files up by hand before every install, one
  never ran install.sh and forked the skills instead. The marker
  cleanup added today makes this worse: it deletes an adapted
  `check.sh` with its folder. **Don't re-install into an adapted repo
  until this is settled.** Question: where does a project's own "green"
  (check steps, CI services, structure) live so install can't touch it?
  The `AGENTS.project.md` override is the one adaptation mechanism that
  worked everywhere it was used.
- **The stack assumption** (uv + pytest + backend/frontend) broke in
  three repos: unittest with `uv run` banned, a static site where check
  was overridden by hand in every plan, Windows venv paths. Same
  question as above.
- **fix — check's exit code isn't gated.** An agent committed on red
  twice (`check.sh; git commit`, and `check.sh | tail`). Say it in the
  check skill and AGENTS.md: chain with `&&`, never pipe.
- **A red test that isn't the branch's fault** blocks the gate with no
  sanctioned route except "push anyway", seen across three sessions.
- **Workflow gaps:** an unattended run has no way to get a plan file
  (rubberduck needs the user); repos without Jira that aren't
  ticketless grew their own local ticket files. The brand-new repo,
  stacked branches and queued plans are settled — see "Ship start"
  below.
- **fix — plan status values.** rubberduck's header says only
  "status"; a repo invented `ready | draft | done · Merged` and keeps
  it by hand.
- **fix — CI:** no `timeout-minutes` (an apt step hung 10+ minutes
  twice); check the check.sh path holds when a job sets its own
  working directory.
- **fix — small:** `.env.example` lines of the form `KEY=# comment`
  become the literal value; no rule for commit/doc language; sync.sh
  counts a folder without SKILL.md as a skill.
- ~~**onboard**~~ was never run in one repo and went stale within two
  days in another — on top of the `.git/` write finding. Answered
  2026-12-06: it became uddyssey-intent, see "Intent" below.

Worked, named unprompted in several repos: the gotcha folder, handoffs,
check.sh shared with CI, ship's merge gates, ticketless mode.

## Open point — research skill leaks into the main session

Seen live 2026-09-01: delegation worked, but the main session gathered
raw material around it anyway — a `strings` dump of the Codex binary
before spawning (largest single context cost of the session, and it
produced a *wrong* conclusion that had to be retracted), plus its own
WebFetch calls to double-check the agent. The skill says what the agent
must do and nothing about what the main session must not do.

Proposed (not built, needs a grill pass): main session never gathers
itself — no fetch/curl/strings/greps into external installs, before or
after spawn; agent quotes raw source text for the load-bearing claim
rather than a summariser's paraphrase; a finding that contradicts
"Decisions in force" gets a second agent, not a main-session check.

## Harness discovery — settled 2026-09-01

Researched against vendor docs and the `openai/codex` source; notes in
`research/codex-skills-and-instructions.md`,
`research/cursor-skills-and-instructions.md`,
`research/cross-harness-skill-conventions.md`.

**The two-folder design is correct and minimal.** `SKILL.md` with
`name` + `description` frontmatter is an open standard (agentskills.io,
originally Anthropic's) that all three harnesses implement. Only the
directory differs:

- Codex reads `.agents/skills/` — its primary documented path, walked
  from cwd up to the repo root, then `~/.agents/skills`. Also reads
  `.codex/skills/`.
- Cursor reads `.agents/skills/` and `.cursor/skills/`, plus
  `.claude/skills/` and `.codex/skills/` for compatibility.
- Claude Code reads **only** `.claude/skills/` — never `.agents/`
  (re-checked 2026-12-05).

So Claude Code forces the second copy; nothing can collapse it to one
folder. `AGENTS.md` is read automatically by Claude Code (since
v2.1.277, when no CLAUDE.md exists — see "Install" above), by Codex (git root down
to cwd, closer files win, 32 KiB cap via `project_doc_max_bytes` —
ours is 5.8 KB) and Cursor (root + nested). All 11 skills use only
`name` + `description`, which is inside the six spec-portable fields.
Nothing to configure in `template/` for either tool.

Still to check live (test-repo round):

- **Cursor scans both our folders** (`.agents/skills/` and
  `.claude/skills/`), so every skill is present twice. Whether it
  dedupes by name or loads both is unconfirmed — one weak source says
  it dedupes by path, which would mean doubles.
- Skills actually firing on description match in Cursor. (Codex:
  confirmed 2026-12-05, see "Evals".)
- Whether Cursor's built-in `goal`/`onboard` shadow ours.
- Codex's precedence when a name exists in both `.codex/skills/` and
  `.agents/skills/` — not documented anywhere we could find.
- Cursor drops a `/name`-invoked skill after one message ("fades" —
  `research/explain-skill-harness-mechanics.md`). explain's multi-turn
  loop relies on the agent restating the loop in its reply; check that
  holds in Cursor, and that Option+Enter (Custom Mode) is the fallback.
  Codex keeps injected skill text in history (verified in source).

## Decisions in force (don't change without asking)

- Rules and skills stay general — usable in other projects without
  editing. If a skill needs project-specific info, the answer is a setup
  step run with install.sh — and only if the need actually exists (so
  far it doesn't; `.env` for Jira is the one exception). The repo should
  stay simple and easy to explain.
- Everything lives in the skill folders — no scripts or config files in
  the group repo's backend//frontend/, no manual one-off steps (that's
  what killed mypy.ini and eslint). `.env.example` in the root is an
  explicit exception.
- No symlinks; two generated folders; checked into the group repo; one
  source + sync. Stack locked to FastAPI + React. Prescriptive beats
  flexible.
- Jira is the ticket source; GitHub issues are not used. The whole Jira
  API surface lives in `skills/ticket-platform/PLATFORM.md` — skills
  point there; switching platforms means rewriting one file.
  **Amended 2026-11-19:** Jira stays the default; `Ticket source: none`
  in the target's `AGENTS.project.md` is an explicit per-project opt-out
  for solo projects (ticketless mode, defined once in AGENTS.md). The
  project-settings file is the first real need for project-specific
  info — the installer writes a starter once and never overwrites it
  (starter added 2026-12-05).
- **Group repo:** conventional commits (see AGENTS.md). **This repo:**
  imperative subjects, no prefixes, no AI attribution. Don't mix them up.
- CI's setup steps assume a `backend/` + `frontend/` layout; the check
  itself doesn't.
- Session state goes through the handoff skill into `handoffs/`; this
  file is the durable home for backlog and decisions (decided
  2026-08-28 — replaced the old untracked `HANDOFF.md`).
- **Research notes stay local** (decided 2026-09-01): `research/` is
  gitignored and untracked — working material, never pushed. The old
  notes remain in the public remote's history; only a history rewrite
  would purge them.
- **After a red check** (decided 2026-08-28): triage fork, stated in
  check's Boundary section — small fix with known cause → fix inline in
  the active mode; unknown cause → in-loop (which carries the debugging
  discipline: red repro before fix, regression test recommended); new or
  bigger work → tickets. Exit gate: the fix is done only when the same
  check reruns green. Rejected: a dedicated diagnose skill (shadowing
  confirmed live, overlaps parked triage); a hard regression-test
  requirement (PR review settles it); routing text in consumers or
  AGENTS.md (one home in check).
- **The original intent is frozen** (decided 2026-12-06): nobody edits
  `## Original intent` in a project's `docs/intent.md`; a change is an
  appended entry on the user's yes, in its own commit.
- **An unattended run never drafts plans** (decided 2026-12-06): goal
  with no plan file and nobody to answer stops with a handoff.

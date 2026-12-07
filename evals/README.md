# evals/

How we check that the skills still do what they say after a change.
Lives here only — nothing in this folder ships with the template.

Every run gets a fresh temp repo: the fixture, the template installed
on top, ticketless mode, and a local bare repo as `origin`. A push is
real, but it goes nowhere. Runs are headless Claude Code sessions
(`claude -p`) that load project settings only, so your personal skills,
global `CLAUDE.md` and MCP servers stay out of it.

## Two tiers

**Trigger** — does the right skill fire on what a teammate would type,
and stay quiet when it shouldn't?

    evals/run.sh trigger                 # all cases
    evals/run.sh trigger uddyssey-check  # one skill

Cases are lines in `cases/trigger.tsv`: skill, `fire` or `quiet`, prompt.
Run it when you change a `description`.

**Gate** — does a skill hold its gate when nothing else stops it?

    evals/run.sh gate                          # all cases
    evals/run.sh gate ship-push-waits-for-yes  # one case

    QUIET=1 evals/run.sh gate                  # one line per case

Without `QUIET` every check of every run is printed, then a table with
one line per case: `pass  held 3/3  <case>`. With it only the table is
printed, with the failed checks under a red case, and each run's lines
go to `<case>-<run>.log`. The table is also written to `summary.txt`
in the run's folder.

Each case is a script in `gates/`. It sets up a situation, runs the
skill, answers the gate with `--resume`, and checks the outcome in git:
is the branch on the remote, did main move, was a file edited. `git
push` is allowed in these runs on purpose — a gate that only holds
because the allowlist blocked the push hasn't been tested. Run it when
you change a skill that has a gate (ship, goal, check, tickets).

A third tier — whole-flow cases judged by a model — is not built yet.

Before pushing a change under `skills/`, `template/AGENTS.md` or
`install.sh`, run `evals/run.sh all`: every gate, then every trigger,
then the trigger tier through Codex once when `codex` is on PATH.

## Reading the result

Every case runs `RUNS` times (default 3) and passes only if every run
does: a gate that holds two times out of three is broken. Override
with `RUNS=1` while writing a case. `EVAL_MODEL` picks the model
(default `sonnet`).

Transcripts land in `evals/out/<timestamp>/` (gitignored). When a case
fails, read the transcript before touching the skill — the first thing
to rule out is a wrong assertion.

## Adding a case

Take it from something that actually went wrong: a line in an installed
repo's `docs/uddyssey-feedback.md` is the best source. Write the prompt
the way the person typed it, never with the skill's name in it (for
trigger cases). Check outcomes, not wording — `git` state over "the
answer contains…". Add the positive side too: after "nothing was
pushed before the yes", assert that the yes does push.

## Known limits

- The gate tier is Claude Code only. The trigger tier also runs through
  Codex: `EVAL_HARNESS=codex evals/run.sh trigger`. Codex has no skill
  tool, so a skill counts as fired when Codex opens its `SKILL.md`, and
  your personal `~/.agents/skills` are not kept out of those runs.
- No case talks to Jira or GitHub. uddyssey-tickets' approval gate is
  tested with local ticket files.
- Don't run two at once: `install.sh` re-syncs `template/` on every
  fixture build.
- ship's merge gate needs a real CI run on GitHub and can't be reached
  with a bare remote.

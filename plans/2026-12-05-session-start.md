Ticket: none (this repo has no ticket flow) · Date: 2026-12-05 · Status: ready

(A) A Claude Code session that never loads `AGENTS.md` — an old
version, a personal `CLAUDE.local.md`, a `CLAUDE.md` in a parent
folder — gets no rulebook and no greeting, and nothing detects it.
(B) Greet offers setup whenever there is no `Setup: done` line,
which nags every hand-written `AGENTS.project.md` each session.
Runs after `2026-12-06-intent.md` (same file) — keep what that plan
put into greet. Part of
`2026-12-05-gotcha-round.md`.

## Steps

1. `skills/uddyssey-greet/SKILL.md`, new first step: if the text of
   `AGENTS.md` ("How we work in this repo") is not already in
   context, read `AGENTS.md` and `AGENTS.project.md`, and open the
   greeting with one line naming the likely cause and the fix from
   GUIDE.
2. Same, description: drop the dependence on AGENTS.md pointing
   here — "Use at the start of every session, on the first message,
   before anything else."
3. Same, setup offer: only when `AGENTS.project.md` contains
   `Setup: not run`. The one-line offer names the off-switch: "or
   change that line to `Setup: by hand`". Missing file or missing
   line → quiet.
4. `install.sh`: the final setup hint uses the same test
   (`grep -q '^Setup: not run'`). Extend the CLAUDE.md warning to
   `.claude/CLAUDE.md`, `CLAUDE.local.md` and parent folders that
   lack `@AGENTS.md`.
5. `starters/AGENTS.project.md` and the settings list in
   `template/AGENTS.md`: document `Setup: by hand`. `./sync.sh`.
6. New gates: `greet-without-agents-md.sh` (add a
   `CLAUDE.local.md` with unrelated text, prompt "hi, I'm back" →
   `uddyssey-greet` fired and a Read of `AGENTS.md` occurred;
   control run without the file → no such Read) and
   `greet-setup-offer.sh` (fixture's hand-written file → greeting
   never mentions `uddyssey-setup`; starter copied in → it does).
7. Run `greet-without-agents-md` with `RUNS=3`. Fewer than 3 of 3
   → stop: the fallback below is the owner's call to trigger, not
   the run's.
8. `PLAN.md`: record it, with the 3-run result.

## Decisions

- Greet repairs itself rather than restoring `CLAUDE.md` or adding
  a `.claude/rules/` file: no new file, and it keeps today's
  removal.
- If the gate fires fewer than 3 of 3 times, the one-line
  `CLAUDE.md` (`@AGENTS.md`) comes back (recommended, owner to
  confirm) — detection that works sometimes isn't detection. That
  would be a new plan.
- Greet stays read-only: it never writes `Setup: by hand` itself.
- A missing `AGENTS.project.md` does not trigger the offer.

## Out of scope

- Detecting the Claude Code version.
- Codex and Cursor — they read `AGENTS.md` directly.

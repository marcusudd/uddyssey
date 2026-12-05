---
name: uddyssey-in-loop
description: Freeform exploration mode — investigate, debug or prototype without the ticket workflow, delegating discovery and edits to subagents to keep the main context lean. Use when someone wants to explore, troubleshoot or experiment outside the ticket flow — "no ticket for this", "let's poke around", "just look into why…" — even when the first question looks small enough to answer directly, or when they ask for in-loop.
---

# uddyssey-in-loop

The mode for "we don't know yet" — exploring the codebase, chasing a bug,
trying an approach. No tickets, no plans, no formal gates. On activation,
acknowledge `Mode: IN-LOOP`, then take the user's question or direction.

Ephemeral: create no files or artifacts unless the user asks. Converse in
the user's language.

## Delegation

Keep the main context lean — delegate and work from the reports:

- Discovery and analysis go to explorer-style subagents. Skip discovery
  only when exact paths are already known; don't read broadly through
  source yourself. Report facts as short bullets with `file:line`
  references.
- Edits go to a scoped worker subagent. Give it a compact prompt: role
  and goal, allowed read/write paths, success criteria, and the report
  format (changed files, tests run, criteria met, blockers).
- Run independent subagents in parallel when their files and questions
  don't overlap; dependent ones sequentially.

All three team harnesses have subagents. On one that doesn't: read
narrowly and keep the context lean anyway.

## Code

Workers may write code, inside the repo's rules (AGENTS.md):

- No ticket → the code is throwaway: experiments and prototypes, never
  merged.
- Ticket exists (ticketless mode: a plan file exists) → the normal
  flow applies: branch with the Jira key (ticketless: the slug),
  checks, push through uddyssey-ship's gates. In-loop is a way of working, not
  an exemption from the workflow.

## Debugging

Chasing a bug with an unknown cause: before touching a fix, build a
reproduction that goes red on exactly that bug — a failing test, a
script, a curl call — and is fast to rerun. No red repro, no fix. A
regression test locked in before the fix is recommended, not
required. The fix is done when the repro is green and uddyssey-check
passes again.

## Harvest

When the session winds down — or a clear finding lands — summarize in
English what came out: findings, approaches validated or rejected, work
discovered. If work was discovered, offer the uddyssey-tickets skill (ticketless
mode: a grill and a plan file instead); its gate
applies as always. A half-formed plan goes through uddyssey-grill-me first. Never
create tickets yourself.

## Boundary

- A plan taking shape → uddyssey-grill-me
- A question the codebase can't answer (library behavior, API facts)
  → offer uddyssey-research (`../uddyssey-research/SKILL.md`)
- Real work discovered → uddyssey-tickets (ticketless mode: a plan file)
- Before claiming something works → uddyssey-check

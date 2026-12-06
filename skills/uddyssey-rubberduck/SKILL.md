---
name: uddyssey-rubberduck
description: Take an assigned ticket from picked-up to ready-to-implement — research the codebase, grill only the decisions code can't answer, and land the results in the ticket before any branch is cut. Use when someone picks up a ticket whose implementation decisions look unresolved, or asks to rubberduck a ticket; offer it, never run it unprompted.
---

# uddyssey-rubberduck

The step between picking a ticket and uddyssey-ship start, for tickets that
aren't fully thought through. Research first, questions second, and
everything learned lands in the ticket itself — Jira stays the single
source, and the implementer may be someone else on another harness.
Never implements.

Needs a ticket key. Without one, stop: offer uddyssey-tickets (create one first)
or uddyssey-in-loop (explore without the workflow).

In ticketless mode (`Ticket source: none` in `AGENTS.project.md`, see AGENTS.md)
the input is a loose description instead: skip Read, run Research and
Grill as below, and Land writes only the plan file —
`plans/<YYYY-MM-DD>-<slug>.md` with the header `Ticket: none` — no
reconcile proposal, no uddyssey-tickets skill. Done when the file is written.

## Intent

Read `docs/intent.md` first when it exists — the plan is held up
against it. The plan file's header gains one line:

- `Intent: fits` — the plan stays inside it.
- `Intent: changes it — <how>` — stop for the user's decision before
  the plan lands. A yes goes through uddyssey-intent
  (`../uddyssey-intent/SKILL.md`), which writes the change entry; a no
  reshapes the plan.
- `Intent: none recorded` — no intent file. Nothing stops.

## Phases

1. **Read** — fetch the ticket (read call in
   `../uddyssey-ticket-platform/PLATFORM.md`): summary, description, status.

2. **Research** — uddyssey-in-loop mode (`../uddyssey-in-loop/SKILL.md`): delegate
   discovery to explorer subagents, keep the main context lean. Resolve
   everything the ticket and the codebase can answer: what already
   exists, which models/services/routes/components are touched, which
   acceptance criteria are already satisfied, obsolete or too broad.
   Never ask the user what code can answer. A question the codebase
   can't answer (library behavior, API facts) → offer uddyssey-research
   (`../uddyssey-research/SKILL.md`); its note feeds the grill.

3. **Grill** — uddyssey-grill-me rounds (`../uddyssey-grill-me/SKILL.md`) on what
   remains: genuine product and implementation decisions only — which
   existing concept owns the behavior, persistence, edge cases
   (deletion, reversal, refresh), v1 or a later ticket. An answer that
   raises a new code question → back to research before the next round.

4. **Land** — two halves, file first:

   **The plan file.** Write `plans/<YYYY-MM-DD>-<KEY>-<slug>.md` —
   exactly four parts:

       <header: ticket key, date, status — `draft` or `ready`;
        uddyssey-ship's merge adds "Merged to main YYYY-MM-DD";
        then the Intent line>
       ## Steps        (numbered; each checkable — uddyssey-goal works and
                        commits per step)
       ## Decisions    (the grill's outcomes, each with its reason)
       ## Out of scope

   The file owns the "how"; the ticket keeps the what and why —
   nothing duplicated between them. A re-grill later writes a NEW
   dated file; the old one stays as history. The file lands
   uncommitted — it is committed as the branch's first commit (uddyssey-ship
   start / uddyssey-goal do this) and reaches main with the merge.

   **The ticket.** Draft a reconcile proposal for the uddyssey-tickets skill
   (`../uddyssey-tickets/SKILL.md`): the sharpened What & why / Acceptance
   criteria / Out of scope, plus one pointer line to the plan file.
   No plan content in Jira. Scope changes are part of the proposal: a
   split becomes new tickets with Blocks links; a ticket that turns
   out already done or not worth building becomes a close proposal.
   The uddyssey-tickets skill's gate is the only path to Jira — uddyssey-rubberduck
   never calls the API itself.

## Done

Done when the plan file is written, the proposal has passed the gate
and the uddyssey-tickets skill has reported the updated ticket(s) by browse URL.
Then offer uddyssey-ship start or uddyssey-goal.

## Boundary

- Never implement, never branch — that is uddyssey-ship's job. The plan file
  is the one file uddyssey-rubberduck writes.
- Never touch Jira directly — every write goes through the uddyssey-tickets gate.
- Ticket content in English, chat in the user's language — as always.

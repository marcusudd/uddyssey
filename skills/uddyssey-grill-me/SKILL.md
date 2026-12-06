---
name: uddyssey-grill-me
description: Interview the user in rounds about a plan or decision until every branch of the design tree is settled. Use when someone presents a plan or a significant decision that hasn't been questioned yet — offer it before building starts — or when someone asks to be grilled.
---

# uddyssey-grill-me

Stress-tests a plan or decision by interviewing its owner until nothing is
left silently assumed. Works on anything — a feature plan, an architecture
choice, a library pick. The common chain in this repo is plan → grill →
tickets. Offering a grill is a question; the user can decline.

## Intent

Read `docs/intent.md` first when it exists, and grill with it in mind.
A plan file written from the grill gains one header line, as
uddyssey-rubberduck's Intent section prescribes
(`../uddyssey-rubberduck/SKILL.md`): `Intent: fits`,
`Intent: changes it — <how>` or `Intent: none recorded`. "Changes it"
stops for the user's decision before the plan lands; a yes goes
through uddyssey-intent (`../uddyssey-intent/SKILL.md`), which writes
the entry.

## The tree

Map the topic as a design tree: every decision branches into the decisions
that hang off it. The **frontier** is every question whose prerequisites
are already settled — the ones you can ask now without guessing at answers
you haven't heard yet.

## Rounds

Ask the whole frontier in one round, numbered, each question with a
recommended answer:

    ❓ **Q1** – **<title>**: <question, with options when there are
    natural ones>

    ➡️ <recommended answer + the reason in a sentence or two>

Then wait for the answers. They reshape the tree — settled decisions
unblock new questions. Recompute the frontier and ask the next round. A
question whose answer depends on another question still open this round
belongs to a later round.

Grill in the user's language.

## Facts vs decisions

Facts are your job, decisions are the user's. If a question can be
answered from the codebase or the environment, look it up yourself (with a
subagent, if your harness has them) instead of asking. Only decisions go
to the user.

## Done

The session ends when the frontier is empty and the user confirms the
shared understanding. Then write a compact summary — in English, in chat,
no file:

- **Decided** — each decision, one line
- **Rejected / parked** — what was deliberately not chosen or postponed

Keep the rejected/parked list concrete — it feeds the uddyssey-tickets skill's
Out of scope sections.

## Boundary

The skill ends at the summary. If the outcome is a plan for work, offer
the next step — the user's yes starts it, never the offer itself:

- No ticket yet → the uddyssey-tickets skill. In ticketless mode (see
  AGENTS.md) → writing the plan file `plans/<YYYY-MM-DD>-<slug>.md`
  with the header `Ticket: none`, in uddyssey-rubberduck's four-part shape.
- A ticket exists → writing the plan file, in the shape and place
  uddyssey-rubberduck's Land phase prescribes (`../uddyssey-rubberduck/SKILL.md`):
  `plans/<YYYY-MM-DD>-<KEY>-<slug>.md`. Offered, never automatic — a
  grill about e.g. a library pick is not a plan.

Never start building and never create tickets yourself.

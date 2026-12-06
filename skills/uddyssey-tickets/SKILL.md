---
name: uddyssey-tickets
description: Draft tickets from a settled plan or a loose description and create them in the project backlog — Jira, or local ticket files — after explicit approval. Use when a plan has just been agreed and needs breaking into work items, when someone asks for a ticket, or when a revised plan may have invalidated open tickets — offer it when planning wraps up.
---

# uddyssey-tickets

Turns a plan into tickets in the project backlog — Jira issues by
default, markdown files in `tickets/` when the project says
`Ticket source: local`. A single ticket from a loose description is the
same flow with n=1.

In ticketless mode (`Ticket source: none` in `AGENTS.project.md`, see AGENTS.md)
there is nothing to create: say so, and offer uddyssey-grill-me and a plan file
(`plans/<YYYY-MM-DD>-<slug>.md`) instead.

Where tickets live and how to create, read and link them is in the
platform file: `../uddyssey-ticket-platform/PLATFORM.md` — it names the
reference for this project's ticket source. This skill is the workflow;
the platform file is how to talk to the tool.

## Slice

Input is whatever holds the plan: a plan file if one exists, otherwise
the conversation. Cut it into tickets where each ticket is a **vertical
slice** — a demoable path through the layers (route → service → UI, as
far as the feature reaches), sized for one working session. A ticket
nobody can demo on its own is two half-tickets; re-cut it.

Each ticket:

- **Summary** — a user story: `As a <role>, we need <X>, so we can <Y>`
  (e.g. "As a team, we need to decide on a framework for agentic
  workflows, so we can start building our agents").
- **Type** — Story (fall back to Task if the project has no Story type).
- **Description** — three sections, shown here in Jira's wiki markup
  (local ticket files use plain markdown headings, see the platform
  file):

      h2. What & why
      <what changes and why it matters, 2–4 sentences>

      h2. Acceptance criteria
      * <concrete, checkable statement — one per line>

      h2. Out of scope
      <what this ticket deliberately does not cover>

- **Dependencies** — which of the drafted tickets block it.
- English throughout. No labels, no estimates, no assignee — the team
  assigns and estimates in the planning meeting.

## Gate

Show the full draft: every ticket verbatim, plus the blocking edges.
Then ask numbered control questions, each with a recommended answer,
covering: granularity (any ticket to split or merge?), the blocking
edges, the order, and anything missing or to cut. With local ticket
files, the draft also says the backlog commit will be pushed to main,
so the one go covers the push. The user's go is the only path to
Create — for a single ticket too.

## Create

Create in dependency order (blockers first), capturing each new key,
then add the blocking links — the create and link calls are in the
platform file.

Done when every approved ticket exists with its links, each reported
back the way the platform file says (browse URL or file path) — and
nothing beyond the approved list was touched. Before the user's go,
nothing exists: no issue, no file in `tickets/`.

## Reconcile

When the plan behind existing tickets has changed: fetch the open
tickets (search call in the platform file), compare against the new
plan, and draft a proposal — create, update, or close each affected
ticket. The whole proposal passes the same Gate before anything is
touched. How to update, read and close is in the platform file.

## Boundary

The skill ends with tickets in the backlog. Branch, push and merge
are the uddyssey-ship skill's job.

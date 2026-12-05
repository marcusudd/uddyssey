---
name: uddyssey-tickets
description: Draft Jira tickets from a settled plan or a loose description and create them in the project backlog after explicit approval. Use when a plan has just been agreed and needs breaking into work items, when someone asks for a ticket, or when a revised plan may have invalidated open tickets — offer it when planning wraps up.
---

# uddyssey-tickets

Turns a plan into Jira issues in the project backlog. Jira is the source
of truth — the team works from the Scrum board, and GitHub issues are
not used. A single ticket from a loose description is the same flow with
n=1.

In ticketless mode (`Ticket source: none` in `AGENTS.project.md`, see AGENTS.md)
there is nothing to create: say so, and offer uddyssey-grill-me and a plan file
(`plans/<YYYY-MM-DD>-<slug>.md`) instead.

Credentials and every API call live in the platform file:
`../uddyssey-ticket-platform/PLATFORM.md`. This skill is the workflow; the
platform file is how to talk to the tool.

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
- **Description** — wiki markup, three sections:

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
edges, the order, and anything missing or to cut. The user's go is the
only path to Create — for a single ticket too.

## Create

Create in dependency order (blockers first), capturing each new key,
then add the blocking links — the create and link calls are in the
platform file.

Done when every approved ticket exists with its links, each reported
back by its browse URL — and nothing beyond the approved list was
touched.

## Reconcile

When the plan behind existing tickets has changed: fetch the open
tickets (search call in the platform file), compare against the new
plan, and draft a proposal — create, update, or close each affected
ticket. The whole proposal passes the same Gate before anything is
touched. Closing goes through transitions; update, read and transition
calls are all in the platform file.

## Boundary

The skill ends with tickets in the backlog. Branch, push and merge
are the uddyssey-ship skill's job.

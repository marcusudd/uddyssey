# Ticket platform

Where tickets live differs per project; what the skills do with them
doesn't. Skills (uddyssey-tickets, uddyssey-ship, uddyssey-rubberduck)
describe the workflow and point here for everything that touches a
ticket. This file says which reference to read.

Not a skill — there is no SKILL.md here, nothing to invoke. Reference
material only.

## Which file

Read the `Ticket source:` line in `AGENTS.project.md` at the repo root:

| `Ticket source:` | Tickets are | Read |
|---|---|---|
| `jira` — also when the line or the file is missing | Jira issues | `JIRA.md` |
| `local` | markdown files in `tickets/` | `LOCAL.md` |
| `none` | not used — ticketless mode, see AGENTS.md | nothing here |

Each reference covers the same operations under the same headings:
credentials, linking code to the ticket, read, create, link tickets,
search open, update and close, reporting. A skill that says "the create
call in the platform file" means that heading in the file above.

## When the source is unusable

If the source is `jira` and the credentials are missing, stop — never
fall back to another source by yourself. Say what is missing, and offer
the two ways out: fill in `.env` (see `JIRA.md`), or switch this project
to local ticket files. Switching means writing `Ticket source: local`
into `AGENTS.project.md`, and only on the user's yes: it changes where
the whole team's backlog lives.

## Status

Who moves a ticket's status depends on the source, and each reference
says so. In Jira the team drags cards on the board and no skill touches
status. Local ticket files have no board, so uddyssey-ship keeps their
status line current.

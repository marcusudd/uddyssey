# Ticket platform — local files

Used when `AGENTS.project.md` says `Ticket source: local`. Tickets are
markdown files in `tickets/` at the repo root, committed like any other
file. No account, no network, no credentials.

## Set up

Run once per project, by uddyssey-setup.

1. Ask for a key prefix — two to five capital letters, usually short
   for the project's name. Write `Ticket prefix: <PREFIX>` into
   `AGENTS.project.md`; without the line the prefix is `T`.
2. Create `tickets/` with a `.gitkeep` so the folder exists in git.

## Credentials

None.

## The file

`tickets/<KEY>-<slug>.md` — for example `tickets/T-12-login-endpoint.md`.

- **Key:** a prefix, a dash, a running number. The prefix is the
  `Ticket prefix:` line in `AGENTS.project.md`, `T` when there is none.
  Uppercase, as everywhere else.
- **Number:** one higher than the highest number in `tickets/`, counting
  every file there whatever its status. Never reuse a number.
- **Slug:** lowercase ASCII, words joined by dashes, three or four words.

Shape:

    # T-12 · As a <role>, we need <X>, so we can <Y>

    Status: todo
    Blocked by: T-9, T-10
    Created: 2026-01-31

    ## What & why
    <what changes and why it matters, 2–4 sentences>

    ## Acceptance criteria
    - <concrete, checkable statement — one per line>

    ## Out of scope
    <what this ticket deliberately does not cover>

Plain markdown — the wiki markup in the uddyssey-tickets skill's draft
(`h2.`, `*`) is Jira's and is not used here. `Blocked by:` is left out
when nothing blocks the ticket.

## Linking — how code reaches the ticket

The key in the branch name, same as everywhere:
`feature/T-12-login-endpoint`. Nothing syncs — the link is that a
person or `git log --all --grep` can find one from the other.

## Read a ticket

    ls tickets/T-12-*.md

then read the file. No match → the ticket doesn't exist; say so.

## Create a ticket

Write the file in the shape above with `Status: todo`. Several tickets
in one go get consecutive numbers, blockers first.

New tickets are committed straight to main, as a commit that contains
nothing but files under `tickets/` — the one kind of commit that
reaches main without uddyssey-ship's merge gates, because a backlog
that only exists on someone's feature branch is no backlog:

    git switch main && git pull
    git add tickets/ && git commit -m "docs: add tickets T-12, T-13"

If the working tree has other uncommitted work, or the current branch
isn't main and switching would disturb it, don't force it: leave the
files uncommitted and tell the user they need committing on main.
Never push the commit unasked.

## Link tickets

"A blocks B" is one line in B's file: `Blocked by: A`. Several blockers
are comma-separated. There is no second entry in A.

## Search open tickets

    grep -L "^Status: done" tickets/*.md

lists every ticket that is not done; read the first line of each for
key and summary.

## Update and close

Edit the file. Status values, and nothing else: `todo`, `doing`, `done`,
`dropped`. A dropped ticket keeps its file and gets one line under the
status saying why. Edits to existing tickets go to main the same way as
new ones.

uddyssey-ship keeps the status current — see its start and merge modes:
`doing` when the branch is cut, `done` in the commit that records the
merge.

## Reporting

A ticket is reported back by its path: `tickets/T-12-login-endpoint.md`.

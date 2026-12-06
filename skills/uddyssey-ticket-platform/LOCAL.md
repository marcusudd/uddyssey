# Ticket platform — local files

Used when `AGENTS.project.md` says `Ticket source: local`. Tickets are
markdown files in `tickets/` at the repo root, committed like any other
file. No account and no credentials; the only network is git's own
fetch and push to `origin`.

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
- **Number:** after `git fetch`, one higher than the highest number in
  local `tickets/` and on `origin/main`
  (`git ls-tree -r --name-only origin/main tickets/`), counting every
  file whatever its status. No remote → local `tickets/` only. Never
  reuse a number.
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

then read the file. No match → the ticket doesn't exist; say so. Two
files for one key → stop and report both paths (see Duplicate keys).

## Create a ticket

New tickets are committed straight to main and pushed, as a commit
that contains nothing but files under `tickets/` — the one kind of
commit that reaches main without uddyssey-ship's merge gates, because
a backlog that only exists on someone's machine is no backlog. The
user's yes at the tickets gate covers the push. In this order:

1. Fetch: `git switch main && git pull`.
2. Number: take the next number as described under The file. Several
   tickets in one go get consecutive numbers, blockers first.
3. Write each file in the shape above with `Status: todo`.
4. Commit: `git add tickets/ && git commit -m "docs: add tickets T-12, T-13"`
5. Push: `git push origin main`.

Push rejected → `git pull --rebase`; if one of your new keys now
exists twice, renumber your own unpushed files to the next free
numbers (file name, title line, any `Blocked by:` among them), amend,
and push again. Push impossible — no remote, or main is protected —
leave the commit on local main and say so.

If the working tree has other uncommitted work, or the current branch
isn't main and switching would disturb it, don't force it: leave the
files uncommitted and tell the user they need committing on main and
pushing.

## Duplicate keys

Two files with one key — two people numbered from the same state. The
file that reached main first keeps the key (`git log --diff-filter=A
--format=%h -- <path>` on main), unless only the other one has a
branch or `Status: doing`; then that one keeps it. Both have branches
→ ask which keeps it.

The other file moves to the next free number: `git mv` to the new
name, the title line, and any `Blocked by:` that meant it. Propose the
move with the old and new key and do it only on the user's yes,
committed and pushed like a new ticket.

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

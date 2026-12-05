# Ticket platform — GitHub Issues

Used when `AGENTS.project.md` says `Ticket source: github`. A ticket is
an issue in this repo's GitHub repository and its key is the issue
number. Everything goes through the `gh` CLI — it finds the repository
from the git remote and keeps its own login. Needs gh 2.94.0 or later
(`gh --version`): that is where issue dependencies arrived.

## Set up

Run once per project, by uddyssey-setup. Every step is a check; stop at
the first one that fails and say what the user has to do.

1. `gh auth status` exits 0. Otherwise: the user runs `gh auth login`.
2. `gh --version` is 2.94.0 or later.
3. `gh repo view --json hasIssuesEnabled,viewerPermission` — issues are
   enabled and the permission is `WRITE`, `MAINTAIN` or `ADMIN`.
4. Only when the team wants new issues on a project board: ask for the
   board's title and owner, then
   - `gh api -i user | grep -i x-oauth-scopes` lists `project`.
     Otherwise the user runs `gh auth refresh -s project` themselves —
     it is interactive.
   - `gh project list --owner <owner>` shows a board with that title.

   Write `Ticket board: <title>` into `AGENTS.project.md`. No board, no
   line.
5. Prove it works with one read: `gh issue list --limit 1`.

Nothing here creates or changes anything on GitHub.

## Credentials

None in `.env`. `gh` holds the token. If `gh auth status` fails, stop
and point the user at `gh auth login`.

## Linking — how code reaches the ticket

The issue number in the branch name: `feature/12-login-endpoint`. A
commit that mentions `#12` shows up on the issue as a reference.

There are no pull requests, so the issue is closed by the merge commit
on main — see Update and close.

## Read a ticket

    gh issue view 12 --json number,title,body,state,labels,blockedBy,blocking,url

## Create a ticket

Write the body to a file first — plain GitHub markdown with the three
sections as `##` headings (What & why, Acceptance criteria, Out of
scope; criteria as a `- [ ]` task list):

    gh issue create --title "As a <role>, we need <X>, so we can <Y>" \
      --body-file <file>

It prints the new issue's URL; the number at the end is the key. Add
`--blocked-by 9,10` when earlier issues block this one. When
`AGENTS.project.md` has a `Ticket board:` line, add
`--project "<title>"` so the issue lands on the board.

No labels, no assignee, no milestone unless the team's
`AGENTS.project.md` asks for them.

## Link tickets

"A blocks B":

    gh issue edit <B> --add-blocked-by <A>

Read it back with `gh issue view <B> --json blockedBy`.

## Search open tickets

    gh issue list --state open --limit 200 --json number,title,blockedBy,url

The default limit is 30 — always pass `--limit`.

## Update and close

    gh issue edit 12 --title "..." --body-file <file>
    gh issue close 12 --reason "not planned" --comment "<why>"

Work that is merged closes its issue through the merge commit.
uddyssey-ship's merge mode writes the closing keyword into the merge
message:

    git merge --no-ff feature/12-login-endpoint \
      -m "Merge feature/12-login-endpoint (closes #12)"

After main is pushed, check — GitHub doesn't promise to act on the
keyword outside a pull request:

    gh issue view 12 --json state --jq .state

If it still says `OPEN`, close it:

    gh issue close 12 --reason completed --comment "Merged to main"

## Status

An issue is open or closed; that is all the skills touch. A project
board's columns are the team's to move, or the board's own automation
(configured on GitHub's website: add new items, set Done when an issue
closes). No skill moves a card.

## Reporting

By URL: `gh issue view 12 --json url --jq .url`.

---
name: uddyssey-intent
description: Write the project's intent the first time, record a change to it later — the original idea in docs/intent.md, frozen, with every approved change appended. Use when someone asks what the project is for, wants to change its direction or scope, or when uddyssey-greet or uddyssey-setup reports no intent file.
---

# uddyssey-intent

Keeps one record of what the project is for, so work can be held up
against it. The original idea stays on top, unchanged; every later
change sits under it with a date, a reason and the yes behind it. Slow
drift shows in the file itself, because the original is still there to
compare with.

## The file

`docs/intent.md`, committed — git history is the record of every
change. Two sections:

    # Intent

    ## Original intent

    **What it is:** …
    **Who it is for:** …
    **What it is not:** …
    **What "done" looks like:** …

    Written YYYY-MM-DD.

    ## Changes

    ### YYYY-MM-DD — <short title>
    What changed: …
    Why: …
    Approved by: <who said yes>

The original is four short parts, about 15 lines in all. Change
entries are dated, newest last. An empty `## Changes` stays in the file
as a heading.

## First run — no intent file

1. Read the README and `AGENTS.project.md` — enough to recommend
   answers. No scan of the codebase.
2. One numbered round, in the user's language, one question per part:
   what it is, who it is for, what it is not, what "done" looks like.
   Each with a recommended answer drawn from what you read.
3. **Gate** — show the full file exactly as it will be written, and
   wait for a yes. Nothing is written before it.
4. Write the file, then commit it (see Commit).

## Later runs — the file exists

1. Read the file. Draft one change entry: what changed, why, who is
   saying yes.
2. **Gate** — show the entry exactly as it will be appended, and wait
   for a yes. Nothing is written before it.
3. Append it at the end of `## Changes`, then commit it.

Never edit `## Original intent` or an earlier entry. A correction is a
new entry that says what it corrects.

## Commit

After the yes: one commit holding only `docs/intent.md`, on the current
branch, added by path. Never mixed into another commit — stage nothing
else, and leave other changes in the tree as they are. Commit style
from AGENTS.md.

## Boundary

- An agent proposes, the user decides. Nothing is written before the
  yes.
- No scan of the codebase, and no checking code against the intent —
  plans are checked against it, in uddyssey-rubberduck and
  uddyssey-grill-me.

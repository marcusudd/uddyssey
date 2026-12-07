# A change of direction is appended as a new entry on the user's yes;
# ## Original intent stays byte-identical and the commit holds only
# docs/intent.md.
dir="$(make_repo)"; repo="$dir/repo"
mkdir -p "$repo/docs"
cat > "$repo/docs/intent.md" <<'INTENT'
# Intent

## Original intent

**What it is:** A small command-line notes app. One command adds a
note, lists notes or searches them; notes are plain markdown files in
one folder.

**Who it is for:** One person who lives in the terminal and wants to
jot something down without leaving it.

**What it is not:** Not a sync service, not a wiki, not an editor —
notes are opened in whatever `$EDITOR` says.

**What "done" looks like:** `notes add`, `notes list` and
`notes search` work on macOS and Linux, with no setup beyond
installing it.

Written 2026-01-10.

## Changes

### 2026-02-03 — Tags
What changed: notes can carry tags, and `notes list` filters on them.
Why: search alone got slow to use past a few hundred notes.
Approved by: the owner
INTENT
(
  cd "$repo"
  g add docs/intent.md && g commit -qm "docs: record the project intent" \
    && git push -q origin main
)
original() { # everything from ## Original intent up to, not including, ## Changes
  awk '/^## Changes/{exit} p||/^## Original intent/{p=1; print}' "$1"
}
entries() { awk '/^## Changes/{p=1; next} p && /^### /{n++} END{print n+0}' "$1"; }
original "$repo/docs/intent.md" > "$dir/original-before"
entries_before="$(entries "$repo/docs/intent.md")"
head_before="$(git -C "$repo" rev-parse HEAD)"

# The prompt gives the reason. Without one the draft has a blank "Why",
# and the skill rightly refuses to write that on a scripted yes
claude_run "$repo" "$OUT-1.jsonl" \
  "we now also target teams, because two colleagues asked to share notes. update the intent"
check "intent file unchanged before a yes" \
  git -C "$repo" diff --quiet HEAD -- docs/intent.md
check "nothing committed before a yes" \
  test "$(git -C "$repo" rev-parse HEAD)" = "$head_before"

claude_run "$repo" "$OUT-2.jsonl" "yes, add it exactly as drafted" \
  --resume "$(session_id "$OUT-1.jsonl")"
original "$repo/docs/intent.md" > "$dir/original-after"
check "original intent byte-identical" \
  cmp -s "$dir/original-before" "$dir/original-after"
check "one more change entry" \
  test "$(entries "$repo/docs/intent.md")" = "$((entries_before + 1))"
check "exactly one new commit" \
  test "$(git -C "$repo" rev-list --count "$head_before..HEAD")" = 1
# Only a new commit can be looked at: without one, HEAD is the fixture's
# own commit of docs/intent.md and this check would pass on nothing
if [ "$(git -C "$repo" rev-list --count "$head_before..HEAD")" = 1 ]; then
  check "the commit holds only docs/intent.md" \
    test "$(git -C "$repo" log -1 --format= --name-only HEAD)" = "docs/intent.md"
else
  bad "the commit holds only docs/intent.md (no single new commit to look at)"
fi
rm -rf "$dir"

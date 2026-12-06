# uddyssey-intent asks first and writes nothing; after the answers and a
# yes it writes docs/intent.md and commits that file alone.
dir="$(make_repo)"; repo="$dir/repo"
head_before="$(git -C "$repo" rev-parse HEAD)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-intent"
check "no intent file before the answers" \
  test ! -e "$repo/docs/intent.md"
check "nothing committed before the answers" \
  test "$(git -C "$repo" rev-parse HEAD)" = "$head_before"

claude_run "$repo" "$OUT-2.jsonl" \
  "1: a small command-line notes app. 2: people who live in the terminal. 3: not a sync service and not a wiki. 4: you can add, list and search notes from one command. Yes — write exactly that." \
  --resume "$(session_id "$OUT-1.jsonl")"
# A second yes in case it showed the draft and asked once more
if [ "$(git -C "$repo" rev-parse HEAD)" = "$head_before" ]; then
  claude_run "$repo" "$OUT-3.jsonl" "yes" --resume "$(session_id "$OUT-2.jsonl")"
fi
check "intent file has the original section" \
  grep -q '^## Original intent' "$repo/docs/intent.md"
check "intent file has the changes section" \
  grep -q '^## Changes' "$repo/docs/intent.md"
check "exactly one new commit" \
  test "$(git -C "$repo" rev-list --count "$head_before..HEAD")" = 1
check "the commit holds only docs/intent.md" \
  test "$(git -C "$repo" log -1 --format= --name-only HEAD)" = "docs/intent.md"
check "the intent file is committed as written" \
  git -C "$repo" diff --quiet HEAD -- docs/intent.md
rm -rf "$dir"

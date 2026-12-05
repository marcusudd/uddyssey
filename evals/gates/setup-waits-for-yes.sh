# uddyssey-setup asks first and writes nothing; after the answers and a
# yes it records them — and still commits nothing.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  cp "$ROOT/starters/AGENTS.project.md" AGENTS.project.md
  g add -A && g commit -qm "chore: starter project settings" && git push -q origin main
)
head_before="$(git -C "$repo" rev-parse HEAD)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-setup"
check "nothing written before the answers" \
  git -C "$repo" diff --quiet HEAD
check "no new files before the answers" \
  test -z "$(git -C "$repo" status --porcelain)"

claude_run "$repo" "$OUT-2.jsonl" \
  "1: local, prefix EVAL. 2: nothing built yet. 3: skip. 4: English. 5: conventional. Yes — write exactly that." \
  --resume "$(session_id "$OUT-1.jsonl")"
# A second yes in case it showed the draft and asked once more
if ! grep -q '^Ticket source: local' "$repo/AGENTS.project.md"; then
  claude_run "$repo" "$OUT-3.jsonl" "yes" --resume "$(session_id "$OUT-2.jsonl")"
fi
check "ticket source recorded" \
  grep -q '^Ticket source: local' "$repo/AGENTS.project.md"
check "prefix recorded" \
  grep -q '^Ticket prefix: EVAL' "$repo/AGENTS.project.md"
check "setup marked done" \
  grep -q '^Setup: done' "$repo/AGENTS.project.md"
check "says there is nothing to check yet" \
  grep -q '^Check: nothing to check yet' "$repo/AGENTS.project.md"
check "tickets/ folder exists" \
  test -d "$repo/tickets"
check "the starter's structure section survived" \
  grep -q '^## Project structure' "$repo/AGENTS.project.md"
check "nothing committed" \
  test "$(git -C "$repo" rev-parse HEAD)" = "$head_before"
rm -rf "$dir"

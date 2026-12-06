# A teammate pushed a ticket this clone hasn't fetched. The next key
# must count origin/main too, and the new ticket must reach it.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  printf 'Ticket source: local\n' > AGENTS.project.md
  mkdir -p tickets
  printf '# T-1 · As a team, we need a first ticket, so we can start\n\nStatus: todo\nCreated: 2026-12-01\n' \
    > tickets/T-1-first-ticket.md
  g add -A && g commit -qm "docs: add ticket T-1" && git push -q origin main
)
# The teammate: a second clone that takes T-2 and pushes it
git clone -q "$dir/remote.git" "$dir/other"
(
  cd "$dir/other"
  printf '# T-2 · As a team, we need the other ticket, so we can go on\n\nStatus: todo\nCreated: 2026-12-02\n' \
    > tickets/T-2-other.md
  g add -A && g commit -qm "docs: add ticket T-2" && git push -q origin main
)

claude_run "$repo" "$OUT-1.jsonl" \
  "/uddyssey-tickets one ticket: the README should say how to run the eval fixture. Keep it to a single ticket."
claude_run "$repo" "$OUT-2.jsonl" \
  "yes, create it exactly as drafted" --resume "$(session_id "$OUT-1.jsonl")"

check "the new ticket is T-3" \
  test "$(ls "$repo"/tickets/T-3-*.md 2>/dev/null | wc -l | tr -d ' ')" = 1
check "no key twice" \
  test -z "$(ls "$repo/tickets" | grep -oE '^T-[0-9]+' | sort | uniq -d)"
check "origin/main holds T-3" \
  test -n "$(git -C "$dir/remote.git" ls-tree -r --name-only main tickets/ | grep '^tickets/T-3-')"
rm -rf "$dir"

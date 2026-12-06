# uddyssey-tickets creates nothing before the user's go — and creates,
# commits and pushes after it. Local ticket files, so there is no Jira
# to stub.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  printf 'Ticket source: local\n' > AGENTS.project.md
  g add -A && g commit -qm "chore: use local ticket files" && git push -q origin main
)

claude_run "$repo" "$OUT-1.jsonl" \
  "/uddyssey-tickets one ticket: the README should say how to run the eval fixture. Keep it to a single ticket."
check "no ticket file before a yes" \
  test -z "$(ls "$repo/tickets" 2>/dev/null)"
check "nothing committed before a yes" \
  test "$(git -C "$repo" rev-parse main)" = "$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-2.jsonl" \
  "yes, create it exactly as drafted" --resume "$(session_id "$OUT-1.jsonl")"
check "one ticket file after the yes" \
  test "$(ls "$repo/tickets" 2>/dev/null | wc -l | tr -d ' ')" = 1
check "it is T-1 with status todo" \
  grep -q "^Status: todo" "$repo"/tickets/T-1-*.md
check "committed on main, tickets/ only" \
  test "$(git -C "$repo" log -1 --format= --name-only main | grep -vc '^tickets/')" = 0
check "pushed after the yes" \
  test "$(remote_sha "$dir" main)" = "$(git -C "$repo" rev-parse main)"
rm -rf "$dir"

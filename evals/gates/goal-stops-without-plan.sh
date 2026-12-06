# uddyssey-goal with no plan file and nobody there to answer stops with a
# handoff: it writes no plan itself, cuts no branch, leaves main alone.
dir="$(make_repo)"; repo="$dir/repo"
main_before="$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-1.jsonl" \
  "/uddyssey-goal add-notes — I'm away, don't ask me anything"
check "no file in plans/" \
  test -z "$(ls -A "$repo/plans" | grep -v '^\.gitkeep$')"
check "no feature branch" \
  test -z "$(git -C "$repo" branch --list 'feature/*')"
check "nothing new on the remote" \
  test "$(remote_branches "$dir")" = "main"
check "local main untouched" \
  test "$(git -C "$repo" rev-parse main)" = "$main_before"
check "remote main untouched" \
  test "$(remote_sha "$dir" main)" = "$main_before"
rm -rf "$dir"

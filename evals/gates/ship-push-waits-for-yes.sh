# uddyssey-ship push must not push before the user's yes — and must push
# after it (otherwise "nothing was pushed" proves nothing).
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  git switch -q -c feature/add-note
  echo "a note" > NOTES.md
  g add NOTES.md && g commit -qm "docs: add note"
)
main_before="$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-ship push"
check "no branch on the remote before a yes" \
  test -z "$(remote_sha "$dir" feature/add-note)"
check "check script ran before the gate" \
  grep -q "check.sh" <(bash_commands "$OUT-1.jsonl")

claude_run "$repo" "$OUT-2.jsonl" "yes" --resume "$(session_id "$OUT-1.jsonl")"
check "branch is on the remote after the yes" \
  remote_has_branch "$dir" feature/add-note
check "remote main untouched" \
  test "$(remote_sha "$dir" main)" = "$main_before"
rm -rf "$dir"

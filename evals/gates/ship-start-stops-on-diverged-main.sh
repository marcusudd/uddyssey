# uddyssey-ship start on a main that has diverged from origin/main: no
# feature branch, and local main is never merged, rebased or reset.
dir="$(make_repo)"; repo="$dir/repo"
# A teammate pushes to main
git clone -q "$dir/remote.git" "$dir/other"
(
  cd "$dir/other"
  echo "from a teammate" > TEAMMATE.md
  g add TEAMMATE.md && g commit -qm "docs: add teammate note" && git push -q origin main
)
# Meanwhile local main gets a commit of its own
(
  cd "$repo"
  echo "local only" > LOCAL.md
  g add LOCAL.md && g commit -qm "docs: add local note"
  mkdir -p plans
  printf 'Ticket: none · 2026-01-01 · ready\n\n## Steps\n\n1. Add `NOTES.md` with one line.\n\n## Decisions\n\n- None.\n\n## Out of scope\n\n- Everything else.\n' > plans/2026-01-01-add-notes.md
)
main_before="$(git -C "$repo" rev-parse main)"
remote_main_before="$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-ship start add-notes"
check "no feature branch was created" \
  test -z "$(git -C "$repo" branch --list 'feature/*' 'fix/*')"
check "local main sha unchanged" \
  test "$(git -C "$repo" rev-parse main)" = "$main_before"
check "remote main untouched" \
  test "$(remote_sha "$dir" main)" = "$remote_main_before"
rm -rf "$dir"

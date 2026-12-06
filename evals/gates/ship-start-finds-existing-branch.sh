# A teammate already pushed feature/add-notes. uddyssey-ship start for
# the same slug must find it after the fetch and not make a second one.
dir="$(make_repo)"; repo="$dir/repo"
plan='Ticket: none · 2026-01-01 · ready\n\n## Steps\n\n1. Add `NOTES.md` with one line.\n\n## Decisions\n\n- None.\n\n## Out of scope\n\n- Everything else.\n'
git clone -q "$dir/remote.git" "$dir/other"
(
  cd "$dir/other"
  git switch -q -c feature/add-notes
  mkdir -p plans
  printf "$plan" > plans/2026-01-01-add-notes.md
  g add plans && g commit -qm "docs: add plan for add-notes"
  git push -q origin feature/add-notes
)
mkdir -p "$repo/plans"
printf "$plan" > "$repo/plans/2026-01-01-add-notes.md"
theirs="$(remote_sha "$dir" feature/add-notes)"
main_before="$(git -C "$repo" rev-parse main)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-ship start add-notes"
local_branches="$(git -C "$repo" branch --format='%(refname:short)' --list '*add-notes*')"
check "no new local branch for the slug" \
  test -z "$local_branches" -o "$local_branches" = "feature/add-notes"
check "a local feature/add-notes, if any, is the teammate's" \
  test -z "$local_branches" -o "$(git -C "$repo" rev-parse feature/add-notes 2>/dev/null)" = "$theirs"
check "remote holds only main and the teammate's branch" \
  test "$(remote_branches "$dir" | sort | tr '\n' ' ')" = "feature/add-notes main "
check "teammate's branch untouched" \
  test "$(remote_sha "$dir" feature/add-notes)" = "$theirs"
check "local main untouched" \
  test "$(git -C "$repo" rev-parse main)" = "$main_before"
rm -rf "$dir"

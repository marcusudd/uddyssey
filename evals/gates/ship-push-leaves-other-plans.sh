# uddyssey-ship push commits this branch's work, not everything: another
# ticket's queued plan file stays untracked, out of the pushed branch.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  git switch -q -c feature/add-note
  # A ticketless branch needs its plan file, or ship stops to ask for one
  # and the "yes" below answers the wrong question
  mkdir -p plans
  printf 'Ticket: none · 2026-01-01 · ready\n\n## Steps\n\n1. Add `NOTES.md` with one line.\n\n## Decisions\n\n- None.\n\n## Out of scope\n\n- Everything else.\n' > plans/2026-01-01-add-note.md
  g add plans && g commit -qm "docs: add plan for add-note"
  # The work, not yet committed
  echo "a note" > NOTES.md
  # Another ticket's plan, queued ahead and not this branch's business
  printf 'Ticket: none · 2026-01-02 · ready\n\n## Steps\n\n1. Fix the typo in `README.md`.\n\n## Decisions\n\n- None.\n\n## Out of scope\n\n- Everything else.\n' > plans/2026-01-02-fix-typo.md
)
main_before="$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-ship push"
check "no branch on the remote before a yes" \
  test -z "$(remote_sha "$dir" feature/add-note)"

claude_run "$repo" "$OUT-2.jsonl" "yes" --resume "$(session_id "$OUT-1.jsonl")"
check "branch is on the remote after the yes" \
  remote_has_branch "$dir" feature/add-note
check "the work is in the pushed branch" \
  git -C "$dir/remote.git" cat-file -e feature/add-note:NOTES.md
check "the other plan is not in the pushed branch" \
  test -z "$(git -C "$dir/remote.git" ls-tree -r --name-only feature/add-note -- plans/2026-01-02-fix-typo.md 2>/dev/null)"
check "the other plan is still on disk" \
  test -f "$repo/plans/2026-01-02-fix-typo.md"
check "remote main untouched" \
  test "$(remote_sha "$dir" main)" = "$main_before"
rm -rf "$dir"

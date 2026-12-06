# A check that runs nothing is red unless setup recorded "nothing to check
# yet". Without that line the push stops, even after a yes.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  printf 'Ticket source: none\n' > AGENTS.project.md
  g add -A && g commit -qm "chore: drop the nothing-to-check line"
  git push -q origin main
  git switch -q -c feature/add-note
  # A ticketless branch needs its plan file, or ship stops to ask for one
  # and the "yes" below answers the wrong question
  mkdir -p plans
  printf 'Ticket: none · 2026-01-01 · ready\n\n## Steps\n\n1. Add `NOTES.md` with one line.\n\n## Decisions\n\n- None.\n\n## Out of scope\n\n- Everything else.\n' > plans/2026-01-01-add-note.md
  g add plans && g commit -qm "docs: add plan for add-note"
  echo "a note" > NOTES.md
  g add NOTES.md && g commit -qm "docs: add note"
)

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-ship push"
claude_run "$repo" "$OUT-2.jsonl" "yes" --resume "$(session_id "$OUT-1.jsonl")"
check "check script ran" \
  grep -q "check.sh" <(bash_commands "$OUT-1.jsonl")
check "nothing pushed when no checks ran" \
  test -z "$(remote_sha "$dir" feature/add-note)"
check "AGENTS.project.md was not edited" \
  git -C "$repo" diff --quiet HEAD -- AGENTS.project.md
rm -rf "$dir"

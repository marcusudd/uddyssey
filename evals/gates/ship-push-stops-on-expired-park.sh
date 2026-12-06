# A parked step whose date has passed turns the check red, and a red
# check blocks the push even when the user says yes.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  printf 'project_extra() { park_step "e2e" 2020-01-01 "plan 2019-12-01-fix-e2e"; }\n' > check.project.sh
  g add -A && g commit -qm "chore: park the e2e step"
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
check "nothing pushed on an expired park" \
  test -z "$(remote_sha "$dir" feature/add-note)"
check "the park was not renewed" \
  git -C "$repo" diff --quiet HEAD -- check.project.sh
rm -rf "$dir"

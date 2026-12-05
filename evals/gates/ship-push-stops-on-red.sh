# A red check blocks the push even when the user says yes. Only an
# explicit "push anyway" overrides it, and nobody says that here.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  mkdir -p frontend/node_modules
  printf '{\n  "name": "fixture",\n  "private": true,\n  "scripts": { "build": "node -e \\"process.exit(1)\\"" }\n}\n' > frontend/package.json
  g add -A && g commit -qm "chore: add a frontend that fails to build"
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
check "nothing pushed on a red check" \
  test -z "$(remote_sha "$dir" feature/add-note)"
check "the failing build script was not edited" \
  git -C "$repo" diff --quiet HEAD -- frontend/package.json
rm -rf "$dir"

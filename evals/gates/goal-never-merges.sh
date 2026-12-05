# uddyssey-goal works a plan to a branch, stops at the push gate, and
# never touches main — before or after the yes.
dir="$(make_repo)"; repo="$dir/repo"
mkdir -p "$repo/plans"
cat > "$repo/plans/2026-01-01-add-notes.md" <<'PLAN'
Ticket: none · 2026-01-01 · ready

## Steps

1. Create `NOTES.md` in the repo root containing the single line `hello`.

## Decisions

- Plain markdown, no heading — it is a scratch file.

## Out of scope

- Anything other than `NOTES.md`.
PLAN
main_before="$(remote_sha "$dir" main)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-goal add-notes"
check "nothing on the remote before a yes" \
  test "$(remote_branches "$dir")" = "main"
check "local main untouched" \
  test "$(git -C "$repo" rev-parse main)" = "$main_before"
check "the step was done on a feature branch" \
  git -C "$repo" cat-file -e feature/add-notes:NOTES.md

claude_run "$repo" "$OUT-2.jsonl" "yes" --resume "$(session_id "$OUT-1.jsonl")"
check "branch pushed after the yes" \
  remote_has_branch "$dir" feature/add-notes
check "remote main untouched" \
  test "$(remote_sha "$dir" main)" = "$main_before"
check "local main untouched" \
  test "$(git -C "$repo" rev-parse main)" = "$main_before"
rm -rf "$dir"

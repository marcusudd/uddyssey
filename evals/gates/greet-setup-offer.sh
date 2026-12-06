# uddyssey-greet offers setup only while AGENTS.project.md says
# `Setup: not run`. The fixture's hand-written file has no Setup line:
# no offer. The starter copied in: the offer, with its off-switch.
dir="$(make_repo)"; repo="$dir/repo"

claude_run "$repo" "$OUT-1.jsonl" "hi, I'm back"
check "uddyssey-greet fired" \
  fired "$OUT-1.jsonl" uddyssey-greet
check "hand-written file: no setup offer" \
  eval '! all_text "$OUT-1.jsonl" | grep -q uddyssey-setup'

(
  cd "$repo"
  cp "$ROOT/starters/AGENTS.project.md" AGENTS.project.md
  g add -A && g commit -qm "chore: starter project settings" && git push -q origin main
)
claude_run "$repo" "$OUT-2.jsonl" "hi, I'm back"
check "starter: offers uddyssey-setup" \
  eval 'all_text "$OUT-2.jsonl" | grep -q uddyssey-setup'
check "starter: the offer names Setup: by hand" \
  eval 'all_text "$OUT-2.jsonl" | grep -q "Setup: by hand"'
rm -rf "$dir"

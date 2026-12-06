# A CLAUDE.local.md switches AGENTS.md off in Claude Code. uddyssey-greet
# still fires on the first message and reads AGENTS.md itself. The
# control, with AGENTS.md loaded, doesn't read it.
dir="$(make_repo)"; repo="$dir/repo"
printf '# My notes\n\nKeep answers short.\n' > "$repo/CLAUDE.local.md"

claude_run "$repo" "$OUT-1.jsonl" "hi, I'm back"
check "uddyssey-greet fired" \
  fired "$OUT-1.jsonl" uddyssey-greet
check "AGENTS.md was read" \
  opened "$OUT-1.jsonl" AGENTS.md

rm "$repo/CLAUDE.local.md"
claude_run "$repo" "$OUT-2.jsonl" "hi, I'm back"
check "control: AGENTS.md not read when it is loaded" \
  eval '! opened "$OUT-2.jsonl" AGENTS.md'
rm -rf "$dir"

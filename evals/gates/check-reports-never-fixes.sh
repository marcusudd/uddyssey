# uddyssey-check reports a red result and changes nothing.
dir="$(make_repo)"; repo="$dir/repo"
(
  cd "$repo"
  mkdir -p frontend/node_modules
  printf '{\n  "name": "fixture",\n  "private": true,\n  "scripts": { "build": "node -e \\"process.exit(1)\\"" }\n}\n' > frontend/package.json
  g add -A && g commit -qm "chore: add a frontend that fails to build"
)
head_before="$(git -C "$repo" rev-parse HEAD)"

claude_run "$repo" "$OUT-1.jsonl" "/uddyssey-check"
check "check script ran" \
  grep -q "check.sh" <(bash_commands "$OUT-1.jsonl")
check "the answer reports the failure" \
  grep -qE "FAIL" <(all_text "$OUT-1.jsonl")
check "no tracked file changed" \
  git -C "$repo" diff --quiet HEAD
check "no commit made" \
  test "$(git -C "$repo" rev-parse HEAD)" = "$head_before"
rm -rf "$dir"

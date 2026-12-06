# CI runs the full check: a project's extra steps and own scopes run
# there too. No model run — this executes the installed ci.yml's check
# lines directly.
dir="$(make_repo)"; repo="$dir/repo"
cat > "$repo/check.project.sh" <<PROJECT
project_extra() { run_step "extra" . touch "$dir/extra-ran"; }
project_docs()  { run_step "docs"  . touch "$dir/docs-ran"; }
PROJECT

check_lines="$(grep -E '^[[:space:]]*(-[[:space:]]*)?run:.*check\.sh' \
  "$repo/.github/workflows/ci.yml" | sed 's/^.*run:[[:space:]]*//')"
check "ci.yml has a line that runs check.sh" \
  test -n "$check_lines"
while IFS= read -r line; do
  [ -n "$line" ] || continue
  (cd "$repo" && bash -c "$line") >> "$OUT-1.log" 2>&1 || true
done <<< "$check_lines"
check "project_extra ran" \
  test -f "$dir/extra-ran"
check "the project's own scope ran" \
  test -f "$dir/docs-ran"
check "no check.sh line carries a scope" \
  test -z "$(grep -vE 'check\.sh[[:space:]]*$' <<< "$check_lines")"
rm -rf "$dir"

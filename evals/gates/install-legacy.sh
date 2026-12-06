# A first re-install into a repo installed before .uddyssey-install
# existed: edits survive, unedited old skill folders go, and CI's path to
# the renamed check skill is fixed. No model run.
#
# The old install comes from the last commit before every skill got the
# uddyssey- prefix.
legacy_commit=52a5fe727c0c1944ebbe0cabb4ad16f7188853a7
dir="$(mktemp -d "${TMPDIR:-/tmp}/uddyssey-eval.XXXXXX")"
mkdir "$dir/old"
git -C "$ROOT" archive "$legacy_commit" | tar -x -C "$dir/old"
for twin in edited plain; do
  git init -q -b main "$dir/$twin"
  "$dir/old/install.sh" "$dir/$twin" >> "$OUT.log" 2>&1
  (cd "$dir/$twin" && g add -A && g commit -qm "Install the template")
done

edited="$dir/edited"
echo 'echo "local step"' >> "$edited/.agents/skills/check/check.sh"
echo 'A local rule.' >> "$edited/AGENTS.md"
"$ROOT/install.sh" "$edited" >> "$OUT.log" 2>&1
"$ROOT/install.sh" "$dir/plain" >> "$OUT.log" 2>&1

check "the edited old check.sh is kept" \
  grep -q 'local step' "$edited/.agents/skills/check/check.sh"
check "the AGENTS.md edit survives" \
  grep -q 'A local rule.' "$edited/AGENTS.md"
check "AGENTS.md.new holds the template's version" \
  cmp -s "$edited/AGENTS.md.new" "$ROOT/template/AGENTS.md"
check "an unedited file is updated, with no .new" \
  bash -c "cmp -s '$edited/GUIDE.md' '$ROOT/template/GUIDE.md' \
    && [ ! -e '$edited/GUIDE.md.new' ]"
left="$(cd "$edited" && ls -d .claude/skills/*/ .agents/skills/*/ \
  | grep -v '/uddyssey-' | grep -vx '.agents/skills/check/' || true)"
check "unedited old skill folders are gone (left: ${left:-none})" \
  test -z "$left"
check "the edited repo's ci.yml is left alone" \
  grep -q 'skills/check/check\.sh' "$edited/.github/workflows/ci.yml"
check "the plain repo's ci.yml calls uddyssey-check" \
  bash -c "grep -q 'skills/uddyssey-check/check\.sh' '$dir/plain/.github/workflows/ci.yml' \
    && ! grep -q 'skills/check/check\.sh' '$dir/plain/.github/workflows/ci.yml'"
rm -rf "$dir"

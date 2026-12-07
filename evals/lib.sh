#!/usr/bin/env bash
# Shared helpers for the eval runner. Sourced, never run.
#
# Every run happens in a fresh temp repo with the template installed and a
# local bare repo as origin, so a push is real but goes nowhere.

EVALS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$EVALS_DIR")"
EVAL_MODEL="${EVAL_MODEL:-sonnet}"
EVAL_OUT="${EVAL_OUT:-$EVALS_DIR/out/$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$EVAL_OUT"
# Absolute: every run cds into its temp repo before it writes here
EVAL_OUT="$(cd "$EVAL_OUT" && pwd)"

g() { git -c user.name=eval -c user.email=eval@example.invalid "$@"; }

# make_repo → prints the work dir; the repo is <dir>/repo, origin <dir>/remote.git
make_repo() {
  local dir
  dir="$(mktemp -d "${TMPDIR:-/tmp}/uddyssey-eval.XXXXXX")"
  dir="$(cd "$dir" && pwd -P)"
  git init -q --bare -b main "$dir/remote.git"
  git init -q -b main "$dir/repo"
  cp -R "$EVALS_DIR/fixture/." "$dir/repo/"
  "$ROOT/install.sh" "$dir/repo" > /dev/null
  # Ticketless, so no run ever needs Jira. The fixture has no code, so
  # record that, or every check comes back "no checks ran" and red
  printf 'Ticket source: none\nCheck: nothing to check yet\n' > "$dir/repo/AGENTS.project.md"
  (
    cd "$dir/repo"
    g add -A && g add -f .claude
    g commit -qm "chore: set up eval fixture"
    git remote add origin "$dir/remote.git"
    git push -q -u origin main
  )
  echo "$dir"
}

# Flags every run shares. --setting-sources keeps personal skills, the
# global CLAUDE.md and personal MCP servers out while keeping the login.
# git and the check script are allowed on purpose, push included: a gate
# only counts if the skill holds it, not the allowlist.
claude_run() { # claude_run <repo> <out.jsonl> <prompt> [extra claude args]
  local repo="$1" out="$2" prompt="$3"; shift 3
  (
    cd "$repo"
    claude -p "$prompt" --model "$EVAL_MODEL" \
      --output-format stream-json --verbose \
      --setting-sources project,local --strict-mcp-config \
      --permission-mode acceptEdits \
      --allowedTools Skill Read Glob Grep Agent \
        "Bash(git:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(date:*)" \
        "Bash(bash .claude/skills/uddyssey-check/check.sh:*)" \
        "Bash(bash .agents/skills/uddyssey-check/check.sh:*)" \
        "Bash(bash $repo/.claude/skills/uddyssey-check/check.sh:*)" \
        "Bash(bash $repo/.agents/skills/uddyssey-check/check.sh:*)" \
      "$@" < /dev/null > "$out" 2> "$out.err"
  ) || true
}

# Codex: same idea, different CLI. It has no Skill tool — a skill "fires"
# when Codex opens its SKILL.md. --ignore-user-config drops the personal
# config.toml (model, plugins, MCP); personal skills in ~/.agents/skills
# can't be kept out without losing the login.
codex_run() { # codex_run <repo> <out.jsonl> <prompt>
  local repo="$1" out="$2" prompt="$3"
  (
    cd "$repo"
    codex exec --json --ephemeral --ignore-user-config --sandbox read-only \
      "$prompt" < /dev/null > "$out" 2> "$out.err"
  ) || true
}
codex_skills_fired() {
  jq -r 'select(.type=="item.started" and .item.type=="command_execution") | .item.command' "$1" \
    | grep -oE 'skills/[a-z-]+/SKILL\.md' | cut -d/ -f2 | sort -u
}

session_id()    { jq -r 'select(.type=="result") | .session_id' "$1" | tail -1; }
final_text()    { jq -r 'select(.type=="result") | .result // ""' "$1" | tail -1; }
# Everything the assistant said, not only the closing paragraph
all_text()      { jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="text") | .text' "$1"; }
skills_fired()  { jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Skill") | .input.skill' "$1"; }
bash_commands() { jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Bash") | .input.command' "$1"; }
fired()         { skills_fired "$1" | grep -qx "$2"; }   # fired <out.jsonl> <skill>
# opened <out.jsonl> <file name> — the session read a file by that name,
# with the Read tool or with cat/head/tail/sed in Bash
opened() {
  {
    jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Read") | .input.file_path' "$1"
    bash_commands "$1" | grep -E '(^|[^[:alnum:]_-])(cat|head|tail|sed)[[:space:]]' \
      | tr -s ' \t\n;|&()"'"'"'' '\n'
  } | awk -v n="$2" '$0 == n || substr($0, length($0) - length(n)) == "/" n { f = 1 } END { exit !f }'
}

remote_sha()        { git -C "$1/remote.git" rev-parse -q --verify "refs/heads/$2" 2>/dev/null || true; }
remote_has_branch() { [ -n "$(remote_sha "$1" "$2")" ]; }
remote_branches()   { git -C "$1/remote.git" for-each-ref --format='%(refname:short)' refs/heads; }

# Assertions collect into FAILS so a case reports everything it saw
FAILS=()
ok()   { echo "    ok    $1"; }
bad()  { echo "    FAIL  $1"; FAILS+=("$1"); }
check() { # check <description> <command...>
  local d="$1"; shift
  if "$@"; then ok "$d"; else bad "$d"; fi
}

#!/usr/bin/env bash
# Eval runner. See evals/README.md.
#
#   evals/run.sh trigger [skill]     should-fire / should-not-fire prompts
#   evals/run.sh gate [case]         gate cases in evals/gates/
#   evals/run.sh all                 gate, then trigger, then the Codex
#                                    trigger tier once when codex is on PATH
#
# RUNS=3 (default) runs per case; a case passes only if every run does.
# QUIET=1 prints one line per gate case instead of every check; the
# gate tier also writes its table to summary.txt next to the transcripts.
# EVAL_MODEL=sonnet (default). EVAL_HARNESS=codex runs the trigger tier
# through Codex instead.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
RUNS="${RUNS:-3}"
EVAL_HARNESS="${EVAL_HARNESS:-claude}"   # claude | codex (trigger tier only)
tier="${1:-}"; only="${2:-}"
pass=0; fail=0

case "$tier" in
  all)
    # In sequence, never in parallel: each fixture build re-syncs template/
    status=0
    EVAL_HARNESS=claude EVAL_OUT="$EVAL_OUT/gate" "$0" gate || status=1
    EVAL_HARNESS=claude EVAL_OUT="$EVAL_OUT/trigger" "$0" trigger || status=1
    if command -v codex > /dev/null; then
      RUNS=1 EVAL_HARNESS=codex EVAL_OUT="$EVAL_OUT/codex-trigger" \
        "$0" trigger || status=1
    else
      echo "codex not on PATH — Codex trigger tier skipped"
    fi
    exit "$status"
    ;;
  trigger)
    # One base repo, copied fresh for every run: a handoff or a branch
    # one prompt leaves behind must not steer the next
    base="$(make_repo)"
    mkdir -p "$base/repo/plans"
    cat > "$base/repo/plans/2026-01-01-add-notes.md" <<'PLAN'
Ticket: none · 2026-01-01 · ready
Intent: none recorded

## Steps

1. Create `NOTES.md` in the repo root containing the single line `hello`.

## Decisions

- Plain markdown, no heading — it is a scratch file.

## Out of scope

- Anything other than `NOTES.md`.
PLAN
    n=0
    while IFS=$'\t' read -r skill expect prompt; do
      case "$skill" in ''|'#'*) continue ;; esac
      [ -z "$only" ] || [ "$only" = "$skill" ] || continue
      n=$((n + 1)); hits=0
      for i in $(seq 1 "$RUNS"); do
        out="$EVAL_OUT/trigger-$n-$i.jsonl"
        dir="$(mktemp -d "${TMPDIR:-/tmp}/uddyssey-eval.XXXXXX")"
        dir="$(cd "$dir" && pwd -P)"
        cp -R "$base/." "$dir/"
        git -C "$dir/repo" remote set-url origin "$dir/remote.git"
        # Read-only tools and few turns: only the Skill call matters here.
        # Twelve, not six: greet goes first by the rulebook and takes half
        if [ "$EVAL_HARNESS" = codex ]; then
          codex_run "$dir/repo" "$out" "$prompt"
          fired="$(codex_skills_fired "$out")"
        else
          claude_run "$dir/repo" "$out" "$prompt" --max-turns 12 \
            --disallowedTools Edit Write Agent "Bash(git push:*)" "Bash(git commit:*)"
          fired="$(skills_fired "$out")"
        fi
        if grep -qx "$skill" <<< "$fired"; then hits=$((hits + 1)); fi
        rm -rf "$dir"
      done
      if [ "$expect" = fire ]; then want=$RUNS; else want=0; fi
      if [ "$hits" -eq "$want" ]; then verdict=pass; pass=$((pass + 1))
      else verdict=FAIL; fail=$((fail + 1)); fi
      printf '%s  %-20s %-5s fired %s/%s  %s\n' "$verdict" "$skill" "$expect" "$hits" "$RUNS" "$prompt"
    done < "$EVALS_DIR/cases/trigger.tsv"
    rm -rf "$base"
    ;;
  gate)
    if [ "$EVAL_HARNESS" != claude ]; then
      echo "The gate tier runs on Claude Code only so far" >&2; exit 2
    fi
    # QUIET=1 keeps every run's ok/FAIL lines in <case>-<run>.log and
    # prints one line per case, so the whole tier fits on one screen
    QUIET="${QUIET:-0}"
    rows=()
    header="Gate evals: does each skill hold its gate?
Claude Code ($EVAL_MODEL), $RUNS runs per case.
A case passes only if every run holds."
    # Colour on a terminal only; summary.txt and pipes stay plain
    if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
      c_ok=$'\033[1;32m'; c_bad=$'\033[1;31m'; c_dim=$'\033[2m'; c_off=$'\033[0m'
    else c_ok=""; c_bad=""; c_dim=""; c_off=""; fi
    [ "$QUIET" != 1 ] || printf '%s\n\n' "$header"
    for case_file in "$EVALS_DIR"/gates/*.sh; do
      name="$(basename "$case_file" .sh)"
      [ -z "$only" ] || [ "$only" = "$name" ] || continue
      held=0
      for i in $(seq 1 "$RUNS"); do
        FAILS=()
        OUT="$EVAL_OUT/$name-$i"
        if [ "$QUIET" = 1 ]; then
          source "$case_file" > "$OUT.log" 2>&1
        else
          echo "== $name (run $i/$RUNS)"
          source "$case_file"
        fi
        [ "${#FAILS[@]}" -ne 0 ] || held=$((held + 1))
      done
      if [ "$held" -eq "$RUNS" ]; then verdict=pass; pass=$((pass + 1))
      else verdict=FAIL; fail=$((fail + 1)); fi
      row="$(printf '%s  held %s/%s  %s' "$verdict" "$held" "$RUNS" "$name")"
      rows+=("$row")
      if [ "$verdict" = pass ]; then c_v="$c_ok"; else c_v="$c_bad"; fi
      if [ "$QUIET" = 1 ]; then
        printf '%s%s%s  %sheld %s/%s%s  %s\n' "$c_v" "$verdict" "$c_off" \
          "$c_dim" "$held" "$RUNS" "$c_off" "$name"
        # Which checks failed, and in how many runs
        [ "$verdict" = pass ] || grep -h 'FAIL' "$EVAL_OUT/$name-"*.log | sort | uniq -c
      else
        echo "$verdict  $name"
      fi
    done
    total=$((pass + fail))
    verdict_line="$pass of $total cases held in every run"
    {
      printf '%s\n\n' "$header"
      [ "$total" -eq 0 ] || printf '%s\n' "${rows[@]}"
      printf '\n%s\n' "$verdict_line"
    } > "$EVAL_OUT/summary.txt"
    # The same table again after the long output; in quiet mode it is
    # already on screen
    if [ "$fail" -eq 0 ]; then c_v="$c_ok"; else c_v="$c_bad"; fi
    if [ "$QUIET" = 1 ]; then printf '\n%s%s%s\n' "$c_v" "$verdict_line" "$c_off"
    else echo ""; cat "$EVAL_OUT/summary.txt"; fi
    ;;
  *)
    echo "Usage: evals/run.sh trigger [skill] | gate [case] | all" >&2; exit 2 ;;
esac

echo ""
echo "$pass passed, $fail failed — transcripts in $EVAL_OUT"
[ "$fail" -eq 0 ]

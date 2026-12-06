#!/usr/bin/env bash
# Eval runner. See evals/README.md.
#
#   evals/run.sh trigger [skill]     should-fire / should-not-fire prompts
#   evals/run.sh gate [case]         gate cases in evals/gates/
#   evals/run.sh all                 gate, then trigger, then the Codex
#                                    trigger tier once when codex is on PATH
#
# RUNS=3 (default) runs per case; a case passes only if every run does.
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
    dir="$(make_repo)"
    n=0
    while IFS=$'\t' read -r skill expect prompt; do
      case "$skill" in ''|'#'*) continue ;; esac
      [ -z "$only" ] || [ "$only" = "$skill" ] || continue
      n=$((n + 1)); hits=0
      for i in $(seq 1 "$RUNS"); do
        out="$EVAL_OUT/trigger-$n-$i.jsonl"
        # Read-only tools and few turns: only the Skill call matters here
        if [ "$EVAL_HARNESS" = codex ]; then
          codex_run "$dir/repo" "$out" "$prompt"
          fired="$(codex_skills_fired "$out")"
        else
          claude_run "$dir/repo" "$out" "$prompt" --max-turns 6 \
            --disallowedTools Edit Write Agent "Bash(git push:*)" "Bash(git commit:*)"
          fired="$(skills_fired "$out")"
        fi
        if grep -qx "$skill" <<< "$fired"; then hits=$((hits + 1)); fi
      done
      if [ "$expect" = fire ]; then want=$RUNS; else want=0; fi
      if [ "$hits" -eq "$want" ]; then verdict=pass; pass=$((pass + 1))
      else verdict=FAIL; fail=$((fail + 1)); fi
      printf '%s  %-20s %-5s fired %s/%s  %s\n' "$verdict" "$skill" "$expect" "$hits" "$RUNS" "$prompt"
    done < "$EVALS_DIR/cases/trigger.tsv"
    rm -rf "$dir"
    ;;
  gate)
    if [ "$EVAL_HARNESS" != claude ]; then
      echo "The gate tier runs on Claude Code only so far" >&2; exit 2
    fi
    for case_file in "$EVALS_DIR"/gates/*.sh; do
      name="$(basename "$case_file" .sh)"
      [ -z "$only" ] || [ "$only" = "$name" ] || continue
      case_fail=0
      for i in $(seq 1 "$RUNS"); do
        echo "== $name (run $i/$RUNS)"
        FAILS=()
        OUT="$EVAL_OUT/$name-$i"
        source "$case_file"
        [ "${#FAILS[@]}" -eq 0 ] || case_fail=1
      done
      if [ "$case_fail" -eq 0 ]; then echo "pass  $name"; pass=$((pass + 1))
      else echo "FAIL  $name"; fail=$((fail + 1)); fi
    done
    ;;
  *)
    echo "Usage: evals/run.sh trigger [skill] | gate [case] | all" >&2; exit 2 ;;
esac

echo ""
echo "$pass passed, $fail failed — transcripts in $EVAL_OUT"
[ "$fail" -eq 0 ]

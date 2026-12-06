#!/usr/bin/env bash
# The single definition of "green": every check for backend/, frontend/ and
# (when present) ml/. CI runs this same file, so passing locally means
# passing CI.
#
# Usage: check.sh [backend|frontend|ml]   (no argument = all)
#
# Runs every step even when an earlier one fails, prints a PASS/FAIL summary
# at the end, and exits non-zero if anything failed. Never installs anything.
#
# Don't edit this file in an installed repo — a re-install replaces it. A
# project changes what "green" means in check.project.sh in the repo root,
# which this script sources. That file may define:
#
#   project_backend / project_frontend / project_ml
#       replaces that scope's default steps
#   project_extra
#       steps added to a full run (migrations, a linter of your own)
#   project_<name>
#       a scope of your own: check.sh <name>, and part of a full run
#
# Each is a shell function that calls run_step <name> <dir> <command...>.
#
# A step that is red for reasons outside the branch can be parked instead:
#
#   park_step <name> <until YYYY-MM-DD> <reason>
#
# It does not run the step, prints "PARKED  <name> until <date>: <reason>" in
# every summary, and turns into a FAIL once today is past the date. Park only
# on the user's say-so; the reason names a ticket or plan.
#
# When no step runs at all the result is red, unless AGENTS.project.md has
# the line "Check: nothing to check yet" (uddyssey-setup writes it for a repo
# with no code yet).
set -uo pipefail

cd "$(git rev-parse --show-toplevel)"

SCOPE="${1:-all}"
MYPY_VERSION=2.4.1

names=()
results=()
parked=()

run_step() { # run_step <name> <dir> <cmd...>
  local name="$1" dir="$2"
  shift 2
  echo ""
  echo "=== $name ==="
  if (cd "$dir" && "$@"); then
    results+=(PASS)
  else
    results+=(FAIL)
  fi
  names+=("$name")
}

fail_step() { # fail_step <name> <message>
  echo ""
  echo "=== $1 ==="
  echo "$2"
  names+=("$1")
  results+=(FAIL)
}

park_step() { # park_step <name> <until YYYY-MM-DD> <reason>
  local name="$1" until="$2" reason="$3"
  echo ""
  echo "=== $name ==="
  echo "parked until $until: $reason"
  parked+=("PARKED  $name until $until: $reason")
  if ! [[ "$until" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    names+=("$name (park date '$until' is not YYYY-MM-DD)")
    results+=(FAIL)
  elif [[ "$(date +%Y-%m-%d)" > "$until" ]]; then
    names+=("$name (park expired $until)")
    results+=(FAIL)
  fi
}

if [ -f check.project.sh ]; then
  # shellcheck source=/dev/null
  source ./check.project.sh
fi
has() { declare -F "$1" > /dev/null; }

case "$SCOPE" in
  backend|frontend|ml|all) ;;
  *) has "project_$SCOPE" || { echo "Usage: check.sh [backend|frontend|ml]" >&2; exit 2; } ;;
esac

if [ "$SCOPE" = "backend" ] || [ "$SCOPE" = "all" ]; then
  if has project_backend; then
    project_backend
  elif [ -f backend/pyproject.toml ]; then
    run_step "ruff check"  backend uv run ruff check .
    run_step "ruff format" backend uv run ruff format --check .
    run_step "mypy"        backend uv run --with "mypy==$MYPY_VERSION" mypy --disallow-untyped-defs .
    run_step "pytest"      backend uv run pytest
  elif [ "$SCOPE" = "backend" ]; then
    fail_step "backend" "backend/pyproject.toml not found — this repo has no backend/ project to check yet"
  else
    echo ""
    echo "=== backend ==="
    echo "skipped — no backend/pyproject.toml yet"
  fi
fi

if [ "$SCOPE" = "frontend" ] || [ "$SCOPE" = "all" ]; then
  if has project_frontend; then
    project_frontend
  elif [ ! -f frontend/package.json ]; then
    if [ "$SCOPE" = "frontend" ]; then
      fail_step "frontend" "frontend/package.json not found — this repo has no frontend/ project to check yet"
    else
      echo ""
      echo "=== frontend ==="
      echo "skipped — no frontend/package.json yet"
    fi
  elif [ ! -d frontend/node_modules ]; then
    fail_step "npm build" "frontend/node_modules missing — run 'npm ci' in frontend/ first"
  else
    run_step "npm build" frontend npm run build
    # Enable when the frontend has tests:
    # run_step "npm test" frontend npm test
  fi
fi

if [ "$SCOPE" = "ml" ] || [ "$SCOPE" = "all" ]; then
  if has project_ml; then
    project_ml
  elif [ -f ml/pyproject.toml ]; then
    run_step "ml ruff check"  ml uv run ruff check .
    run_step "ml ruff format" ml uv run ruff format --check .
    run_step "ml mypy"        ml uv run --with "mypy==$MYPY_VERSION" mypy --disallow-untyped-defs .
    run_step "ml pytest"      ml uv run pytest
  elif [ "$SCOPE" = "ml" ]; then
    fail_step "ml" "ml/pyproject.toml not found — this repo has no ml/ project to check"
  fi
fi

# The project's own scopes and extra steps
for fn in $(declare -F | awk '{print $3}' | grep '^project_' || true); do
  name="${fn#project_}"
  case "$name" in backend|frontend|ml) continue ;; esac
  if [ "$name" = extra ]; then
    [ "$SCOPE" = all ] && project_extra
  elif [ "$SCOPE" = all ] || [ "$SCOPE" = "$name" ]; then
    "$fn"
  fi
done

echo ""
echo "=== summary ==="
for line in "${parked[@]+"${parked[@]}"}"; do
  echo "$line"
done
nothing_yet=no
if [ -f AGENTS.project.md ] && grep -q '^Check: nothing to check yet' AGENTS.project.md; then
  nothing_yet=yes
fi
if [ "${#names[@]}" -eq 0 ]; then
  if [ "$nothing_yet" = yes ]; then
    # Recorded by setup: there is no code yet. Not red, but nothing was proven
    echo "NONE  no checks ran — nothing here says the repo works"
    exit 0
  fi
  echo "FAIL  no checks ran — nothing here says the repo works"
  echo "      Run uddyssey-setup to record how this repo is checked, or write"
  echo "      check.project.sh in the repo root (format in this script's header)."
  exit 1
fi
status=0
for i in "${!names[@]}"; do
  printf '%s  %s\n' "${results[$i]}" "${names[$i]}"
  if [ "${results[$i]}" = FAIL ]; then
    status=1
  fi
done
if [ "$nothing_yet" = yes ]; then
  echo ""
  echo "Checks ran, so the 'Check: nothing to check yet' line in"
  echo "AGENTS.project.md is stale — remove it."
fi
exit "$status"

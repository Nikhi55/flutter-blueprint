#!/usr/bin/env bash
# Run all 16 brick generation scenarios in sequence and report pass/fail.
#
# Usage:
#   scripts/test_all_scenarios.sh [--build-apk] [--parallel N]
#
# Exit code: 0 if all pass, non-zero if any fail.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_ONE="$SCRIPT_DIR/test_scenario.sh"

EXTRA_FLAGS=()
PARALLEL=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build-apk) EXTRA_FLAGS+=(--build-apk); shift ;;
    --parallel) PARALLEL="$2"; shift 2 ;;
    -h|--help)
      grep '^#' "$0" | head -10 | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

SCENARIOS=()
for sm in riverpod bloc; do
  for cache in true false; do
    for resp in true false; do
      for dbg in true false; do
        SCENARIOS+=("$sm $cache $resp $dbg")
      done
    done
  done
done

TOTAL=${#SCENARIOS[@]}
echo "Running $TOTAL scenarios (parallel=$PARALLEL)..."
echo ""

PASSED=()
FAILED=()
LOG_DIR="$(mktemp -d -t fb_matrix_XXXX)"

run_one() {
  local idx=$1
  local args=$2
  read -r sm cache resp dbg <<< "$args"
  local tag="${sm}_c${cache:0:1}_r${resp:0:1}_d${dbg:0:1}"
  local log="$LOG_DIR/${tag}.log"

  if "$TEST_ONE" \
       --state-management "$sm" \
       --include-cache "$cache" \
       --include-responsive "$resp" \
       --include-debug "$dbg" \
       ${EXTRA_FLAGS[@]+"${EXTRA_FLAGS[@]}"} \
       >"$log" 2>&1; then
    echo "  [$idx/$TOTAL] ✅ $tag"
    return 0
  else
    echo "  [$idx/$TOTAL] ❌ $tag (log: $log)"
    return 1
  fi
}

# Sequential execution (safer for shared dart pub cache locks)
i=0
for sc in "${SCENARIOS[@]}"; do
  i=$((i+1))
  if run_one "$i" "$sc"; then
    PASSED+=("$sc")
  else
    FAILED+=("$sc")
  fi
done

echo ""
echo "=========================================="
echo "Results: ${#PASSED[@]} passed, ${#FAILED[@]} failed (out of $TOTAL)"
echo "=========================================="

if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo ""
  echo "Failed scenarios:"
  for f in "${FAILED[@]}"; do
    echo "  - $f"
  done
  echo ""
  echo "Logs preserved in: $LOG_DIR"
  exit 1
fi

rm -rf "$LOG_DIR"
echo "All scenarios passed."

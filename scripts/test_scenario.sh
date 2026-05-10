#!/usr/bin/env bash
# Test a single brick generation scenario end-to-end.
#
# Usage:
#   scripts/test_scenario.sh \
#     --state-management riverpod \
#     --include-cache true \
#     --include-responsive true \
#     --include-debug true \
#     [--build-apk]      # also run `flutter build apk --debug`
#     [--keep]           # don't clean up the temp dir on success
#     [--brick-path PATH] # override brick location (default: ./brick)
#
# Exit codes:
#   0  success (analyze + test + optional build all passed)
#   1  generation failed
#   2  flutter pub get failed
#   3  flutter analyze found issues
#   4  flutter test failed
#   5  flutter build apk failed

set -euo pipefail

# ---- arg parsing ----
STATE_MANAGEMENT=""
INCLUDE_CACHE="true"
INCLUDE_RESPONSIVE="true"
INCLUDE_DEBUG="true"
BUILD_APK="false"
KEEP="false"
BRICK_PATH=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --state-management) STATE_MANAGEMENT="$2"; shift 2 ;;
    --include-cache) INCLUDE_CACHE="$2"; shift 2 ;;
    --include-responsive) INCLUDE_RESPONSIVE="$2"; shift 2 ;;
    --include-debug) INCLUDE_DEBUG="$2"; shift 2 ;;
    --build-apk) BUILD_APK="true"; shift ;;
    --keep) KEEP="true"; shift ;;
    --brick-path) BRICK_PATH="$2"; shift 2 ;;
    -h|--help)
      grep '^#' "$0" | head -20 | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$STATE_MANAGEMENT" ]]; then
  echo "Error: --state-management is required (riverpod or bloc)" >&2
  exit 1
fi

# Resolve brick path (default: <repo>/brick)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
if [[ -z "$BRICK_PATH" ]]; then
  BRICK_PATH="$REPO_ROOT/brick"
fi

# ---- scenario tag (used in dir name + log prefix) ----
SCENARIO="${STATE_MANAGEMENT}"
[[ "$INCLUDE_CACHE" == "true" ]] && SCENARIO+="_cache"
[[ "$INCLUDE_RESPONSIVE" == "true" ]] && SCENARIO+="_resp"
[[ "$INCLUDE_DEBUG" == "true" ]] && SCENARIO+="_dbg"

WORK_DIR="$(mktemp -d -t "fb_${SCENARIO}_XXXX")"
OUTPUT_DIR="$WORK_DIR/output"
log() { printf '[%s] %s\n' "$SCENARIO" "$*"; }
fail() { log "FAIL: $1"; exit "$2"; }

cleanup_on_exit() {
  local code=$?
  if [[ $code -eq 0 && "$KEEP" != "true" ]]; then
    rm -rf "$WORK_DIR"
  else
    log "preserved at: $WORK_DIR"
  fi
}
trap cleanup_on_exit EXIT

log "=========================================="
log "scenario: $SCENARIO"
log "  state_management:  $STATE_MANAGEMENT"
log "  include_cache:     $INCLUDE_CACHE"
log "  include_responsive: $INCLUDE_RESPONSIVE"
log "  include_debug:     $INCLUDE_DEBUG"
log "  brick path:        $BRICK_PATH"
log "  work dir:          $WORK_DIR"
log "=========================================="

# ---- write mason workspace + config ----
cat > "$WORK_DIR/mason.yaml" <<EOF
bricks:
  flutter_blueprint:
    path: $BRICK_PATH
EOF

cat > "$WORK_DIR/config.json" <<EOF
{
  "project_name": "test_app",
  "org_name": "com.test",
  "state_management": "$STATE_MANAGEMENT",
  "include_cache": $INCLUDE_CACHE,
  "include_responsive": $INCLUDE_RESPONSIVE,
  "include_debug": $INCLUDE_DEBUG,
  "base_url": "https://api.example.com"
}
EOF

# ---- 1. mason make (with hooks) ----
log "[1/4] mason init + get + make..."
cd "$WORK_DIR"
# Re-write workspace (mason init may overwrite mason.yaml).
cat > "$WORK_DIR/mason.yaml" <<EOF
bricks:
  flutter_blueprint:
    path: $BRICK_PATH
EOF
mason init > "$WORK_DIR/mason_init.log" 2>&1 || true   # idempotent
cat > "$WORK_DIR/mason.yaml" <<EOF
bricks:
  flutter_blueprint:
    path: $BRICK_PATH
EOF
if ! mason get > "$WORK_DIR/mason_get.log" 2>&1; then
  cat "$WORK_DIR/mason_get.log"
  fail "mason get failed" 1
fi

# Run mason WITH hooks (pre_gen derives use_bloc/use_riverpod, post_gen
# performs file cleanup, pub get, build_runner, format).
if ! mason make flutter_blueprint -c config.json -o "$OUTPUT_DIR" > "$WORK_DIR/mason.log" 2>&1; then
  cat "$WORK_DIR/mason.log"
  fail "mason make failed" 1
fi
log "      $(grep -E 'Generated [0-9]+ files?' "$WORK_DIR/mason.log" | tail -1 || echo 'mason make completed')"

cd "$OUTPUT_DIR"

# ---- 2. flutter analyze ----
log "[2/4] flutter analyze..."
if ! flutter analyze > "$WORK_DIR/analyze.log" 2>&1; then
  cat "$WORK_DIR/analyze.log"
  # `flutter analyze` exits non-zero on errors AND warnings. Both fail us.
  fail "flutter analyze found issues" 3
fi
log "      $(tail -1 "$WORK_DIR/analyze.log")"

# ---- 3. flutter test ----
log "[3/4] flutter test..."
if [[ -d test ]] && [[ -n "$(ls -A test 2>/dev/null)" ]]; then
  if ! flutter test > "$WORK_DIR/test.log" 2>&1; then
    cat "$WORK_DIR/test.log"
    fail "flutter test failed" 4
  fi
  log "      $(tail -1 "$WORK_DIR/test.log")"
else
  log "      (no tests in test/, skipping)"
fi

# ---- optional: build apk ----
if [[ "$BUILD_APK" == "true" ]]; then
  log "[4/4] flutter build apk --debug..."
  if ! flutter build apk --debug --target-platform android-arm64 > "$WORK_DIR/build.log" 2>&1; then
    cat "$WORK_DIR/build.log"
    fail "flutter build apk failed" 5
  fi
  log "      build apk OK"
fi

log "=========================================="
log "✅ $SCENARIO PASSED"
log "=========================================="

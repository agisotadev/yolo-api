#!/bin/bash
set -euo pipefail
ROOT="${1:?workspace root required}"
OUT="$ROOT/infra/reports/tests"
mkdir -p "$OUT"

run_step () {
  local name="$1"; shift
  {
    echo "== $name =="
    "$@"
  } >"$OUT/${name}.log" 2>&1 || {
    echo "FAILED: $name (see $OUT/${name}.log)" >&2
    return 1
  }
}

run_step counter_swift_build bash -lc "cd '$ROOT/apps/counter' && make build || swift build"
run_step counter_swift_test bash -lc "cd '$ROOT/apps/counter' && make test || swift test"
run_step yolo_xcodebuild bash -lc "cd '$ROOT/apps/yolo' && xcodebuild -project Yolo.xcodeproj -scheme Yolo -configuration Debug build"
run_step yoloapi_go_test bash -lc "cd '$ROOT/apps/yoloapi' && go test ./..."
run_step yoloapi_go_build bash -lc "cd '$ROOT/apps/yoloapi' && go build ./..."
run_step control_npm_ci bash -lc "cd '$ROOT/apps/control' && npm ci"
run_step control_lint bash -lc "cd '$ROOT/apps/control' && npm run lint"
run_step control_typecheck bash -lc "cd '$ROOT/apps/control' && npm run type-check"
run_step control_build bash -lc "cd '$ROOT/apps/control' && npm run build"

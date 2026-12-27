#!/usr/bin/env bash
set -euo pipefail
out="$RUNNER_TEMP/results"
run() {
  local name="$1"
  shift
  timeout 240 "$@" 2>&1 | tee "$out/$name.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR: |FAILED [1-9]' "$out/$name.log"; then exit 1; fi
}
run bake xvfb-run -a godot47 --audio-driver Dummy --script tools/bake_v2.gd
run refresh godot47 --headless --import
run verify godot47 --headless --fixed-fps 60 -- --verify
run layers xvfb-run -a godot47 --audio-driver Dummy --disable-vsync --fixed-fps 60 --profiling --script tests/profile_v2.gd
run bench xvfb-run -a godot47 --audio-driver Dummy --disable-vsync --fixed-fps 60 --profiling --script tests/bench.gd

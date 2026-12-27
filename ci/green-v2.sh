#!/usr/bin/env bash
set -euo pipefail
out="$RUNNER_TEMP/results"
run() {
  local name="$1"
  shift
  timeout 240 "$@" 2>&1 | tee "$out/$name.log" || return 1
  if grep -Eq 'SCRIPT ERROR|^ERROR: |FAILED [1-9]' "$out/$name.log"; then return 1; fi
}
run bake xvfb-run -a godot47 --audio-driver Dummy --script tools/bake_v2.gd
run refresh godot47 --headless --import
export PROOF="$out"
run verify godot47 --headless --fixed-fps 60 -- --verify
run layers xvfb-run -a godot47 --audio-driver Dummy --disable-vsync --fixed-fps 60 --profiling --script tests/profile_v2.gd
run bench xvfb-run -a godot47 --audio-driver Dummy --disable-vsync --fixed-fps 60 --profiling --script tests/bench.gd

failed=0
run paths xvfb-run -a godot47 --audio-driver Dummy --fixed-fps 60 --script tests/v2.gd || failed=1
if node -e 'process.exit(typeof require("node:zlib").crc32 === "function" ? 0 : 1)'; then
  node ci/preview.mjs | tee "$out/clips.log"
fi
run journey godot47 --headless --fixed-fps 60 --script tests/journey.gd || failed=1
grep -Fq 'V2_JOURNEY [stages,seconds,falls,deaths] [3,' "$out/journey.log" || failed=1
bash ci/export-v2.sh
{
  cat GELISTIRME_SONUCLARI.md
  printf '\n## Bu derlemenin sonuçları\n\n```text\n'
  grep -hE '^V2_|^TOTAL|^BENCH' "$out"/*.log
  cat "$out/verify-apk.log" "$out/sha.txt"
  printf '```\n'
} > "$out/GELISTIRME_SONUCLARI.md"
exit "$failed"

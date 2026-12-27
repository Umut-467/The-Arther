#!/usr/bin/env bash
set -euo pipefail
xvfb-run -a godot47 --audio-driver Dummy --disable-vsync --fixed-fps 60 --profiling --script tests/profile_v2.gd 2>&1 | tee "$RUNNER_TEMP/results/layers.log"

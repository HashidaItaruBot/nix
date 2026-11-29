#!/usr/bin/env bash
# Toggle hyprsunset (night light / screen shader) — port of ML4W's
# ml4w-toggle-hyprsunset. No output; the module icon is static.

set -euo pipefail

if pgrep -x hyprsunset >/dev/null 2>&1; then
    pkill -x hyprsunset
else
    hyprsunset -t 3500 &
fi

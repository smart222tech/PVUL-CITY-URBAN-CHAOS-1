#!/usr/bin/env bash
# Godot returns 0 even when scripts fail, so read its log: ci/check_log.sh <log> <step name>
set -uo pipefail
if grep -nE -A2 'SCRIPT ERROR|Parse Error|Failed loading resource|Cannot open file|Failed to load script' "$1"; then
  echo "::error::$2: script or resource errors, see the log above"; exit 1
fi
echo "$2: no script or resource errors"

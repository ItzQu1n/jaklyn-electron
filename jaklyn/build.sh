#!/bin/sh
# One-command build of the Jaklyn Engine.
#
# Usage:
#   jaklyn/build.sh          # incremental build
#   jaklyn/build.sh --gen    # regenerate the GN build first
#
# Environment:
#   JOBS          parallel compile jobs (default 8)
#   JAKLYN_ENV    optional env script to source (default ~/electron-build/env.sh)
set -e

SRC_DIR=$(cd "$(dirname "$0")/../.." && pwd)
cd "$SRC_DIR"

ENV_SCRIPT="${JAKLYN_ENV:-$HOME/electron-build/env.sh}"
if [ -f "$ENV_SCRIPT" ]; then
  # shellcheck disable=SC1090
  . "$ENV_SCRIPT"
fi
export PATH="${DEPOT_TOOLS:-$HOME/depot_tools}:$PATH"

OUT=out/Release

# Apply our Chromium patches idempotently.
for patch in electron/jaklyn/patches/*.patch; do
  [ -f "$patch" ] || continue
  if git apply --check "$patch" 2>/dev/null; then
    git apply "$patch"
    echo "applied $(basename "$patch")"
  elif git apply --reverse --check "$patch" 2>/dev/null; then
    echo "already applied $(basename "$patch")"
  else
    echo "WARNING: could not apply $(basename "$patch")" >&2
  fi
done

if [ "$1" = "--gen" ] || [ ! -f "$OUT/build.ninja" ]; then
  gn gen "$OUT" --args='import("//electron/build/args/release.gn") symbol_level = 0 blink_symbol_level = 0 use_thin_lto = false treat_warnings_as_errors = false'
fi

ninja -j "${JOBS:-8}" -C "$OUT" electron

echo
echo "Engine built: $SRC_DIR/$OUT/electron"

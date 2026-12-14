#!/usr/bin/env bash

set -Eeuo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
DIST="$ROOT/dist"

JOBS="${BOSTON_JOBS:-2}"
LINK_THREADS="${BOSTON_LINK_THREADS:-1}"

[[ "$JOBS" =~ ^[1-9][0-9]*$ ]]
[[ "$LINK_THREADS" =~ ^[1-9][0-9]*$ ]]

mkdir -p "$DIST"

echo "===== BOSTON BUILD ENGINE V3 ====="
echo "Compilation jobs: $JOBS"
echo "Linker threads: $LINK_THREADS"
echo "Available CPUs: $(nproc)"
free -h

"$ROOT/scripts/ci/v3/resource-monitor.sh" 30 \
    > >(tee "$DIST/resources.log") 2>&1 &

MONITOR_PID=$!

cleanup() {
    kill "$MONITOR_PID" 2>/dev/null || true
    wait "$MONITOR_PID" 2>/dev/null || true
}

trap cleanup EXIT

cd "$ROOT/aosp"

export BUILD_CONFIG=common/build.config.gki.aarch64
export BUILD_CONFIG_FRAGMENTS=build.config.boston
export DIST_DIR="$DIST"

CACHE_ARGS=()

if [[ "${BOSTON_CCACHE:-0}" == "1" ]]; then
    CACHE_ARGS+=("CC=$ROOT/scripts/ci/v3/clang-cache.sh")
    echo "Boston compiler cache enabled"
else
    echo "Boston compiler cache disabled"
fi

bash build/build.sh \
    -j"$JOBS" \
    "${CACHE_ARGS[@]}" \
    "LD=ld.lld --threads=$LINK_THREADS" \
    2>&1 | tee "$DIST/build.log"

echo BOSTON_OFFICIAL_BUILD_COMPLETE

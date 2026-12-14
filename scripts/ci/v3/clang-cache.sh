#!/bin/bash

set -Eeuo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"

CLANG="$ROOT/aosp/prebuilts-master/clang/host/linux-x86/clang-r416183b/bin/clang"

if [[ ! -x "$CLANG" ]]; then
    echo "ERROR: Pinned Clang compiler unavailable" >&2
    exit 1
fi

if [[ "${BOSTON_CCACHE:-0}" == "1" ]] &&
   [[ -x /usr/bin/ccache ]]; then
    exec /usr/bin/ccache "$CLANG" "$@"
fi

exec "$CLANG" "$@"

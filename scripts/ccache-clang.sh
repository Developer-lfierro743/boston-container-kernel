#!/bin/bash
set -euo pipefail

: "${BOSTON_REAL_CLANG:?Missing pinned Clang path}"
: "${CCACHE_DIR:?Missing compiler cache directory}"

exec /usr/bin/ccache "$BOSTON_REAL_CLANG" "$@"

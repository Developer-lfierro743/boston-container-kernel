#!/bin/bash
set -euo pipefail

ROOT="$(pwd)"
AOSP="$ROOT/aosp"
REPORT="$ROOT/kabi-diagnostics"

mkdir -p "$REPORT/rc5" "$REPORT/rc6"

python3 scripts/create-kabi-diagnostic.py

for patch in "$ROOT"/patches/000{1,2,3}-*.patch; do
    git -C "$AOSP/common" apply --check "$patch"
    git -C "$AOSP/common" apply "$patch"
done

cp configs/stock.config "$AOSP/boston-stock.config"

python3 - <<'PY'
from pathlib import Path

import subprocess

s = subprocess.check_output([
    "git", "show",
    "dd6df564dde64a62dbe7be67e54b5646918d85e6:configs/build.config.boston"
], text=True)

for option in (
    "BOSTON_NETWORK_KABI",
    "NF_CONNTRACK_ZONES",
    "BRIDGE_NETFILTER",
    "NETFILTER_XT_MATCH_ADDRTYPE",
    "IP6_NF_NAT",
):
    s = s.replace(" " + option, "")

Path("aosp/build.config.boston").write_text(s)
PY

run_diagnostic() {
    local version="$1"

    (
        cd "$AOSP"

        BUILD_CONFIG=common/build.config.gki.aarch64 \
        BUILD_CONFIG_FRAGMENTS=build.config.boston \
        DIST_DIR="$REPORT/$version" \
        bash build/build-kabi-diagnostic.sh \
            -j2 \
            'LD=ld.lld --threads=1'
    ) 2>&1 | tee "$REPORT/$version/build.log"
}

echo "========== RC5 DIAGNOSTIC =========="
run_diagnostic rc5

for patch in "$ROOT"/patches/0004-*.patch; do
    git -C "$AOSP/common" apply --check "$patch"
    git -C "$AOSP/common" apply "$patch"
done

git show dd6df564dde64a62dbe7be67e54b5646918d85e6:configs/build.config.boston \
    > "$AOSP/build.config.boston"

echo "========== RC6 DIAGNOSTIC =========="
run_diagnostic rc6

echo "========== TYPE COMPARISON =========="

for unit in net/ipv4/netfilter net/ipv6/netfilter net/netfilter/core; do
    name="${unit//\//_}"

    LC_ALL=C sort "$REPORT/rc5/$unit.symtypes" \
        > "$REPORT/$name.rc5.sorted"

    LC_ALL=C sort "$REPORT/rc6/$unit.symtypes" \
        > "$REPORT/$name.rc6.sorted"

    diff -u \
        "$REPORT/$name.rc5.sorted" \
        "$REPORT/$name.rc6.sorted" \
        > "$REPORT/$name.diff" || {
            status=$?
            test "$status" -eq 1 || exit "$status"
        }

    echo "$unit: $(wc -l < "$REPORT/$name.diff") diff lines"
done

echo "BOSTON_KABI_COMPARISON_COMPLETE"

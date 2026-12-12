#!/bin/bash
set -euo pipefail

ROOT="$(pwd)"
AOSP="$ROOT/aosp"
REPORT="$ROOT/kabi-diagnostics"

BASELINE=dd6df564dde64a62dbe7be67e54b5646918d85e6

mkdir -p "$REPORT/rc6" "$REPORT/rc7"

python3 scripts/create-rc7-kabi-diagnostic.py

# Apply all existing verified Boston patches.
for patch in "$ROOT"/patches/000{1,2,3,4}-*.patch; do
    sha256sum "$patch"
    git -C "$AOSP/common" apply --check "$patch"
    git -C "$AOSP/common" apply "$patch"
done

git -C "$AOSP/common" diff --check

cp configs/stock.config "$AOSP/boston-stock.config"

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

echo "========== RC6 BASELINE =========="

git show "$BASELINE:configs/build.config.boston" \
    > "$AOSP/build.config.boston"

run_diagnostic rc6

echo "========== CLEAN RC6 BUILD OUTPUT =========="

rm -rf -- "$AOSP/out"

echo "========== RC7 CANDIDATE =========="

cp configs/build.config.boston "$AOSP/build.config.boston"
# Apply RC7 compatibility only to the candidate.
PATCH5="$ROOT/patches/0005-boston-rc7-linux-kabi.patch"

sha256sum "$PATCH5"
git -C "$AOSP/common" apply --check "$PATCH5"
git -C "$AOSP/common" apply "$PATCH5"
git -C "$AOSP/common" diff --check

echo "BOSTON_RC7_KABI_PATCH_APPLIED"

cp configs/rc7.config "$AOSP/boston-rc7.config"

run_diagnostic rc7

echo "========== CONFIGURATION DIFFERENCES =========="

diff -u \
    "$REPORT/rc6/resolved.config" \
    "$REPORT/rc7/resolved.config" \
    > "$REPORT/config.diff" || {
        status=$?
        test "$status" -eq 1 || exit "$status"
    }

echo "========== KABI TYPE COMPARISON =========="

units=(
    net/ipv4/netfilter
    net/ipv6/netfilter
    net/netfilter/core
    kernel/fork
    kernel/sched/core
    kernel/cgroup/cgroup
    fs/inode
    fs/super
    fs/namespace
    fs/notify/fsnotify
    net/core/dev
    net/core/sock
)

for unit in "${units[@]}"; do
    name="${unit//\//_}"

    test -s "$REPORT/rc6/$unit.symtypes"
    test -s "$REPORT/rc7/$unit.symtypes"

    LC_ALL=C sort "$REPORT/rc6/$unit.symtypes" \
        > "$REPORT/$name.rc6.sorted"

    LC_ALL=C sort "$REPORT/rc7/$unit.symtypes" \
        > "$REPORT/$name.rc7.sorted"

    diff -u \
        "$REPORT/$name.rc6.sorted" \
        "$REPORT/$name.rc7.sorted" \
        > "$REPORT/$name.diff" || {
            status=$?
            test "$status" -eq 1 || exit "$status"
        }

    echo "$unit: $(wc -l < "$REPORT/$name.diff") diff lines"

done | tee "$REPORT/summary.txt"

echo "BOSTON_RC7_KABI_COMPARISON_COMPLETE"

#!/usr/bin/env bash
set -euo pipefail

LOCKFILE="$(realpath "$1")"
WORKSPACE="$2"

mkdir -p "$WORKSPACE"
cd "$WORKSPACE"

while read -r revision path; do
    case "$path" in
        build) repo=kernel/build ;;
        common) repo=kernel/common ;;
        prebuilts-master/clang/*)
            repo="platform/${path/prebuilts-master/prebuilts}"
            ;;
        prebuilts/kernel-build-tools)
            repo=kernel/prebuilts/build-tools
            ;;
        prebuilts/*) repo="platform/$path" ;;
        tools/mkbootimg)
            repo=platform/system/tools/mkbootimg
            ;;
        hikey-modules) repo=kernel/hikey-modules ;;
        *) repo="kernel/${path#kernel/}" ;;
    esac

    if [[ "$path" == common-modules/* ]]; then
        repo="kernel/$path"
    fi

    echo "=== Fetching $path ==="

    mkdir -p "$path"
    git -C "$path" init -q
    git -C "$path" remote add origin \
        "https://android.googlesource.com/$repo"

    if [[ "$path" == prebuilts-master/clang/* ]]; then
        git -C "$path" config remote.origin.promisor true
        git -C "$path" config \
            remote.origin.partialclonefilter blob:none
        git -C "$path" sparse-checkout init --cone
        git -C "$path" sparse-checkout set clang-r416183b
        git -C "$path" fetch --depth=1 \
            --filter=blob:none origin "$revision"
    else
        git -C "$path" fetch --depth=1 origin "$revision"
    fi

    git -C "$path" checkout --detach FETCH_HEAD

    test "$(git -C "$path" rev-parse HEAD)" = "$revision"

    df -h .
done < "$LOCKFILE"

echo "=== All pinned repositories verified ==="

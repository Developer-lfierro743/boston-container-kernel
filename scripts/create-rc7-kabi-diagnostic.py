#!/usr/bin/env python3

from pathlib import Path

source = Path("aosp/build/build.sh")
target = Path("aosp/build/build-kabi-diagnostic.sh")

text = source.read_text()

anchor = '(cd ${OUT_DIR} && make O=${OUT_DIR} "${TOOL_ARGS[@]}" "${MAKE_ARGS[@]}" ${MAKE_GOALS})'

replacement = r'''
echo "BOSTON_KABI_DIAGNOSTIC_START"

(
    cd "${OUT_DIR}"

    make O="${OUT_DIR}" \
        "${TOOL_ARGS[@]}" \
        "${MAKE_ARGS[@]}" prepare

    make O="${OUT_DIR}" \
        "${TOOL_ARGS[@]}" \
        "${MAKE_ARGS[@]}" \
        net/ipv4/netfilter.symtypes \
        net/ipv6/netfilter.symtypes \
        net/netfilter/core.symtypes \
        kernel/fork.symtypes \
        kernel/sched/core.symtypes \
        kernel/cgroup/cgroup.symtypes \
        fs/inode.symtypes \
        fs/super.symtypes \
        fs/namespace.symtypes \
        fs/notify/fsnotify.symtypes \
        net/core/dev.symtypes \
        net/core/sock.symtypes
)

for unit in net/ipv4/netfilter net/ipv6/netfilter net/netfilter/core kernel/fork kernel/sched/core kernel/cgroup/cgroup fs/inode fs/super fs/namespace fs/notify/fsnotify net/core/dev net/core/sock; do
    test -s "${OUT_DIR}/${unit}.symtypes" || exit 1
    mkdir -p "${DIST_DIR}/$(dirname "$unit")"
    cp "${OUT_DIR}/${unit}.symtypes" "${DIST_DIR}/${unit}.symtypes"
done

cp "${OUT_DIR}/.config" "${DIST_DIR}/resolved.config"

echo "BOSTON_KABI_DIAGNOSTIC_COMPLETE"
exit 0
'''

if text.count(anchor) != 1:
    raise SystemExit("Unexpected Google build script structure")

target.write_text(text.replace(anchor, replacement, 1))
target.chmod(0o755)

print("Diagnostic-only Google build script generated")

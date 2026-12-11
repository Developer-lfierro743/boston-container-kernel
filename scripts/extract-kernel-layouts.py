#!/usr/bin/env python3
"""Convert native pahole reports into baseline layout JSON."""

import argparse
import json
import re
import sys
from pathlib import Path

TARGETS = (
    "module",
    "task_struct",
    "user_struct",
    "nsproxy",
    "cgroup",
    "cgroup_root",
    "css_set",
    "cred",
    "user_namespace",
    "uid_gid_map",
    "ucounts",
    "ext_css_set",
    "cgroup_subsys_state",
    "cgroup_subsys",
    "cgroup_taskset",
    "css_task_iter",
    "cftype",
    "ipc_namespace",
)

REQUIRED = set(TARGETS) - {"ipc_namespace"}

SIZE = re.compile(r"/\*\s*size:\s*(\d+)")
MEMBER = re.compile(
    r"^\s*(.*?)\s*/\*\s*(\d+)"
    r"(?::\s*(\d+))?\s+(\d+)\s*\*/"
)

def extract(path, name):
    text = path.read_text(errors="replace")
    sizes = SIZE.findall(text)

    if not sizes:
        raise ValueError(f"{name}: structure size not found")

    members = []

    for line in text.splitlines():
        match = MEMBER.match(line)

        if not match:
            continue

        declaration, offset, bit_offset, size = match.groups()

        members.append({
            "declaration": declaration.strip(),
            "offset": int(offset),
            "size": int(size),
            "bit_offset": (
                int(bit_offset)
                if bit_offset is not None else None
            ),
        })

    if not members:
        raise ValueError(f"{name}: no member offsets found")

    return {
        "size": int(sizes[-1]),
        "members": members,
        "source": "pahole",
        "raw_layout": text,
    }

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("reports", type=Path)
    args = parser.parse_args()

    layouts = {}
    missing = []

    for name in TARGETS:
        path = args.reports / f"{name}.txt"

        if not path.is_file() or not path.stat().st_size:
            missing.append(name)
            continue

        layout = extract(path, name)
        layouts[name] = [layout]

        print(
            f"{name}: {layout['size']} bytes, "
            f"{len(layout['members'])} member records",
            file=sys.stderr,
            flush=True,
        )

    required_missing = REQUIRED.intersection(missing)

    if required_missing:
        raise SystemExit(
            f"Missing required layouts: "
            f"{sorted(required_missing)}"
        )

    print(
        f"Extracted {len(layouts)} structures",
        file=sys.stderr,
        flush=True,
    )

    json.dump(layouts, sys.stdout, indent=2)
    print()

if __name__ == "__main__":
    main()

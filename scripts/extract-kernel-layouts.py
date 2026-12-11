#!/usr/bin/env python3

import sys
import json
from elftools.elf.elffile import ELFFile

targets = {
    "module",
    "task_struct",
    "user_struct",
    "cgroup",
    "cgroup_root",
    "css_set",
    "nsproxy",
    "ipc_namespace",
}

layouts = {}

with open(sys.argv[1], "rb") as f:
    elf = ELFFile(f)
    dwarf = elf.get_dwarf_info()

    for cu in dwarf.iter_CUs():
        for die in cu.iter_DIEs():
            if die.tag != "DW_TAG_structure_type":
                continue

            attrs = die.attributes

            if "DW_AT_name" not in attrs:
                continue

            name = attrs["DW_AT_name"].value.decode(
                errors="replace"
            )

            if name not in targets:
                continue

            if "DW_AT_byte_size" not in attrs:
                continue

            members = []

            for child in die.iter_children():
                if child.tag != "DW_TAG_member":
                    continue

                a = child.attributes
                member = a.get("DW_AT_name")
                offset = a.get("DW_AT_data_member_location")

                members.append({
                    "name": member.value.decode(
                        errors="replace"
                    ) if member else "<anonymous>",
                    "offset": offset.value
                    if offset and isinstance(offset.value, int)
                    else None,
                })

            layout = {
                "size": attrs["DW_AT_byte_size"].value,
                "members": members,
            }

            variants = layouts.setdefault(name, [])

            if layout not in variants:
                variants.append(layout)

json.dump(layouts, sys.stdout, indent=2)
print()

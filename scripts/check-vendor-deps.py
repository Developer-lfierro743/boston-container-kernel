#!/usr/bin/env python3

from pathlib import Path
from collections import defaultdict, Counter
from elftools.elf.elffile import ELFFile
import struct

home = Path.home()

roots = [
    home / "boston-kernel-backup/unpacked/vendor_boot/extracted/lib/modules",
    home / "boston-kernel-backup/vendor-dlkm",
]

kernel_exports = {}

for line in (home / "boston-build7/Module.symvers").read_text().splitlines():
    f = line.split()
    if len(f) >= 3:
        kernel_exports[f[1]] = int(f[0], 16)

providers = defaultdict(set)
requirements = []
stats = Counter()
unsupported = set()

for root in roots:
    for path in sorted(root.rglob("*.ko")):
        stats["module_files"] += 1

        with path.open("rb") as f:
            elf = ELFFile(f)

            if (elf.elfclass != 64
                or not elf.little_endian
                or elf["e_machine"] != "EM_AARCH64"
                or elf["e_type"] != "ET_REL"):
                raise ValueError(f"Unsupported ELF: {path}")

            symtab = elf.get_section_by_name(".symtab")

            if symtab is not None:
                symbols = list(symtab.iter_symbols())

                exports = {
                    s.name[10:]
                    for s in symbols
                    if s.name.startswith("__ksymtab_")
                    and s["st_shndx"] != "SHN_UNDEF"
                }

                for s in symbols:
                    if not s.name.startswith("__crc_"):
                        continue

                    name = s.name[6:]

                    if name not in exports:
                        continue

                    if s["st_shndx"] != "SHN_ABS":
                        unsupported.add(name)
                        continue

                    crc = s["st_value"] & 0xffffffff
                    providers[name].add((crc, str(path)))

            else:
                stats["missing_symtab"] += 1

            versions = elf.get_section_by_name("__versions")

            if versions is None or versions.data_size == 0:
                stats["no_version_records"] += 1
                continue

            data = versions.data()

            if len(data) % 64:
                raise ValueError(f"Invalid versions section: {path}")

            for offset in range(0, len(data), 64):
                crc = struct.unpack_from("<Q", data, offset)[0]
                name = data[offset+8:offset+64]
                name = name.split(b"\0", 1)[0].decode()

                if name not in kernel_exports:
                    requirements.append((path, name, crc))

print("=== VENDOR EXPORT INVENTORY ===")
print("Module files:", stats["module_files"])
print("Unique vendor exports with CRCs:", len(providers))
print("Unsupported CRC symbols:", len(unsupported))
print("Missing symbol tables:", stats["missing_symtab"])
print("Modules without version records:", stats["no_version_records"])

print("\n=== VENDOR DEPENDENCY CHECK ===")

for path, name, expected in requirements:
    entries = providers.get(name, set())
    values = {crc for crc, _ in entries}

    if name in unsupported:
        stats["unsupported"] += 1
        print("UNSUPPORTED:", path.name, name)

    elif not values:
        stats["missing"] += 1
        print("MISSING:", path.name, name)

    elif len(values) > 1:
        stats["conflicting"] += 1
        print("CONFLICT:", path.name, name,
              [hex(v) for v in sorted(values)])

    elif expected in values:
        stats["match"] += 1

    else:
        stats["mismatch"] += 1
        print("MISMATCH:", path.name, name,
              "expected:", hex(expected),
              "available:", [hex(v) for v in values])

print("\n=== FINAL SUMMARY ===")
print("Vendor dependency references:", len(requirements))

for key in ("match", "mismatch", "missing",
            "conflicting", "unsupported"):
    print(f"{key}: {stats[key]}")

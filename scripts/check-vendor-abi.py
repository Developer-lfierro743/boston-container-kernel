#!/usr/bin/env python3
"""Compare ARM64 vendor module CRC requirements against GKI exports."""

import argparse
from pathlib import Path
from collections import Counter
import struct

from elftools.elf.elffile import ELFFile

parser = argparse.ArgumentParser()
parser.add_argument("symvers", type=Path)
parser.add_argument("modules", nargs="+", type=Path)
args = parser.parse_args()

exports = {}

for line in args.symvers.read_text().splitlines():
    fields = line.split()
    if len(fields) >= 3:
        exports[fields[1]] = int(fields[0], 16)

files = set()

for root in args.modules:
    if root.is_file():
        files.add(root.resolve())
    elif root.is_dir():
        files.update(p.resolve() for p in root.rglob("*.ko"))

stats = Counter()
missing = Counter()
mismatches = Counter()

for path in sorted(files):
    try:
        with path.open("rb") as f:
            if f.read(4) != b"\x7fELF":
                print(f"SKIP non-ELF: {path.name}")
                stats["non_elf"] += 1
                continue

            f.seek(0)
            elf = ELFFile(f)

            if (
                elf.elfclass != 64
                or not elf.little_endian
                or elf["e_machine"] != "EM_AARCH64"
                or elf["e_type"] != "ET_REL"
            ):
                print(f"SKIP unsupported ELF: {path.name}")
                stats["unsupported"] += 1
                continue

            section = elf.get_section_by_name("__versions")

            if section is None:
                print(f"NO VERSIONS: {path.name}")
                stats["no_versions"] += 1
                continue

            data = section.data()

            if len(data) % 64:
                print(f"INVALID RECORD SIZE: {path.name}")
                stats["invalid"] += 1
                continue

            stats["modules_checked"] += 1
            local = Counter()

            for offset in range(0, len(data), 64):
                record = data[offset:offset + 64]
                crc = struct.unpack_from("<Q", record)[0]
                name = record[8:].split(b"\0", 1)[0].decode(
                    "ascii", errors="replace"
                )

                if name not in exports:
                    missing[name] += 1
                    local["unresolved"] += 1
                elif exports[name] != crc:
                    mismatches[name] += 1
                    local["mismatch"] += 1
                    print(
                        f"CRC MISMATCH {path.name}: {name} "
                        f"vendor=0x{crc:08x} "
                        f"kernel=0x{exports[name]:08x}"
                    )
                else:
                    local["match"] += 1

            stats.update(local)

            print(
                f"{path.name}: "
                f"match={local['match']} "
                f"mismatch={local['mismatch']} "
                f"unresolved={local['unresolved']}"
            )

    except Exception as exc:
        stats["errors"] += 1
        print(f"ERROR {path.name}: {exc}")

print("\n=== SUMMARY ===")
print(f"Candidate exports: {len(exports)}")
print(f"Module files discovered: {len(files)}")

for key, value in sorted(stats.items()):
    print(f"{key}: {value}")

print("\n=== UNIQUE CRC MISMATCHES ===")
for name, count in mismatches.most_common():
    print(f"{count:5} {name}")

print("\n=== UNRESOLVED SYMBOLS ===")
for name, count in missing.most_common():
    print(f"{count:5} {name}")

print("\nUnresolved symbols may be supplied by other vendor modules.")
print("Matching CRCs alone do not prove complete binary compatibility.")

# Boston Container Kernel (BCK)

An open-source Android Generic Kernel Image project for the
Motorola Moto G Stylus 5G (2024), codename Boston.

## Project status

Experimental development. Not ready for installation.

## Technical specifications

| Component | Specification |
|-----------|---------------|
| Device | Motorola Boston |
| SoC | Qualcomm Snapdragon 6 Gen 1 (SM6450) |
| Architecture | ARM64 |
| Kernel | Linux 5.10.240 |
| Android kernel branch | android12-5.10 |
| KMI generation | 9 |
| Compiler | Android Clang r416183b |
| Build system | Official Google kernel build infrastructure |

## Project objectives

- Native Linux container support.
- Docker and Podman compatibility.
- Systemd compatibility.
- PID, IPC and user namespace support.
- Control group resource isolation.
- Preserve stock Android functionality.
- Preserve Motorola vendor module compatibility.
- Retain kernel security protections.

These objectives are planned features, not completed capabilities.

## Development architecture

The project uses a hybrid development infrastructure:

- Private experimental development repository.
- Public build and release repository.
- Pinned upstream source revisions.
- GitHub Actions automated compilation.
- Kernel compatibility validation before releases.

## Security

Full LTO, CFI and strict KMI validation are retained
for baseline builds.

Experimental kernel images must not be considered
safe for installation until hardware and ABI
compatibility testing has been completed.

## License

The Linux kernel is licensed under GPL-2.0-only,
with applicable exceptions and per-file licenses.

Distributed modified kernel binaries will be accompanied
by their complete corresponding source and build scripts.

See LICENSE and LICENSES/ for details.

## Disclaimer

This is an independent community project.
It is not affiliated with Motorola, Qualcomm or Google.

Installing modified kernels may cause boot failures,
data loss or hardware functionality regressions.

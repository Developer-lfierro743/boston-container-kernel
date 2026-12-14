# Boston Container Kernel (BCK)

[![Stable CI](https://github.com/Developer-lfierro743/boston-container-kernel/actions/workflows/build.yml/badge.svg?branch=stable)](https://github.com/Developer-lfierro743/boston-container-kernel/actions/workflows/build.yml)
[![V3 CI](https://github.com/Developer-lfierro743/boston-container-kernel/actions/workflows/build.yml/badge.svg?branch=build-v3)](https://github.com/Developer-lfierro743/boston-container-kernel/actions/runs/49202703035)
[![Linux](https://img.shields.io/badge/Linux-5.10.240-blue)](https://kernel.org)
![Architecture](https://img.shields.io/badge/Architecture-ARM64-orange)
[![License](https://img.shields.io/badge/License-GPL--2.0--only-blue)](LICENSE)
![Development](https://img.shields.io/badge/Development-Active-brightgreen)
![Build Engine](https://img.shields.io/badge/Build_Engine-V3-purple)
[![Release](https://img.shields.io/github/v/release/Developer-lfierro743/boston-container-kernel)](https://github.com/Developer-lfierro743/boston-container-kernel/releases)
[![Issues](https://img.shields.io/github/issues/Developer-lfierro743/boston-container-kernel)](https://github.com/Developer-lfierro743/boston-container-kernel/issues)
[![Stars](https://img.shields.io/github/stars/Developer-lfierro743/boston-container-kernel)](https://github.com/Developer-lfierro743/boston-container-kernel/stargazers)

**Native Linux. Modern kernel capabilities. Android compatibility.**

Boston Container Kernel is an independent, open-source Android
Generic Kernel Image (GKI) project for the Motorola Moto G Stylus
5G (2024), codename Boston.

BCK extends the Android Linux kernel with native container
capabilities and selected modern Linux kernel backports while
aiming to preserve Android functionality, vendor compatibility
and kernel security.

## Project status

| Component | Status |
|---|---|
| Stable development baseline | RC7 |
| Experimental kernel | RC8 |
| Latest build infrastructure | V3 |
| Native Linux containers | Hardware tested |
| RC8 compilation | Successful |
| RC8 hardware validation | Pending |
| Public installation readiness | Experimental |

RC7 has been tested on physical Motorola Boston hardware.

RC8 introduces additional DMA-BUF synchronization functionality.
Its compilation has succeeded, but runtime validation is required
before promotion to the stable branch.

## Technical specifications

| Component | Specification |
|---|---|
| Device | Motorola Moto G Stylus 5G (2024) |
| Codename | Boston |
| SoC | Qualcomm Snapdragon 6 Gen 1 (SM6450) |
| GPU | Qualcomm Adreno 710 |
| Architecture | ARM64 / AArch64 |
| Linux kernel | 5.10.240 |
| Android kernel branch | android12-5.10 |
| KMI generation | 9 |
| Compiler | Android Clang r416183b |
| Build system | Official Google GKI infrastructure |
| Link-time optimization | Full LTO |
| Toolchain | Hermetic |

## Feature compatibility

The following results reflect development testing on the
developer's physical device and companion userspace environment.

| Feature | Status |
|---|---|
| Native Ubuntu 24.04 LTS | Tested |
| Native systemd | Tested |
| System V IPC | Enabled |
| POSIX message queues | Enabled |
| PID, IPC and user namespaces | Enabled |
| SECCOMP | Enabled |
| OverlayFS | Tested |
| Container networking | Tested |
| Virtual Ethernet | Tested |
| Docker rootful | Tested with limitations |
| Docker rootless | Tested with limitations |
| Podman rootful | Tested with limitations |
| Podman rootless | Tested with limitations |
| SSH connectivity | Tested |
| Hardware Vulkan rendering | Tested |
| OpenGL through Zink | Tested |
| LXQt desktop | Tested with presentation fallback |
| Audio integration | Tested |
| DMA-BUF allocation | Tested |
| DMA-BUF sync file export | RC8, runtime validation pending |
| DMA-BUF sync file import | Not implemented |
| Direct GPU presentation | Under development |
| Full cgroup resource isolation | Incomplete |
| Battery and thermal optimization | Planned |

Some features require companion userspace components and are
not provided by the kernel alone.

## Boston Build Engine V3

Boston uses a custom CI orchestration layer around Google's
official kernel build infrastructure.

V3 introduces:

- Adaptive CPU allocation.
- Memory-aware linker concurrency.
- Storage-aware swap allocation.
- Normal build scheduling priority.
- Enhanced resource pressure monitoring.
- Periodic runner heartbeat reports.
- Persistent compiler caching infrastructure.
- Pinned Clang compiler wrapper.
- Compiler cache statistics.
- Existing KMI and vendor ABI validation.

### Build performance

| Build | Duration | Result |
|---|---|---|
| V2 / RC7 | 33m 34s | Successful |
| V2 / RC8 | 1h 6m 3s | Runner disconnected |
| V3 / RC8 | 25m 37s | Successful |

First successful V3 build:

https://github.com/Developer-lfierro743/boston-container-kernel/actions/runs/49202703035

Recorded on December 13, 2026.

Build durations are historical observations, not controlled
benchmarks or guaranteed performance targets.

## Development channels

| Branch | Purpose |
|---|---|
| stable | Verified development baseline and public documentation |
| main | General development |
| experimental | Experimental kernel features |
| boston-rc7 | RC7 development history |
| boston-rc8 | RC8 synchronization backport |
| build-v3 | V3 build infrastructure development |

Experimental features must complete compilation, compatibility
validation and hardware regression testing before promotion.

## Build architecture

    Pinned Google source revisions
                 |
          Patch application
                 |
        Kernel configuration
                 |
      Boston Build Engine V3
                 |
       Google GKI compilation
                 |
          Full LTO linking
                 |
       KMI and ABI validation
                 |
         Artifact packaging
                 |
        Hardware validation

## Building

The repository contains build orchestration scripts,
kernel configuration fragments, source revision locks
and kernel patches.

Google kernel sources and toolchains are retrieved using
pinned revisions.

Builds are executed through GitHub Actions.

To trigger the experimental V3 workflow using GitHub CLI:

    gh workflow run build.yml --ref build-v3

To inspect recent builds:

    gh run list --workflow build.yml --limit 5

The build environment requires substantial storage,
memory and CPU resources.

## Security

Boston aims to preserve Android's existing security model.

The project retains:

- Full link-time optimization.
- Baseline CFI configuration.
- Strict KMI enforcement.
- Pinned upstream source revisions.
- Vendor ABI compatibility checks.
- Kernel security protections.
- SELinux enforcing operation during verified RC7 testing.

Native containers remain experimental.

Container workloads must be trusted until resource isolation
and security boundaries have been fully validated.

Static ABI validation does not guarantee complete binary
or runtime compatibility.

## Hardware testing and installation

Boston currently targets Motorola Boston hardware.

Compatibility with other devices, firmware revisions
and vendor module configurations is not guaranteed.

Before testing a modified kernel:

- Back up important personal data.
- Preserve original boot and recovery images.
- Verify artifact checksums.
- Verify device and firmware compatibility.
- Prefer temporary boot testing where supported.
- Test Android functionality before permanent installation.

A successful compilation does not establish that a kernel
is safe for installation.

Temporary boot testing does not eliminate the possibility
of persistent data corruption.

## Roadmap

### Near term

- RC8 hardware validation.
- DMA-BUF synchronization testing.
- Direct Vulkan presentation.
- Build Engine V3 cache validation.
- Native GPU access from OCI containers.

### Long term

- Modern Linux kernel backports.
- Improved container resource isolation.
- CPU and memory efficiency.
- Battery and thermal optimization.
- Storage reliability.
- Broader hardware compatibility research.
- Automated regression testing.
- Reproducible release infrastructure.

## Contributing

Contributions, technical research, bug reports and
compatibility testing are welcome.

When reporting issues, include:

- Device and firmware version.
- Boston kernel revision.
- Build workflow run ID.
- Relevant diagnostic logs.
- Steps to reproduce the issue.
- Expected and actual behavior.

Kernel patches should preserve security protections
and vendor compatibility wherever possible.

## License

The Linux kernel is licensed under GPL-2.0-only,
with applicable exceptions and per-file licenses.

Distributed modified kernel binaries will be accompanied
by their complete corresponding source and build scripts.

See LICENSE and LICENSES/ for details.

## Acknowledgments

Boston builds upon the work of:

- Linux kernel developers and maintainers.
- Android Open Source Project contributors.
- Google Android Common Kernel maintainers.
- The broader Linux and Android open-source community.

## Disclaimer

Boston is an independent open-source project.

It is not affiliated with or endorsed by Motorola,
Qualcomm or Google.

Installing modified kernels may cause boot failures,
data loss, security regressions or hardware functionality
regressions.

Use experimental builds at your own risk.

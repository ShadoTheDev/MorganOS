# Development Guide

## Host Environment Requirements

MorganOS is an Arch Linux distribution built with `archiso`.

- **Recommended Build Host:** Arch Linux (`x86_64`) or an Arch Linux container/VM with:
  - `archiso`
  - `qemu-full` (for local VM testing)
  - `edk2-ovmf` (for UEFI VM testing)
  - `git`, `python` (3.11+), `cmake`, `ninja`, `qt6-base`, `qt6-declarative`
- **Windows Host Note:** `mkarchiso` and `pacman` require a Linux kernel/rootfs environment. On Windows, develop and edit in `s:\MorganOS`, then build and boot-test the ISO inside an Arch Linux VM, WSL2 Arch instance, or CI runner.

## Building the ISO (on Arch Linux)

```bash
sudo ./scripts/build-iso.sh
```

The output ISO will be placed in `out/`.

## Cloud CI Builds (GitHub Actions)

Every push to `main` (or manual trigger in the **Actions** tab) runs [.github/workflows/build-iso.yml](.github/workflows/build-iso.yml) inside a privileged `archlinux:latest` container and uploads `morganos-iso-x86_64` as a downloadable artifact.

## Testing in QEMU (on Arch Linux)

```bash
./scripts/test-vm.sh
```

## Coding Conventions

- **C++ / Qt 6 / QML:** Follow KDE/Qt naming conventions (`CamelCase` classes, `camelCase` methods/properties).
- **Python:** Python 3.11+, type hints on public functions, explicit error handling.
- **Bash:** `set -euo pipefail`, quote all variable expansions, no hardcoded developer paths.

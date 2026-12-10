# Installation Guide

> [!IMPORTANT]
> MorganOS is currently in **Phase 1 (Foundation)**. Installation media must be built on an Arch Linux host using `archiso` and tested in a virtual machine (QEMU/KVM) before bare-metal deployment.

## Building Bootable Media (Arch Linux Host)

1. Install prerequisites on Arch Linux:
   ```bash
   sudo pacman -S --needed archiso qemu-full edk2-ovmf git
   ```
2. Build the ISO:
   ```bash
   sudo ./scripts/build-iso.sh
   ```
3. Test the generated ISO in QEMU:
   ```bash
   ./scripts/test-vm.sh
   ```

## Live Environment Credentials (Phase 1 ISO)

- **Default live user:** `morgan` (password: `morgan`, `sudo` enabled via `wheel` group)
- **Session:** KDE Plasma (Wayland) via SDDM

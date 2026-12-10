# MorganOS

**MorganOS** is an independent, Arch Linux-based operating system featuring an original **Liquid Glass** desktop environment built on **KDE Plasma (Wayland / KWin)** with a Windows 11-inspired spatial layout, unified application management across **Linux, Windows, Android, and macOS** compatibility layers, built-in **systemd-journald** diagnostics, and a **signed Git-release update pipeline**.

> [!NOTE]
> **Project Status:** Phase 1 (Foundation & Archiso Profile) — Initial repository structure, architecture, roadmap, and Archiso profile scaffolding. Not yet built or booted into an ISO on this Windows host (requires an Arch Linux build environment).

## Core Architecture

- **Base OS:** Arch Linux (`x86_64`), Pacman, systemd, systemd-journald, PipeWire, NetworkManager
- **Desktop Foundation:** KDE Plasma 6, KWin (Wayland primary, X11 session fallback), SDDM
- **Visual Language:** Original Liquid Glass design language (Qt 6 / QML / KWin effects) with Full, Reduced Transparency, and Performance modes
- **Four Application Worlds:**
  - **Linux:** Native Pacman, Flatpak, AppImage, AUR (with explicit trust warnings)
  - **Windows:** Wine, Proton, `umu-launcher`, Winetricks, DXVK, VKD3D-Proton (+ optional KVM/QEMU VM integration)
  - **Android:** Waydroid (with Google-free default and optional user-selected Google services)
  - **macOS (Experimental, disabled by default):** Darling (strictly subject to upstream API/kernel limitations and Apple licensing boundaries)
- **Diagnostics:** `System Monitor & Diagnostics` built on `systemd-journald` with Developer Mode toggle
- **Updates:** `System Update` backed by signed GitHub/Git release metadata and verified package/artifact deployment (never raw `git pull`)

## Repository Layout

```text
MorganOS/
├── archiso/                # Phase 1: Archiso profile (packages, airootfs, syslinux/grub/systemd-boot)
├── base/                   # Base OS configs, systemd units, polkit, firewall, sysctl
├── desktop/                # Phase 2: Liquid Glass KWin effects, Plasma shell, custom QML/C++ components
├── apps/                   # Phase 3-8: System Monitor & Diagnostics, System Update, Settings, App Manager
├── compat/                 # Phase 4-7: Unified launcher, Windows/Android/macOS compatibility managers
├── scripts/                # Build, ISO generation, VM testing, and validation scripts
├── docs/                   # Additional design specs and architectural decision records
├── ARCHITECTURE.md
├── ROADMAP.md
├── DEVELOPMENT.md
├── COMPATIBILITY.md
├── INSTALLATION.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── THIRD-PARTY-LICENSES.md
```

## Documentation

- [Architecture](ARCHITECTURE.md)
- [Development Roadmap](ROADMAP.md)
- [Development Guide](DEVELOPMENT.md)
- [Application Compatibility](COMPATIBILITY.md)
- [Installation Guide](INSTALLATION.md)
- [Changelog](CHANGELOG.md)
- [Contributing](CONTRIBUTING.md)
- [Third-Party Licenses](THIRD-PARTY-LICENSES.md)

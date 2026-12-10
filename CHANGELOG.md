# Changelog

All notable changes to MorganOS will be documented in this file.

## [0.2.0-dev] — 2026-12-10 (Phase 2A — Liquid Glass Foundation)

### Added
- `desktop/theme/MorganOS/LiquidGlass/` (`Theme.qml`, `GlassSurface.qml`, `qmldir`) with Full, Reduced Transparency, and Performance modes.
- `desktop/kwin/` (`kwinrc`, `kdeglobals`) and deployed defaults into `archiso/airootfs/etc/xdg/` for KWin Wayland blur and dark palette.
- `desktop/shell/` (`Taskbar.qml`, `StartMenu.qml`, `ShellPreview.qml`) and `desktop/CMakeLists.txt`.

### Fixed
- Suppressed `systemd-firstboot` live-ISO console timezone prompt via `10-skip-live.conf` and `morganos-localtime.conf` (`UTC` default).

## [0.1.0-dev] — 2026-12-10 (Phase 1 — Foundation)

### Added
- Initialized MorganOS repository structure (`archiso/`, `base/`, `desktop/`, `apps/`, `compat/`, `scripts/`, `docs/`).
- Created core project documentation (`README.md`, `ARCHITECTURE.md`, `ROADMAP.md`, `DEVELOPMENT.md`, `COMPATIBILITY.md`, `INSTALLATION.md`, `CONTRIBUTING.md`, `THIRD-PARTY-LICENSES.md`).
- Created Phase 1 Archiso profile (`archiso/`) configured for Arch Linux `x86_64` with KDE Plasma 6, KWin Wayland, SDDM, NetworkManager, PipeWire, and `systemd-journald`.
- Added ISO build (`scripts/build-iso.sh`), VM test (`scripts/test-vm.sh`), and static profile validation (`scripts/validate-profile.py`) scripts.

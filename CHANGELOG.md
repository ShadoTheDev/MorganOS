# Changelog

All notable changes to MorganOS will be documented in this file.

## [0.6.0-dev] — 2026-12-11 (Phase 6 — Android Compatibility)

### Added
- `compat/android/` (`android_manager.py`, `AndroidManagerWindow.qml`, `morganos-android-manager.desktop`) for Waydroid container/binderfs checks, Google-free vs. optional GAPPS initialization, `.apk` installation, individual app launching, shared folder access, and Unified Launcher syncing.
- Updated `compat/router/installer_router.py` and `scripts/build-iso.sh` for `.apk` routing and Phase 6 staging.

## [0.5.0-dev] — 2026-12-11 (Phase 5 — Windows Compatibility)

### Added
- `compat/windows/` (`windows_manager.py`, `WindowsManagerWindow.qml`, `morganos-windows-manager.desktop`) for Wine prefix lifecycle, runner detection (`wine`, `umu-run`, Proton), `.exe`/`.msi` launching with log capture, `winetricks`, shortcut registration into `compat-apps.json`, and optional `virt-manager` KVM/QEMU hook.
- Updated `compat/router/installer_router.py` to hand off `.exe` and `.msi` files to Windows Application Manager.
- Added `wine`, `winetricks`, `wine-mono`, `wine-gecko`, and `lib32-*` Vulkan/Mesa packages to `archiso/packages.x86_64`.

## [0.4.0-dev] — 2026-12-11 (Phase 4 — Unified Application Management)

### Added
- `compat/launcher/app_index.py` indexing `.desktop`, Flatpak, AppImage, and `~/.local/share/morganos/compat-apps.json` entries.
- `compat/router/` (`installer_router.py`, `InstallerDialog.qml`) for explicit-consent routing of `.exe`, `.msi`, `.apk`, `.deb`, `.rpm`, `.AppImage`, `.dmg`, and `.app` files.
- `apps/app-manager/` (`app_manager.py`, `AppManagerWindow.qml`, `morganos-app-manager.desktop`) for unified app launching and Polkit-authenticated Pacman installs.
- Added `flatpak` to `archiso/packages.x86_64` and wired Phase 4 into Dolphin KIO service menus and `scripts/build-iso.sh`.

## [0.3.1-dev] — 2026-12-10 (Phase 3B — MorganOS Settings & Dolphin Integration)

### Added
- `apps/settings/` (`settings.py`, `SettingsWindow.qml`, `morganos-settings.desktop`) wrapping KDE `kcmshell6` modules alongside MorganOS Liquid Glass, Control Center corner, and Developer Mode settings.
- `apps/files/` (`inspect_package.py`, `morganos-installer-inspect.desktop`) and `archiso/airootfs/etc/xdg/dolphinrc` for Dolphin defaults and safe package/installer inspection without execution.

## [0.3.0-dev] — 2026-12-10 (Phase 3A — System Monitor & Diagnostics)

### Added
- `apps/diagnostics/` (`diagnostics.py`, `DiagnosticsWindow.qml`, `morganos-diagnostics.desktop`) providing a Liquid Glass `systemd-journald` log viewer, severity/category/text filtering, system health overview, `.txt`/`.log` export, clipboard summary, and persistent Developer Mode toggle.

## [0.2.2-dev] — 2026-12-10 (Phase 2C — Native Plasma Layout, Widgets & Liquid Glass Terminal)

### Added
- `desktop/plasma/look-and-feel/org.morganos.liquidglass/` with floating centered Windows 11-inspired Plasma 6 panel layout and `breeze-dark` `plasmarc` defaults.
- `desktop/wallpaper/morganos-glass.svg` original Liquid Glass wallpaper.
- `desktop/plasma/plasmoids/org.morganos.calendar/` interactive Liquid Glass Calendar widget.
- `desktop/plasma/plasmoids/org.morganos.tasks/` persistent Liquid Glass Tasks widget (`KConfigXT`).
- `desktop/konsole/MorganOSGlass.profile` and `MorganOSGlass.colorscheme` (blurred translucent Konsole terminal profile, set as default in `konsolerc`).
- `apps/control-center/` (`control_center.py`, `ControlCenterOverlay.qml`, `morganos-control-center.desktop`) providing a floating top-right/top-left corner circle trigger and customizable iOS-style Control Center wired to `nmcli`, `bluetoothctl`, `wpctl`, and `brightnessctl`.

## [0.2.1-dev] — 2026-12-10 (Phase 2B — Shell Surfaces, SDDM Theme & ISO Integration)

### Added
- `ControlCenter.qml`, `NotificationCenter.qml`, `LockScreen.qml`, and `WindowSwitcher.qml` under `desktop/shell/`, wired into `ShellPreview.qml`.
- `desktop/sddm/morganos-glass/` SDDM Qt 6 Liquid Glass login theme and `10-morganos.conf` theme selection.
- `plasmashellrc` floating panel default and `morganos-shell-preview.desktop` desktop shortcut.
- `scripts/build-iso.sh` now automatically cleans `work/` (use `--no-clean` to skip) and stages `desktop/` Liquid Glass components into `archiso/airootfs/`.
- Added `qt6-declarative` to `archiso/packages.x86_64` for `qml6`.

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

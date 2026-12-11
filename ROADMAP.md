# MorganOS Development Roadmap

## Phase 1 — Foundation *(Completed)*
- [x] Repository structure and core documentation
- [x] Archiso `releng`-derived profile (`archiso/`) with KDE Plasma 6, KWin Wayland, SDDM, NetworkManager, PipeWire, systemd-journald
- [x] Base OS configuration (`base/`) and build/VM test scripts (`scripts/`)
- [x] First bootable ISO build (`morganos-2026.12.10-x86_64.iso`) & VirtualBox boot verification (Plasma, NetworkManager, Dolphin verified)

## Phase 2 — Desktop Experience *(Completed — Pending Visual Verification)*
- [x] Liquid Glass design tokens (QML theme module, 3 performance modes: Full / Reduced / Performance)
- [x] KWin blur, rounded corners, and shadow configuration
- [x] Custom Windows 11-inspired Taskbar, Start Menu, Control Center, Notification Center, Lock Screen, and Window Switcher (QML)
- [x] SDDM Liquid Glass login theme (`morganos-glass`) and ISO staging integration
- [x] Native Plasma 6 Look-and-Feel (`org.morganos.liquidglass`), floating centered panel, custom wallpaper, Calendar & Tasks widgets, and Liquid Glass Konsole terminal profile

## Phase 3 — System Utilities *(Completed — Pending Visual Verification)*
- [x] Custom Settings application (wrapping KDE KCMs + MorganOS settings)
- [x] Customized Dolphin File Manager integration & package MIME handlers
- [x] **System Monitor & Diagnostics** (`systemd-journald` viewer, severity filtering, export `.txt`/`.log`, Developer Mode toggle)

## Phase 4 — Application Management *(Completed — Pending Runtime Verification)*
- [x] Unified Application Launcher index (Linux, Windows, Android, macOS metadata)
- [x] File/installer detection router (`.exe`, `.msi`, `.apk`, `.deb`, `.rpm`, `.AppImage`, `.dmg`, `.app`)
- [x] Linux application integration (Pacman, Flatpak, AppImage, Polkit-authenticated installs)

## Phase 5 — Windows Compatibility *(Completed — Pending Runtime Verification)*
- [x] Wine, Winetricks, Proton/`umu-launcher` runner detection, and 32-bit Vulkan/Mesa libraries
- [x] Windows Application Manager (prefix management, `.exe`/`.msi` execution, shortcut registration, removal, and optional KVM/QEMU hook)

## Phase 6 — Android Compatibility *(Completed — Pending Runtime Verification)*
- [x] Waydroid integration, `binderfs` & container status checks, Google-free (VANILLA) default & optional GAPPS setup
- [x] APK installation, individual app launching, shared folder access, and Unified Launcher sync

## Phase 7 — macOS Compatibility *(Experimental — Completed, Disabled by Default)*
- [x] Darling integration, `.app` bundle `Info.plist` inspector, and launcher registration
- [x] Experimental compatibility settings (disabled by default) with clear technical & legal boundaries

## Phase 8 — Update Infrastructure *(Completed — Pending Signed Release Test)*
- [x] Signed Git release metadata & SHA-256 / GPG verification pipeline (no raw `git pull`)
- [x] **System Update** GUI application (check, changelog, download & verify, Polkit-authenticated install, postpone, history, journald logging)

## Phase 9 — Final Integration *(Completed — Ready for Release ISO Build)*
- [x] Fixed `/etc/xdg/kdeglobals` + first-login `plasma-apply-lookandfeel` autostart so `org.morganos.liquidglass` applies on boot
- [x] Pinned MorganOS apps onto centered taskbar, removed Desktop Preview shortcut, and added one-click Desktop Bug Report in Diagnostics
- [x] Added Python unit test suite (`tests/test_morganos.py`) & CI test execution in GitHub Actions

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

## Phase 4 — Application Management *(Next)*
- [ ] Unified Application Launcher index (Linux, Windows, Android, macOS metadata)
- [ ] File/installer detection router (`.exe`, `.msi`, `.apk`, `.deb`, `.rpm`, `.AppImage`, `.dmg`, `.app`)
- [ ] Linux application integration (Pacman, Flatpak, AppImage, AUR warnings)

## Phase 5 — Windows Compatibility
- [ ] Wine, Proton, `umu-launcher`, Winetricks, DXVK, VKD3D-Proton integration
- [ ] Windows Application Manager (prefix management, runtime deps, shortcuts, diagnostics)
- [ ] Optional KVM/QEMU Windows VM integration (user-supplied media only)

## Phase 6 — Android Compatibility
- [ ] Waydroid integration, `binderfs` kernel configuration, `.apk` installer workflow
- [ ] Android Settings panel (Google-free default + optional Google services setup)
- [ ] Desktop window, clipboard, and file-sharing integration

## Phase 7 — macOS Compatibility *(Experimental)*
- [ ] Darling integration, `.app` bundle inspector, launcher registration
- [ ] Experimental macOS compatibility settings (disabled by default)
- [ ] Graceful failure reporting & legal/technical boundary enforcement

## Phase 8 — Update Infrastructure
- [ ] Signed Git release metadata schema & verification pipeline
- [ ] **System Update** GUI application (check, changelog, verify, apply, history, postpone, rollback hooks)

## Phase 9 — Final Integration
- [ ] End-to-end VM & bare-metal installation testing
- [ ] Performance profiling, security & Polkit audit, ISO release candidate

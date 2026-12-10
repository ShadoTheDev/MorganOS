# Application Compatibility Matrix

MorganOS unifies four application ecosystems under a single launcher while remaining transparent about technical and legal boundaries.

| Ecosystem | Primary Technologies | Status | Notes & Limitations |
|---|---|---|---|
| **Linux** | Pacman, Flatpak, AppImage, AUR | Planned (Phase 4) | First-class support. AUR packages require explicit user trust confirmation. |
| **Windows** | Wine, Proton, `umu-launcher`, Winetricks, DXVK, VKD3D-Proton, optional KVM/QEMU | Planned (Phase 5) | Kernel-level anti-cheat and certain proprietary drivers are unsupported in Wine/Proton; optional VM requires user-supplied Windows media/license. |
| **Android** | Waydroid (LXC + Wayland) | Planned (Phase 6) | Google-free default; optional Google services subject to user opt-in. Requires kernel `binderfs` support. |
| **macOS** | Darling | Planned / Experimental (Phase 7) | **Disabled by default.** Many macOS GUI frameworks and Apple Silicon/kernel-dependent apps will not run. No proprietary Apple OS components are distributed. |

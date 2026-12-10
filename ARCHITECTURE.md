# MorganOS Architecture

## 1. Design Principles

1. **Arch Linux Foundation:** Maintain full compatibility with Arch Linux (`x86_64`), `pacman`, `systemd`, and standard Linux CLI tooling. Do not replace established Linux subsystems without a clear technical justification.
2. **KDE Plasma Integration:** Build on KDE Plasma 6, KWin (Wayland preferred, X11 fallback), and Qt 6 / QML rather than reimplementing window management, display configuration, or power management from scratch.
3. **Modular Separation:** Separate base OS configuration, desktop UI, system applications, compatibility managers, diagnostics, and update infrastructure into independent, testable components.
4. **Honest Compatibility:** Clearly distinguish native, translated, containerized, virtualized, and experimental execution. Never claim universal compatibility.
5. **Security by Default:** Polkit-based privilege escalation, user-level execution, signed update verification, and no silent execution of untrusted installers or remote scripts.

## 2. System Layers

```text
+-----------------------------------------------------------------------+
|                     Liquid Glass Desktop (KDE Plasma 6)               |
|  Taskbar | Start Menu | Control Center | Notification Center | Lock   |
+-----------------------------------------------------------------------+
|                        MorganOS System Applications                   |
|  Files (Dolphin) | Settings | System Monitor & Diagnostics | Update   |
+-----------------------------------------------------------------------+
|                     Unified Application Management                    |
|  Unified Launcher | MIME/Installer Router | Compat Manager UI         |
+----------------+----------------+----------------+--------------------+
|  Linux Native  | Windows Compat | Android Compat | macOS (Experim.)   |
|  Pacman/Flatpak| Wine/Proton/   | Waydroid       | Darling            |`
|  AppImage      | DXVK/VKD3D/umu | (LXC/Wayland)  | (Disabled default) |
+----------------+----------------+----------------+--------------------+
|                     Core Linux & System Services                      |
|  Arch Linux x86_64 | systemd + journald | PipeWire | NetworkManager   |
|  Polkit | nftables/ufw | KWin Wayland | SDDM | Pacman                 |
+-----------------------------------------------------------------------+
```

## 3. Technology Stack

| Component | Technology | Rationale |
|---|---|---|
| Base OS & ISO | Arch Linux + `archiso` | Rolling base, clean packaging, reproducible ISO builds |
| Compositor / DE | KDE Plasma 6, KWin, SDDM | Mature Wayland compositor, blur/shader support, Qt 6 integration |
| Desktop UI & Apps | C++20, Qt 6, QML, Kirigami | Native performance, seamless Plasma/KWin integration |
| System & Compat Tooling | Python 3, Bash | Rapid CLI/daemon orchestration for Wine, Waydroid, update verification |
| Logging | `systemd-journald` | Standard structured system & kernel logging without reinvention |
| Update Pipeline | Signed Git Releases + Pacman/Artifact deployer | Cryptographic verification and atomic/recoverable deployment |

## 4. Architectural Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| **Windows build host** | `archiso` (`mkarchiso`) and `pacman` require an Arch Linux environment | Provide Archiso profile + scripts ready for Arch Linux host/container/VM; validate syntax locally |
| **Darling macOS limitations** | Many macOS GUI apps rely on private/incomplete frameworks or Apple Silicon/kernel APIs | Mark Experimental, disable by default, fail gracefully with clear diagnostics |
| **Waydroid on non-standard kernels** | Waydroid requires `binder` / `ashmem` (or `memfd` + `binderfs`) kernel support | Target Arch `linux` / `linux-zen` kernels with `binder_linux` configuration tested in Phase 6 |
| **Liquid Glass GPU overhead** | Multi-layer blur shaders can degrade performance on low-end GPUs | Implement 3-tier graphics modes: Full, Reduced Transparency, Performance |
| **Rolling-release regressions** | Upstream Arch updates can break custom Plasma/KWin ABI | Pin/test custom packages against KDE Plasma versions and provide snapshot/rollback hooks |

#!/usr/bin/env python3
"""MorganOS Unified Installer & Package Router (explicit user consent required)."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import stat
import subprocess
import sys
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

ROUTES = {
    ".exe": {
        "environment": "Windows",
        "manager": "Windows Compatibility Manager (Wine / Proton)",
        "warning": "Executes a Windows binary inside a Wine prefix. Only run trusted software.",
        "phase": "Phase 5",
    },
    ".msi": {
        "environment": "Windows",
        "manager": "Windows Compatibility Manager (Wine MSI Installer)",
        "warning": "Installs a Windows MSI package into a Wine prefix.",
        "phase": "Phase 5",
    },
    ".apk": {
        "environment": "Android",
        "manager": "Android Compatibility Manager (Waydroid)",
        "warning": "Installs an Android package into the Waydroid container.",
        "phase": "Phase 6",
    },
    ".deb": {
        "environment": "Linux (.deb)",
        "manager": "Linux Package Import Workflow",
        "warning": "Debian packages are not native to Arch Linux; requires inspection/conversion.",
        "phase": "Phase 4",
    },
    ".rpm": {
        "environment": "Linux (.rpm)",
        "manager": "Linux Package Import Workflow",
        "warning": "RPM packages are not native to Arch Linux; requires inspection/conversion.",
        "phase": "Phase 4",
    },
    ".appimage": {
        "environment": "Linux (AppImage)",
        "manager": "MorganOS AppImage Launcher",
        "warning": "Marks the AppImage executable and copies it to ~/Applications.",
        "phase": "Phase 4",
    },
    ".dmg": {
        "environment": "macOS (Experimental)",
        "manager": "macOS Compatibility Manager (Darling)",
        "warning": "Experimental: macOS support is disabled by default and many GUI apps will not run.",
        "phase": "Phase 7",
    },
    ".app": {
        "environment": "macOS (Experimental)",
        "manager": "macOS Compatibility Manager (Darling)",
        "warning": "Experimental: macOS support is disabled by default and many GUI apps will not run.",
        "phase": "Phase 7",
    },
}


class RouterBridge(QObject):
    statusMessage = pyqtSignal(str)

    def __init__(self, target: Path) -> None:
        super().__init__()
        self._target = target
        ext = target.suffix.lower()
        route = ROUTES.get(ext, {
            "environment": "Unknown",
            "manager": "Unsupported format",
            "warning": "No MorganOS handler is registered for this file extension.",
            "phase": "N/A",
        })
        sha256 = "N/A"
        size_bytes = 0
        if target.is_file():
            size_bytes = target.stat().st_size
            h = hashlib.sha256()
            with target.open("rb") as fh:
                for chunk in iter(lambda: fh.read(65536), b""):
                    h.update(chunk)
            sha256 = h.hexdigest()

        self._info = {
            "name": target.name,
            "path": str(target),
            "extension": ext or "(none)",
            "environment": route["environment"],
            "manager": route["manager"],
            "warning": route["warning"],
            "phase": route["phase"],
            "sizeBytes": size_bytes,
            "sha256": sha256,
        }

    @pyqtProperty("QVariantMap", constant=True)
    def fileInfo(self) -> dict:
        return self._info

    @pyqtSlot()
    def proceedWithConsent(self) -> None:
        ext = self._target.suffix.lower()
        if ext == ".appimage" and self._target.is_file():
            dest_dir = Path.home() / "Applications"
            dest_dir.mkdir(parents=True, exist_ok=True)
            dest = dest_dir / self._target.name
            shutil.copy2(self._target, dest)
            dest.chmod(dest.stat().st_mode | stat.S_IXUSR)
            subprocess.Popen([str(dest)])
            self.statusMessage.emit(f"Installed to {dest} and launched.")
            return

        if ext in (".exe", ".msi"):
            win_mgr = Path("/usr/share/morganos/compat/windows/windows_manager.py")
            if not win_mgr.is_file():
                win_mgr = Path(__file__).resolve().parents[1] / "windows" / "windows_manager.py"
            if win_mgr.is_file():
                subprocess.Popen([sys.executable, str(win_mgr), str(self._target)])
                self.statusMessage.emit("Handed off to Windows Application Manager.")
            else:
                self.statusMessage.emit("Windows Application Manager is not installed.")
            return

        if ext == ".apk":
            android_mgr = Path("/usr/share/morganos/compat/android/android_manager.py")
            if not android_mgr.is_file():
                android_mgr = Path(__file__).resolve().parents[1] / "android" / "android_manager.py"
            if android_mgr.is_file():
                subprocess.Popen([sys.executable, str(android_mgr), str(self._target)])
                self.statusMessage.emit("Handed off to Android Compatibility Manager.")
            else:
                self.statusMessage.emit("Android Compatibility Manager is not installed.")
            return

        if ext in (".dmg", ".app"):
            mac_mgr = Path("/usr/share/morganos/compat/macos/macos_manager.py")
            if not mac_mgr.is_file():
                mac_mgr = Path(__file__).resolve().parents[1] / "macos" / "macos_manager.py"
            if mac_mgr.is_file():
                subprocess.Popen([sys.executable, str(mac_mgr), str(self._target)])
                self.statusMessage.emit("Handed off to Experimental macOS Compatibility Manager (disabled by default).")
            else:
                self.statusMessage.emit("macOS Compatibility Manager is not installed.")
            return

        self.statusMessage.emit(f"No automated installer action available for {ext or 'this file'}.")


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: installer_router.py <file>", file=sys.stderr)
        return 1
    target = Path(sys.argv[1])
    if not target.exists():
        print(f"Error: File not found: {target}", file=sys.stderr)
        return 1

    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Package Router")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = RouterBridge(target)
    engine.rootContext().setContextProperty("routerBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "InstallerDialog.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

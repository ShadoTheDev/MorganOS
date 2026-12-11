#!/usr/bin/env python3
"""MorganOS Windows Application Manager (Wine, Proton/umu-launcher, Winetricks, KVM/QEMU)."""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

DATA_DIR = Path.home() / ".local" / "share" / "morganos"
PREFIX_ROOT = DATA_DIR / "prefixes"
LOG_DIR = DATA_DIR / "logs"
WIN_APPS_DB = DATA_DIR / "windows-apps.json"
COMPAT_REGISTRY = DATA_DIR / "compat-apps.json"


def _load_json_list(path: Path) -> list[dict]:
    if path.is_file():
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            return data if isinstance(data, list) else []
        except (OSError, json.JSONDecodeError):
            pass
    return []


def _save_json_list(path: Path, items: list[dict]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(items, indent=2), encoding="utf-8")


class WindowsManagerBridge(QObject):
    changed = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self, initial_installer: str = "") -> None:
        super().__init__()
        self._initial_installer = initial_installer
        PREFIX_ROOT.mkdir(parents=True, exist_ok=True)
        LOG_DIR.mkdir(parents=True, exist_ok=True)
        self._prefixes: list[str] = []
        self._apps: list[dict] = []
        self._runners: list[str] = []
        self.refresh()

    @pyqtProperty(str, constant=True)
    def initialInstaller(self) -> str:
        return self._initial_installer

    @pyqtProperty("QStringList", notify=changed)
    def prefixes(self) -> list[str]:
        return self._prefixes

    @pyqtProperty("QVariantList", notify=changed)
    def installedApps(self) -> list[dict]:
        return self._apps

    @pyqtProperty("QStringList", notify=changed)
    def availableRunners(self) -> list[str]:
        return self._runners

    @pyqtProperty(bool, constant=True)
    def kvmAvailable(self) -> bool:
        return bool(shutil.which("virt-manager") or shutil.which("qemu-system-x86_64"))

    @pyqtSlot()
    def refresh(self) -> None:
        self._prefixes = sorted([p.name for p in PREFIX_ROOT.iterdir() if p.is_dir()]) if PREFIX_ROOT.is_dir() else []
        self._apps = _load_json_list(WIN_APPS_DB)

        runners: list[str] = []
        if shutil.which("wine"):
            runners.append("wine")
        if shutil.which("umu-run"):
            runners.append("umu-run")
        for compat_dir in (
            Path.home() / ".local" / "share" / "Steam" / "compatibilitytools.d",
            Path("/usr/share/steam/compatibilitytools.d"),
        ):
            if compat_dir.is_dir():
                for item in sorted(compat_dir.iterdir()):
                    if (item / "proton").is_file():
                        runners.append(f"proton:{item.name}")
        self._runners = runners or ["wine (not installed)"]
        self.changed.emit()

    @pyqtSlot(str)
    def createPrefix(self, name: str) -> None:
        clean = re.sub(r"[^a-zA-Z0-9_-]", "", name.strip())
        if not clean:
            self.statusMessage.emit("Invalid prefix name (use letters, numbers, - or _).")
            return
        prefix_dir = PREFIX_ROOT / clean
        if prefix_dir.exists():
            self.statusMessage.emit(f"Prefix '{clean}' already exists.")
            return
        if not shutil.which("wineboot"):
            prefix_dir.mkdir(parents=True, exist_ok=True)
            self.refresh()
            self.statusMessage.emit(f"Created prefix folder '{clean}' (wineboot not installed on host).")
            return

        env = {**os.environ, "WINEPREFIX": str(prefix_dir)}
        try:
            res = subprocess.run(["wineboot", "--init"], env=env, capture_output=True, text=True, timeout=60)
            if res.returncode == 0:
                self.statusMessage.emit(f"Initialized Wine prefix '{clean}'.")
            else:
                self.statusMessage.emit(f"wineboot exited with {res.returncode}: {res.stderr.strip()}")
        except (OSError, subprocess.TimeoutExpired) as exc:
            self.statusMessage.emit(f"Prefix init failed: {exc}")
        self.refresh()

    @pyqtSlot(str, str, str)
    def launchInstaller(self, installer_path: str, prefix_name: str, runner: str) -> None:
        target = Path(installer_path.strip())
        if not target.is_file():
            self.statusMessage.emit(f"File not found: {installer_path}")
            return

        prefix_dir = PREFIX_ROOT / (prefix_name.strip() or "default")
        prefix_dir.mkdir(parents=True, exist_ok=True)
        env = {**os.environ, "WINEPREFIX": str(prefix_dir)}

        if runner == "umu-run" and shutil.which("umu-run"):
            cmd = ["umu-run", str(target)]
        elif shutil.which("wine"):
            cmd = ["wine", "msiexec", "/i", str(target)] if target.suffix.lower() == ".msi" else ["wine", str(target)]
        else:
            self.statusMessage.emit("Wine is not installed on this system.")
            return

        log_file = LOG_DIR / f"wine-{prefix_dir.name}-{datetime.now().strftime('%Y%m%d-%H%M%S')}.log"
        try:
            with log_file.open("w", encoding="utf-8") as lf:
                subprocess.Popen(cmd, env=env, stdout=lf, stderr=subprocess.STDOUT, start_new_session=True)
            self.statusMessage.emit(f"Started {target.name} in prefix '{prefix_dir.name}'. Log: {log_file}")
        except OSError as exc:
            self.statusMessage.emit(f"Launch failed: {exc}")

    @pyqtSlot(str, str, str)
    def registerApp(self, app_name: str, exe_path: str, prefix_name: str) -> None:
        name = app_name.strip()
        exe = Path(exe_path.strip())
        prefix = prefix_name.strip() or "default"
        if not name or not exe_path.strip():
            self.statusMessage.emit("Provide both an application name and executable path.")
            return

        prefix_dir = PREFIX_ROOT / prefix
        cmd = f'env WINEPREFIX="{prefix_dir}" wine "{exe}"'
        app_id = "win-" + re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")

        win_apps = _load_json_list(WIN_APPS_DB)
        win_apps.append({
            "id": app_id,
            "name": name,
            "exe": str(exe),
            "prefix": prefix,
            "command": cmd,
            "installedAt": datetime.now().isoformat(timespec="seconds"),
        })
        _save_json_list(WIN_APPS_DB, win_apps)

        compat_apps = [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("id") != app_id]
        compat_apps.append({
            "id": app_id,
            "name": name,
            "icon": "wine",
            "category": "Windows",
            "environment": "Windows",
            "source": "Wine/Proton",
            "command": cmd,
            "status": "Compatibility",
        })
        _save_json_list(COMPAT_REGISTRY, compat_apps)

        desktop_dir = Path.home() / ".local" / "share" / "applications"
        desktop_dir.mkdir(parents=True, exist_ok=True)
        (desktop_dir / f"{app_id}.desktop").write_text(
            f"[Desktop Entry]\nType=Application\nName={name} (Windows)\nExec={cmd}\nIcon=wine\nCategories=Utility;\n",
            encoding="utf-8",
        )
        self.refresh()
        self.statusMessage.emit(f"Registered '{name}' in Unified Application Launcher.")

    @pyqtSlot(str)
    def removeApp(self, app_id: str) -> None:
        _save_json_list(WIN_APPS_DB, [a for a in _load_json_list(WIN_APPS_DB) if a.get("id") != app_id])
        _save_json_list(COMPAT_REGISTRY, [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("id") != app_id])
        shortcut = Path.home() / ".local" / "share" / "applications" / f"{app_id}.desktop"
        if shortcut.is_file():
            shortcut.unlink()
        self.refresh()
        self.statusMessage.emit(f"Removed Windows app entry '{app_id}'.")

    @pyqtSlot(str, str)
    def runWinetricks(self, prefix_name: str, verb: str) -> None:
        if not shutil.which("winetricks"):
            self.statusMessage.emit("winetricks is not installed.")
            return
        prefix_dir = PREFIX_ROOT / (prefix_name.strip() or "default")
        env = {**os.environ, "WINEPREFIX": str(prefix_dir)}
        subprocess.Popen(["konsole", "--hold", "-e", "winetricks", verb], env=env)
        self.statusMessage.emit(f"Started winetricks '{verb}' on prefix '{prefix_dir.name}'.")

    @pyqtSlot()
    def openVmManager(self) -> None:
        if shutil.which("virt-manager"):
            subprocess.Popen(["virt-manager"], start_new_session=True)
            self.statusMessage.emit("Launched virt-manager (user-supplied Windows media required).")
        else:
            self.statusMessage.emit("Install 'virt-manager' and 'qemu-full' for optional Windows KVM/QEMU VMs.")


def main() -> int:
    initial_file = sys.argv[1] if len(sys.argv) > 1 else ""
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Windows Application Manager")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = WindowsManagerBridge(initial_file)
    engine.rootContext().setContextProperty("winBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "WindowsManagerWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

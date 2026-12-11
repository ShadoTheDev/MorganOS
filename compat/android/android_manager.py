#!/usr/bin/env python3
"""MorganOS Android Compatibility Manager & Settings (Waydroid)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

DATA_DIR = Path.home() / ".local" / "share" / "morganos"
COMPAT_REGISTRY = DATA_DIR / "compat-apps.json"
WAYDROID_SHARED = Path.home() / ".local" / "share" / "waydroid" / "data" / "media" / "0"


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


class AndroidManagerBridge(QObject):
    changed = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self, initial_apk: str = "") -> None:
        super().__init__()
        self._initial_apk = initial_apk
        self._apps: list[dict] = []
        self._waydroid_installed = False
        self._binder_ready = False
        self._container_active = False
        self.refresh()

    @pyqtProperty(str, constant=True)
    def initialApk(self) -> str:
        return self._initial_apk

    @pyqtProperty(bool, notify=changed)
    def waydroidInstalled(self) -> bool:
        return self._waydroid_installed

    @pyqtProperty(bool, notify=changed)
    def binderReady(self) -> bool:
        return self._binder_ready

    @pyqtProperty(bool, notify=changed)
    def containerActive(self) -> bool:
        return self._container_active

    @pyqtProperty("QVariantList", notify=changed)
    def androidApps(self) -> list[dict]:
        return self._apps

    @pyqtSlot()
    def refresh(self) -> None:
        self._waydroid_installed = bool(shutil.which("waydroid"))
        self._binder_ready = Path("/dev/binderfs").exists() or Path("/dev/binder").exists()
        self._container_active = False

        if shutil.which("systemctl"):
            try:
                res = subprocess.run(
                    ["systemctl", "is-active", "waydroid-container"],
                    capture_output=True, text=True, timeout=2,
                )
                self._container_active = res.stdout.strip() == "active"
            except (OSError, subprocess.TimeoutExpired):
                pass

        apps: list[dict] = []
        if self._waydroid_installed and self._container_active:
            try:
                res = subprocess.run(["waydroid", "app", "list"], capture_output=True, text=True, timeout=5)
                name = ""
                pkg = ""
                for line in res.stdout.splitlines():
                    line = line.strip()
                    if line.startswith("Name:"):
                        name = line.split(":", 1)[1].strip()
                    elif line.startswith("packageName:"):
                        pkg = line.split(":", 1)[1].strip()
                        if name and pkg:
                            apps.append({"name": name, "package": pkg})
                            name, pkg = "", ""
            except (OSError, subprocess.TimeoutExpired):
                pass
        self._apps = apps
        self.changed.emit()

    @pyqtSlot(bool)
    def initializeEnvironment(self, include_gapps: bool) -> None:
        if not self._waydroid_installed:
            self.statusMessage.emit("Waydroid is not installed. Install 'waydroid' from AUR first.")
            return
        if not shutil.which("pkexec"):
            self.statusMessage.emit("pkexec not available for privileged Waydroid initialization.")
            return
        cmd = ["konsole", "--hold", "-e", "pkexec", "waydroid", "init"]
        if include_gapps:
            cmd.extend(["-s", "GAPPS"])
        subprocess.Popen(cmd)
        mode = "with optional Google Services (GAPPS)" if include_gapps else "Google-free (VANILLA)"
        self.statusMessage.emit(f"Started Waydroid initialization ({mode}).")

    @pyqtSlot()
    def toggleContainer(self) -> None:
        if not self._waydroid_installed:
            self.statusMessage.emit("Waydroid is not installed.")
            return
        action = "stop" if self._container_active else "start"
        subprocess.Popen(["konsole", "--hold", "-e", "pkexec", "systemctl", action, "waydroid-container"])
        self.statusMessage.emit(f"Requested waydroid-container {action}.")

    @pyqtSlot(str)
    def installApk(self, apk_path: str) -> None:
        target = Path(apk_path.strip())
        if not target.is_file():
            self.statusMessage.emit(f"APK file not found: {apk_path}")
            return
        if not self._waydroid_installed:
            self.statusMessage.emit("Waydroid is not installed.")
            return
        try:
            res = subprocess.run(["waydroid", "app", "install", str(target)], capture_output=True, text=True, timeout=60)
            if res.returncode == 0:
                self.statusMessage.emit(f"Installed {target.name} into Waydroid.")
                self.syncToUnifiedLauncher()
            else:
                self.statusMessage.emit(f"APK install failed: {(res.stderr or res.stdout).strip()}")
        except (OSError, subprocess.TimeoutExpired) as exc:
            self.statusMessage.emit(f"APK install error: {exc}")
        self.refresh()

    @pyqtSlot(str)
    def launchAndroidApp(self, package_name: str) -> None:
        if not self._waydroid_installed:
            return
        subprocess.Popen(["waydroid", "app", "launch", package_name], start_new_session=True)
        self.statusMessage.emit(f"Launched Android app: {package_name}")

    @pyqtSlot()
    def syncToUnifiedLauncher(self) -> None:
        self.refresh()
        existing = [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("environment") != "Android"]
        for app in self._apps:
            existing.append({
                "id": f"android-{app['package']}",
                "name": app["name"],
                "icon": "android",
                "category": "Android",
                "environment": "Android",
                "source": "Waydroid",
                "command": f"waydroid app launch {app['package']}",
                "status": "Compatibility",
            })
        _save_json_list(COMPAT_REGISTRY, existing)
        self.statusMessage.emit(f"Synced {len(self._apps)} Android app(s) to Unified Application Launcher.")

    @pyqtSlot()
    def openSharedFolder(self) -> None:
        WAYDROID_SHARED.mkdir(parents=True, exist_ok=True)
        if shutil.which("dolphin"):
            subprocess.Popen(["dolphin", str(WAYDROID_SHARED)], start_new_session=True)
        else:
            self.statusMessage.emit(f"Shared folder path: {WAYDROID_SHARED}")


def main() -> int:
    initial_apk = sys.argv[1] if len(sys.argv) > 1 else ""
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Android Compatibility Manager")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = AndroidManagerBridge(initial_apk)
    engine.rootContext().setContextProperty("androidBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "AndroidManagerWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

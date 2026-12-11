#!/usr/bin/env python3
"""MorganOS Experimental macOS Compatibility Manager (Darling — disabled by default)."""

from __future__ import annotations

import json
import os
import plistlib
import re
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

CONFIG_PATH = Path.home() / ".config" / "morganos" / "macos.json"
DATA_DIR = Path.home() / ".local" / "share" / "morganos"
LOG_DIR = DATA_DIR / "logs"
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


def inspect_app_bundle(bundle_path: Path) -> dict:
    """Inspect a macOS .app bundle using Info.plist without executing it."""
    plist_path = bundle_path / "Contents" / "Info.plist"
    if not bundle_path.is_dir() or not plist_path.is_file():
        return {"valid": False, "error": "Not a valid .app bundle (missing Contents/Info.plist)."}
    try:
        with plist_path.open("rb") as fh:
            info = plistlib.load(fh)
    except (OSError, plistlib.InvalidFileException) as exc:
        return {"valid": False, "error": f"Failed to parse Info.plist: {exc}"}

    exe_name = str(info.get("CFBundleExecutable", ""))
    exe_path = bundle_path / "Contents" / "MacOS" / exe_name if exe_name else None
    return {
        "valid": bool(exe_path and exe_path.is_file()),
        "name": str(info.get("CFBundleName") or bundle_path.stem),
        "bundleId": str(info.get("CFBundleIdentifier") or "unknown"),
        "version": str(info.get("CFBundleShortVersionString") or "0.0"),
        "executable": str(exe_path) if exe_path else "",
        "error": "" if (exe_path and exe_path.is_file()) else "Bundle executable missing under Contents/MacOS/.",
    }


class MacOSManagerBridge(QObject):
    changed = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self, initial_target: str = "") -> None:
        super().__init__()
        self._initial_target = initial_target
        LOG_DIR.mkdir(parents=True, exist_ok=True)
        self._config = self._load_config()
        self._apps: list[dict] = []
        self._inspected: dict = {}
        self.refresh()
        if initial_target:
            self.inspectBundle(initial_target)

    def _load_config(self) -> dict:
        if CONFIG_PATH.is_file():
            try:
                return json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                pass
        return {"experimentalEnabled": False}

    def _save_config(self) -> None:
        CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
        CONFIG_PATH.write_text(json.dumps(self._config, indent=2), encoding="utf-8")
        self.changed.emit()

    @pyqtProperty(str, constant=True)
    def initialTarget(self) -> str:
        return self._initial_target

    @pyqtProperty(bool, notify=changed)
    def experimentalEnabled(self) -> bool:
        return bool(self._config.get("experimentalEnabled", False))

    @pyqtSlot(bool)
    def setExperimentalEnabled(self, enabled: bool) -> None:
        self._config["experimentalEnabled"] = enabled
        self._save_config()
        self.statusMessage.emit(
            "Experimental macOS compatibility (Darling) enabled."
            if enabled
            else "Experimental macOS compatibility disabled."
        )

    @pyqtProperty(bool, constant=True)
    def darlingInstalled(self) -> bool:
        return bool(shutil.which("darling"))

    @pyqtProperty("QVariantMap", notify=changed)
    def inspectedBundle(self) -> dict:
        return self._inspected

    @pyqtProperty("QVariantList", notify=changed)
    def macosApps(self) -> list[dict]:
        return self._apps

    @pyqtSlot()
    def refresh(self) -> None:
        self._apps = [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("environment") == "macOS"]
        self.changed.emit()

    @pyqtSlot(str)
    def inspectBundle(self, path_str: str) -> None:
        target = Path(path_str.strip())
        if target.suffix.lower() == ".dmg":
            self._inspected = {
                "valid": False,
                "error": ".dmg disk images must be mounted/extracted first; no proprietary Apple OS assets are included.",
            }
            self.changed.emit()
            return
        self._inspected = inspect_app_bundle(target)
        self.changed.emit()
        if not self._inspected.get("valid"):
            self.statusMessage.emit(self._inspected.get("error", "Invalid bundle."))

    @pyqtSlot(str)
    def launchBundle(self, path_str: str) -> None:
        if not self.experimentalEnabled:
            self.statusMessage.emit("macOS compatibility is disabled by default. Enable Experimental Mode first.")
            return
        if not self.darlingInstalled:
            self.statusMessage.emit("Darling is not installed on this system (AUR / source build required).")
            return
        info = inspect_app_bundle(Path(path_str.strip()))
        if not info.get("valid"):
            self.statusMessage.emit(info.get("error", "Cannot launch invalid .app bundle."))
            return

        log_file = LOG_DIR / f"darling-{datetime.now().strftime('%Y%m%d-%H%M%S')}.log"
        try:
            with log_file.open("w", encoding="utf-8") as lf:
                subprocess.Popen(
                    ["darling", "shell", info["executable"]],
                    stdout=lf,
                    stderr=subprocess.STDOUT,
                    start_new_session=True,
                )
            self.statusMessage.emit(f"Launched via Darling (experimental). Log: {log_file}")
        except OSError as exc:
            self.statusMessage.emit(f"Darling launch failed: {exc}")

    @pyqtSlot(str)
    def registerBundle(self, path_str: str) -> None:
        info = inspect_app_bundle(Path(path_str.strip()))
        if not info.get("valid"):
            self.statusMessage.emit(info.get("error", "Cannot register invalid bundle."))
            return
        app_id = "macos-" + re.sub(r"[^a-z0-9]+", "-", info["name"].lower()).strip("-")
        items = [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("id") != app_id]
        items.append({
            "id": app_id,
            "name": info["name"],
            "icon": "application-x-executable",
            "category": "macOS (Experimental)",
            "environment": "macOS",
            "source": "Darling",
            "command": f'darling shell "{info["executable"]}"',
            "status": "Experimental",
        })
        _save_json_list(COMPAT_REGISTRY, items)
        self.refresh()
        self.statusMessage.emit(f"Registered '{info['name']}' as Experimental in Unified Launcher.")

    @pyqtSlot(str)
    def removeApp(self, app_id: str) -> None:
        _save_json_list(COMPAT_REGISTRY, [c for c in _load_json_list(COMPAT_REGISTRY) if c.get("id") != app_id])
        self.refresh()
        self.statusMessage.emit(f"Removed experimental entry '{app_id}'.")


def main() -> int:
    initial_target = sys.argv[1] if len(sys.argv) > 1 else ""
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS macOS Compatibility (Experimental)")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = MacOSManagerBridge(initial_target)
    engine.rootContext().setContextProperty("macBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "MacOSManagerWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

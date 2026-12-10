#!/usr/bin/env python3
"""MorganOS Settings — Liquid Glass preferences + KDE System Settings (kcmshell6) launcher."""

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

CC_CONFIG = Path.home() / ".config" / "morganos" / "controlcenter.json"
DIAG_CONFIG = Path.home() / ".config" / "morganos" / "diagnostics.json"
APPEARANCE_CONFIG = Path.home() / ".config" / "morganos" / "appearance.json"


def _read_json(path: Path, default: dict) -> dict:
    if path.is_file():
        try:
            return {**default, **json.loads(path.read_text(encoding="utf-8"))}
        except (OSError, json.JSONDecodeError):
            pass
    return dict(default)


def _write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2), encoding="utf-8")


class SettingsBridge(QObject):
    changed = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self) -> None:
        super().__init__()
        self._cc = _read_json(CC_CONFIG, {"corner": "top-right", "performanceMode": "full"})
        self._diag = _read_json(DIAG_CONFIG, {"developerMode": False})
        self._appearance = _read_json(APPEARANCE_CONFIG, {"darkMode": True, "performanceMode": "full"})

    @pyqtProperty(str, notify=changed)
    def performanceMode(self) -> str:
        return str(self._appearance.get("performanceMode", "full"))

    @pyqtSlot(str)
    def setPerformanceMode(self, mode: str) -> None:
        if mode in ("full", "reduced", "performance"):
            self._appearance["performanceMode"] = mode
            self._cc["performanceMode"] = mode
            _write_json(APPEARANCE_CONFIG, self._appearance)
            _write_json(CC_CONFIG, self._cc)
            self.changed.emit()
            self.statusMessage.emit(f"Liquid Glass mode set to '{mode}'.")

    @pyqtProperty(str, notify=changed)
    def controlCenterCorner(self) -> str:
        return str(self._cc.get("corner", "top-right"))

    @pyqtSlot(str)
    def setControlCenterCorner(self, corner: str) -> None:
        if corner in ("top-left", "top-right"):
            self._cc["corner"] = corner
            _write_json(CC_CONFIG, self._cc)
            self.changed.emit()
            self.statusMessage.emit(f"Control Center corner set to '{corner}'.")

    @pyqtProperty(bool, notify=changed)
    def developerMode(self) -> bool:
        return bool(self._diag.get("developerMode", False))

    @pyqtSlot(bool)
    def setDeveloperMode(self, enabled: bool) -> None:
        self._diag["developerMode"] = enabled
        _write_json(DIAG_CONFIG, self._diag)
        self.changed.emit()
        self.statusMessage.emit(f"Developer Mode {'enabled' if enabled else 'disabled'}.")

    @pyqtSlot(str)
    def openKcm(self, kcm_name: str) -> None:
        if shutil.which("kcmshell6"):
            subprocess.Popen(["kcmshell6", kcm_name])
            self.statusMessage.emit(f"Opened KDE module: {kcm_name}")
        elif shutil.which("systemsettings"):
            subprocess.Popen(["systemsettings"])
            self.statusMessage.emit("Opened KDE System Settings.")
        else:
            self.statusMessage.emit("kcmshell6 / systemsettings not available on this host.")

    @pyqtSlot()
    def openDiagnostics(self) -> None:
        diag_script = Path("/usr/share/morganos/diagnostics/diagnostics.py")
        if not diag_script.is_file():
            diag_script = Path(__file__).resolve().parents[1] / "diagnostics" / "diagnostics.py"
        subprocess.Popen([sys.executable, str(diag_script)])


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Settings")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = SettingsBridge()
    engine.rootContext().setContextProperty("settingsBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "SettingsWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

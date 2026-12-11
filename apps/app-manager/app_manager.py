#!/usr/bin/env python3
"""MorganOS Unified Application Launcher & Linux Package Manager."""

from __future__ import annotations

import os
import re
import shlex
import shutil
import subprocess
import sys
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

LAUNCHER_DIR = Path("/usr/share/morganos/compat/launcher")
if not LAUNCHER_DIR.is_dir():
    LAUNCHER_DIR = Path(__file__).resolve().parents[2] / "compat" / "launcher"
sys.path.insert(0, str(LAUNCHER_DIR))

from app_index import build_index  # noqa: E402


class AppManagerBridge(QObject):
    appsChanged = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self) -> None:
        super().__init__()
        self._all_apps: list[dict] = []
        self._filtered: list[dict] = []
        self.refresh()

    @pyqtProperty("QVariantList", notify=appsChanged)
    def apps(self) -> list[dict]:
        return self._filtered

    @pyqtSlot()
    def refresh(self) -> None:
        self._all_apps = build_index()
        self._filtered = list(self._all_apps)
        self.appsChanged.emit()

    @pyqtSlot(str, str)
    def filterApps(self, environment: str, query: str) -> None:
        q = query.strip().lower()
        result = []
        for item in self._all_apps:
            if environment not in ("All", "") and item.get("environment") != environment:
                continue
            if q and q not in item.get("name", "").lower() and q not in item.get("category", "").lower():
                continue
            result.append(item)
        self._filtered = result
        self.appsChanged.emit()

    @pyqtSlot(str)
    def launchApp(self, command: str) -> None:
        cleaned = re.sub(r"\s+%[fFuUdDnNickvm]", "", command).strip()
        if not cleaned:
            return
        try:
            args = shlex.split(cleaned)
            subprocess.Popen(args, start_new_session=True)
            self.statusMessage.emit(f"Launched: {args[0]}")
        except (OSError, ValueError) as exc:
            self.statusMessage.emit(f"Launch failed: {exc}")

    @pyqtSlot(str)
    def installPacmanPackage(self, pkg_name: str) -> None:
        pkg = pkg_name.strip()
        if not pkg or not re.fullmatch(r"[a-zA-Z0-9@._+-]+", pkg):
            self.statusMessage.emit("Invalid package name.")
            return
        if not shutil.which("pkexec") or not shutil.which("pacman"):
            self.statusMessage.emit("pkexec / pacman not available in current environment.")
            return
        subprocess.Popen(["konsole", "--hold", "-e", "pkexec", "pacman", "-S", "--needed", pkg])
        self.statusMessage.emit(f"Started Polkit-authenticated pacman install for '{pkg}'.")


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Application Manager")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = AppManagerBridge()
    engine.rootContext().setContextProperty("appBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "AppManagerWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

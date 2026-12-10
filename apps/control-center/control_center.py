#!/usr/bin/env python3
"""MorganOS Liquid Glass iOS-style Control Center with floating corner circle trigger."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QColor, QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

CONFIG_PATH = Path.home() / ".config" / "morganos" / "controlcenter.json"
DEFAULT_CONFIG = {
    "corner": "top-right",  # "top-right" | "top-left"
    "tiles": ["wifi", "bluetooth", "nightlight", "darkmode"],
    "showVolume": True,
    "showBrightness": True,
    "performanceMode": "full",
}


def _run_cmd(args: list[str]) -> tuple[bool, str]:
    if not shutil.which(args[0]):
        return False, f"{args[0]} not installed"
    try:
        res = subprocess.run(args, capture_output=True, text=True, timeout=3)
        return res.returncode == 0, (res.stdout or res.stderr).strip()
    except (OSError, subprocess.TimeoutExpired) as exc:
        return False, str(exc)


class SystemBridge(QObject):
    configChanged = pyqtSignal()
    stateChanged = pyqtSignal()

    def __init__(self) -> None:
        super().__init__()
        self._config = self._load_config()
        self._wifi_on = self._query_wifi()
        self._bt_on = self._query_bluetooth()
        self._volume = self._query_volume()
        self._brightness = self._query_brightness()
        self._night_light = False

    def _load_config(self) -> dict:
        if CONFIG_PATH.is_file():
            try:
                data = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
                return {**DEFAULT_CONFIG, **data}
            except (OSError, json.JSONDecodeError):
                pass
        return dict(DEFAULT_CONFIG)

    def _save_config(self) -> None:
        CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
        CONFIG_PATH.write_text(json.dumps(self._config, indent=2), encoding="utf-8")
        self.configChanged.emit()

    def _query_wifi(self) -> bool:
        ok, out = _run_cmd(["nmcli", "radio", "wifi"])
        return out.strip().lower() == "enabled" if ok else True

    def _query_bluetooth(self) -> bool:
        ok, out = _run_cmd(["bluetoothctl", "show"])
        return "Powered: yes" in out if ok else False

    def _query_volume(self) -> float:
        ok, out = _run_cmd(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
        if ok and "Volume:" in out:
            try:
                return max(0.0, min(1.0, float(out.split()[1])))
            except (IndexError, ValueError):
                pass
        return 0.70

    def _query_brightness(self) -> float:
        ok, out = _run_cmd(["brightnessctl", "-m"])
        if ok and "%" in out:
            for part in out.split(","):
                if part.endswith("%"):
                    try:
                        return max(0.1, min(1.0, int(part[:-1]) / 100.0))
                    except ValueError:
                        pass
        return 0.85

    @pyqtProperty(str, notify=configChanged)
    def corner(self) -> str:
        return self._config.get("corner", "top-right")

    @pyqtSlot(str)
    def setCorner(self, corner: str) -> None:
        if corner in ("top-right", "top-left"):
            self._config["corner"] = corner
            self._save_config()

    @pyqtProperty("QStringList", notify=configChanged)
    def enabledTiles(self) -> list[str]:
        return list(self._config.get("tiles", DEFAULT_CONFIG["tiles"]))

    @pyqtSlot(str)
    def toggleTileVisible(self, tile_id: str) -> None:
        tiles = list(self._config.get("tiles", []))
        if tile_id in tiles:
            tiles.remove(tile_id)
        else:
            tiles.append(tile_id)
        self._config["tiles"] = tiles
        self._save_config()

    @pyqtProperty(bool, notify=configChanged)
    def showVolume(self) -> bool:
        return bool(self._config.get("showVolume", True))

    @pyqtSlot(bool)
    def setShowVolume(self, val: bool) -> None:
        self._config["showVolume"] = val
        self._save_config()

    @pyqtProperty(bool, notify=configChanged)
    def showBrightness(self) -> bool:
        return bool(self._config.get("showBrightness", True))

    @pyqtSlot(bool)
    def setShowBrightness(self, val: bool) -> None:
        self._config["showBrightness"] = val
        self._save_config()

    @pyqtProperty(bool, notify=stateChanged)
    def wifiEnabled(self) -> bool:
        return self._wifi_on

    @pyqtSlot()
    def toggleWifi(self) -> None:
        target = "off" if self._wifi_on else "on"
        ok, _ = _run_cmd(["nmcli", "radio", "wifi", target])
        self._wifi_on = not self._wifi_on if ok else not self._wifi_on
        self.stateChanged.emit()

    @pyqtProperty(bool, notify=stateChanged)
    def bluetoothEnabled(self) -> bool:
        return self._bt_on

    @pyqtSlot()
    def toggleBluetooth(self) -> None:
        target = "off" if self._bt_on else "on"
        _run_cmd(["bluetoothctl", "power", target])
        self._bt_on = not self._bt_on
        self.stateChanged.emit()

    @pyqtProperty(bool, notify=stateChanged)
    def nightLightEnabled(self) -> bool:
        return self._night_light

    @pyqtSlot()
    def toggleNightLight(self) -> None:
        self._night_light = not self._night_light
        self.stateChanged.emit()

    @pyqtProperty(float, notify=stateChanged)
    def volumeLevel(self) -> float:
        return self._volume

    @pyqtSlot(float)
    def setVolumeLevel(self, value: float) -> None:
        clamped = max(0.0, min(1.0, value))
        _run_cmd(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{clamped:.2f}"])
        self._volume = clamped
        self.stateChanged.emit()

    @pyqtProperty(float, notify=stateChanged)
    def brightnessLevel(self) -> float:
        return self._brightness

    @pyqtSlot(float)
    def setBrightnessLevel(self, value: float) -> None:
        clamped = max(0.1, min(1.0, value))
        pct = int(round(clamped * 100))
        _run_cmd(["brightnessctl", "set", f"{pct}%"])
        self._brightness = clamped
        self.stateChanged.emit()


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS Control Center")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = SystemBridge()
    engine.rootContext().setContextProperty("systemBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "ControlCenterOverlay.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

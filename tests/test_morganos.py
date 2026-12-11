#!/usr/bin/env python3
"""Unit tests for MorganOS core Python modules (cross-platform, no root required)."""

from __future__ import annotations

import hashlib
import json
import plistlib
import importlib.util
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest import mock

try:
    from PyQt6.QtCore import QObject  # noqa: F401
    from PyQt6.QtGui import QGuiApplication  # noqa: F401
    from PyQt6.QtQml import QQmlApplicationEngine  # noqa: F401
except (ImportError, OSError):
    pyqt6 = types.ModuleType("PyQt6")
    qtcore = types.ModuleType("PyQt6.QtCore")
    qtgui = types.ModuleType("PyQt6.QtGui")
    qtqml = types.ModuleType("PyQt6.QtQml")
    qtcore.QObject = object
    qtcore.QUrl = object
    qtcore.pyqtProperty = lambda *a, **kw: (lambda fn: fn)
    qtcore.pyqtSignal = lambda *a, **kw: None
    qtcore.pyqtSlot = lambda *a, **kw: (lambda fn: fn)
    qtgui.QGuiApplication = object
    qtqml.QQmlApplicationEngine = object
    sys.modules.update({
        "PyQt6": pyqt6,
        "PyQt6.QtCore": qtcore,
        "PyQt6.QtGui": qtgui,
        "PyQt6.QtQml": qtqml,
    })

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "apps" / "files"))
sys.path.insert(0, str(REPO_ROOT / "compat" / "launcher"))
sys.path.insert(0, str(REPO_ROOT / "compat" / "macos"))
sys.path.insert(0, str(REPO_ROOT / "apps" / "updater"))

import inspect_package  # noqa: E402
import app_index  # noqa: E402
import macos_manager  # noqa: E402
import system_update  # noqa: E402


class TestPackageInspector(unittest.TestCase):
    def test_inspect_exe_never_executes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            exe = Path(tmp) / "setup.exe"
            exe.write_bytes(b"MZ-test")
            info = inspect_package.inspect_path(exe)
            self.assertEqual(info["ecosystem"], "Windows")
            self.assertFalse(info["executed"])
            self.assertEqual(info["sizeBytes"], 7)
            self.assertEqual(info["sha256"], hashlib.sha256(b"MZ-test").hexdigest())


class TestUnifiedLauncherIndex(unittest.TestCase):
    def test_compat_registry_and_appimage_scan(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            appimg_dir = tmp_path / "Applications"
            appimg_dir.mkdir()
            (appimg_dir / "Demo.AppImage").write_bytes(b"appimg")

            reg_file = tmp_path / "compat-apps.json"
            reg_file.write_text(
                json.dumps([{
                    "id": "win-notepad",
                    "name": "Notepad",
                    "icon": "wine",
                    "category": "Windows",
                    "environment": "Windows",
                    "source": "Wine/Proton",
                    "command": "wine notepad",
                    "status": "Compatibility",
                }]),
                encoding="utf-8",
            )

            with mock.patch.object(app_index, "APPIMAGE_DIR", appimg_dir), \
                 mock.patch.object(app_index, "COMPAT_REGISTRY", reg_file), \
                 mock.patch.object(app_index, "_scan_desktop_files", return_value=[]), \
                 mock.patch.object(app_index, "_scan_flatpaks", return_value=[]):
                items = app_index.build_index()
                names = [i["name"] for i in items]
                self.assertEqual(names, ["Demo", "Notepad"])


class TestMacOSBundleInspector(unittest.TestCase):
    def test_valid_and_invalid_bundles(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bundle = Path(tmp) / "Sample.app"
            self.assertFalse(macos_manager.inspect_app_bundle(bundle)["valid"])

            (bundle / "Contents" / "MacOS").mkdir(parents=True)
            exe = bundle / "Contents" / "MacOS" / "SampleBin"
            exe.write_bytes(b"macho")
            with (bundle / "Contents" / "Info.plist").open("wb") as fh:
                plistlib.dump({
                    "CFBundleName": "Sample",
                    "CFBundleIdentifier": "org.morganos.sample",
                    "CFBundleShortVersionString": "1.2",
                    "CFBundleExecutable": "SampleBin",
                }, fh)

            info = macos_manager.inspect_app_bundle(bundle)
            self.assertTrue(info["valid"])
            self.assertEqual(info["name"], "Sample")
            self.assertEqual(info["bundleId"], "org.morganos.sample")


class TestSystemUpdateVerification(unittest.TestCase):
    def test_sha256_verification(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            pkg = Path(tmp) / "morganos-update.pkg.tar.zst"
            pkg.write_bytes(b"signed-artifact")
            digest = hashlib.sha256(b"signed-artifact").hexdigest()
            self.assertTrue(system_update.verify_sha256(pkg, digest))
            self.assertFalse(system_update.verify_sha256(pkg, "0" * 64))


if __name__ == "__main__":
    unittest.main()

#!/usr/bin/env python3
"""MorganOS System Update — Signed Git release metadata & verified artifact pipeline."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import urllib.error
import urllib.request
from datetime import datetime
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

CURRENT_VERSION = "0.8.0-dev"
CONFIG_PATH = Path.home() / ".config" / "morganos" / "updater.json"
HISTORY_PATH = Path.home() / ".local" / "share" / "morganos" / "update-history.json"
CACHE_DIR = Path.home() / ".cache" / "morganos" / "updates"
LOG_FILE = Path.home() / ".local" / "share" / "morganos" / "logs" / "updater.log"

DEFAULT_CONFIG = {
    "repo": "ShadoTheDev/MorganOS",
    "requireSignature": True,
    "postponedUntil": "",
}


def _log_event(message: str) -> None:
    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    line = f"[{datetime.now().isoformat(timespec='seconds')}] {message}"
    with LOG_FILE.open("a", encoding="utf-8") as fh:
        fh.write(line + "\n")
    if shutil.which("logger"):
        try:
            subprocess.run(["logger", "-t", "morganos-updater", message], timeout=2)
        except (OSError, subprocess.TimeoutExpired):
            pass


def _load_json(path: Path, default):
    if path.is_file():
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            pass
    return default


def _save_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2), encoding="utf-8")


def verify_sha256(file_path: Path, expected_hex: str) -> bool:
    h = hashlib.sha256()
    with file_path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest().lower() == expected_hex.strip().lower()


class SystemUpdateBridge(QObject):
    changed = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self) -> None:
        super().__init__()
        self._config = {**DEFAULT_CONFIG, **_load_json(CONFIG_PATH, {})}
        self._history: list[dict] = _load_json(HISTORY_PATH, [])
        self._latest_release: dict = {}
        self._update_available = False
        self._verified_artifact: str = ""

    @pyqtProperty(str, constant=True)
    def currentVersion(self) -> str:
        return CURRENT_VERSION

    @pyqtProperty(str, notify=changed)
    def repoSlug(self) -> str:
        return str(self._config.get("repo", DEFAULT_CONFIG["repo"]))

    @pyqtProperty(bool, notify=changed)
    def updateAvailable(self) -> bool:
        return self._update_available

    @pyqtProperty("QVariantMap", notify=changed)
    def latestRelease(self) -> dict:
        return self._latest_release

    @pyqtProperty("QVariantList", notify=changed)
    def updateHistory(self) -> list[dict]:
        return self._history

    @pyqtSlot()
    def checkForUpdates(self) -> None:
        url = f"https://api.github.com/repos/{self.repoSlug}/releases/latest"
        headers = {"Accept": "application/vnd.github+json", "User-Agent": "MorganOS-Updater"}
        token = str(self._config.get("token") or os.environ.get("GITHUB_TOKEN") or "").strip()
        if token:
            headers["Authorization"] = f"Bearer {token}"
        req = urllib.request.Request(url, headers=headers)

        arch_updates_msg = ""
        if shutil.which("pacman"):
            try:
                p_res = subprocess.run(["pacman", "-Qu"], capture_output=True, text=True, timeout=5)
                pkgs = [l for l in p_res.stdout.splitlines() if l.strip()]
                arch_updates_msg = (
                    f"Arch base packages with pending updates: {len(pkgs)}"
                    if pkgs
                    else "Arch base packages: up to date"
                )
            except (OSError, subprocess.TimeoutExpired):
                arch_updates_msg = "Arch base packages: unable to query pacman"

        try:
            with urllib.request.urlopen(req, timeout=8) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            tag = str(data.get("tag_name", ""))
            assets = [
                {"name": a.get("name", ""), "url": a.get("browser_download_url", ""), "size": a.get("size", 0)}
                for a in data.get("assets", [])
            ]
            body = str(data.get("body") or "No release notes provided.")
            self._latest_release = {
                "tag": tag,
                "name": str(data.get("name") or tag),
                "changelog": f"{body}\n\n{arch_updates_msg}".strip(),
                "publishedAt": str(data.get("published_at") or ""),
                "assets": assets,
            }
            self._update_available = bool(tag and tag.lstrip("v") != CURRENT_VERSION)
            _log_event(f"Checked updates for {self.repoSlug}: latest={tag or 'none'}")
            self.statusMessage.emit(
                f"Update available: {tag}" if self._update_available else f"Up to date ({CURRENT_VERSION})."
            )
        except urllib.error.HTTPError as exc:
            msg = (
                f"No published GitHub Releases found yet for {self.repoSlug} (or repo is private without token)."
                if exc.code == 404
                else f"GitHub release check failed (HTTP {exc.code})."
            )
            self._latest_release = {"changelog": f"{msg}\n\n{arch_updates_msg}".strip()}
            self._update_available = False
            self.statusMessage.emit(msg)
            _log_event(f"Update check HTTP error: {exc.code}")
        except (urllib.error.URLError, json.JSONDecodeError, OSError) as exc:
            msg = f"Update check failed: {exc}"
            self._latest_release = {"changelog": f"{msg}\n\n{arch_updates_msg}".strip()}
            self.statusMessage.emit(msg)
            _log_event(f"Update check error: {exc}")
        self.changed.emit()

    @pyqtSlot()
    def downloadAndVerify(self) -> None:
        assets = self._latest_release.get("assets", [])
        pkg_asset = next((a for a in assets if a["name"].endswith(".pkg.tar.zst")), None)
        sig_asset = next((a for a in assets if a["name"].endswith((".sig", ".asc"))), None)
        sha_asset = next((a for a in assets if a["name"].endswith(".sha256")), None)

        if not pkg_asset:
            self.statusMessage.emit("Release has no signed .pkg.tar.zst artifact to deploy safely.")
            return

        if self._config.get("requireSignature", True) and not sig_asset:
            self.statusMessage.emit("Aborted: release artifact is missing a cryptographic signature (.sig/.asc).")
            _log_event("Rejected unsigned release artifact.")
            return

        tag = self._latest_release.get("tag", "latest")
        stage_dir = CACHE_DIR / tag
        stage_dir.mkdir(parents=True, exist_ok=True)
        pkg_path = stage_dir / pkg_asset["name"]

        try:
            urllib.request.urlretrieve(pkg_asset["url"], pkg_path)
            if sha_asset:
                sha_path = stage_dir / sha_asset["name"]
                urllib.request.urlretrieve(sha_asset["url"], sha_path)
                expected_hex = sha_path.read_text(encoding="utf-8").split()[0]
                if not verify_sha256(pkg_path, expected_hex):
                    pkg_path.unlink(missing_ok=True)
                    self.statusMessage.emit("SHA-256 verification FAILED. Update aborted.")
                    _log_event("SHA-256 verification failed.")
                    return

            if sig_asset:
                sig_path = stage_dir / sig_asset["name"]
                urllib.request.urlretrieve(sig_asset["url"], sig_path)
                if not shutil.which("gpg"):
                    self.statusMessage.emit("gpg not available to verify release signature.")
                    return
                res = subprocess.run(["gpg", "--verify", str(sig_path), str(pkg_path)], capture_output=True, text=True)
                if res.returncode != 0:
                    self.statusMessage.emit("GPG signature verification FAILED. Update aborted.")
                    _log_event(f"GPG verify failed: {res.stderr.strip()}")
                    return

            self._verified_artifact = str(pkg_path)
            _log_event(f"Downloaded and verified {pkg_path.name}")
            self.statusMessage.emit(f"Verified {pkg_path.name}. Ready to install.")
        except (OSError, urllib.error.URLError) as exc:
            self.statusMessage.emit(f"Download/verification failed: {exc}")
            _log_event(f"Download error: {exc}")

    @pyqtSlot()
    def applyVerifiedUpdate(self) -> None:
        if not self._verified_artifact or not Path(self._verified_artifact).is_file():
            self.statusMessage.emit("Download and verify an update artifact first.")
            return
        if not shutil.which("pkexec") or not shutil.which("pacman"):
            self.statusMessage.emit("pkexec / pacman not available in current environment.")
            return

        subprocess.Popen(["konsole", "--hold", "-e", "pkexec", "pacman", "-U", self._verified_artifact])
        entry = {
            "version": self._latest_release.get("tag", "unknown"),
            "artifact": Path(self._verified_artifact).name,
            "appliedAt": datetime.now().isoformat(timespec="seconds"),
            "status": "Launched pacman -U",
        }
        self._history.insert(0, entry)
        _save_json(HISTORY_PATH, self._history)
        _log_event(f"Applied verified update {entry['version']}")
        self.changed.emit()
        self.statusMessage.emit(f"Started Polkit-authenticated install for {entry['artifact']}.")

    @pyqtSlot()
    def postponeUpdate(self) -> None:
        self._config["postponedUntil"] = datetime.now().isoformat(timespec="seconds")
        _save_json(CONFIG_PATH, self._config)
        self.statusMessage.emit("Update postponed.")


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("MorganOS System Update")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = SystemUpdateBridge()
    app._bridge = bridge
    engine.rootContext().setContextProperty("updateBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "SystemUpdateWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

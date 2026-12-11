#!/usr/bin/env python3
"""MorganOS System Monitor & Diagnostics — systemd-journald & system health backend."""

from __future__ import annotations

import json
import os
import shutil
import socket
import subprocess
import sys
import threading
from datetime import datetime
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from PyQt6.QtCore import QObject, QUrl, pyqtProperty, pyqtSignal, pyqtSlot
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine

DIAG_CONFIG = Path.home() / ".config" / "morganos" / "diagnostics.json"

PRIORITY_MAP = {
    "0": "CRITICAL",
    "1": "CRITICAL",
    "2": "CRITICAL",
    "3": "ERROR",
    "4": "WARNING",
    "5": "INFO",
    "6": "INFO",
    "7": "DEBUG",
}

SEVERITY_TO_MAX_PRIO = {
    "ALL": "7",
    "DEBUG": "7",
    "INFO": "6",
    "WARNING": "4",
    "ERROR": "3",
    "CRITICAL": "2",
}


class DiagnosticsBridge(QObject):
    logsChanged = pyqtSignal()
    healthChanged = pyqtSignal()
    configChanged = pyqtSignal()
    statusMessage = pyqtSignal(str)

    def __init__(self) -> None:
        super().__init__()
        self._logs: list[dict] = []
        self._health: dict = {}
        self._config = self._load_config()
        self._httpd: ThreadingHTTPServer | None = None
        self._http_thread: threading.Thread | None = None
        self.refreshAll()

    @pyqtProperty(bool, notify=configChanged)
    def reportServerRunning(self) -> bool:
        return self._httpd is not None

    def _load_config(self) -> dict:
        if DIAG_CONFIG.is_file():
            try:
                return json.loads(DIAG_CONFIG.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                pass
        return {"developerMode": False, "retentionDays": 14}

    def _save_config(self) -> None:
        DIAG_CONFIG.parent.mkdir(parents=True, exist_ok=True)
        DIAG_CONFIG.write_text(json.dumps(self._config, indent=2), encoding="utf-8")
        self.configChanged.emit()

    @pyqtProperty(bool, notify=configChanged)
    def developerMode(self) -> bool:
        return bool(self._config.get("developerMode", False))

    @pyqtSlot(bool)
    def setDeveloperMode(self, enabled: bool) -> None:
        self._config["developerMode"] = enabled
        self._save_config()
        self.statusMessage.emit(
            "Developer Mode enabled (verbose diagnostics active)." if enabled else "Developer Mode disabled."
        )

    @pyqtProperty("QVariantList", notify=logsChanged)
    def logs(self) -> list[dict]:
        return self._logs

    @pyqtProperty("QVariantMap", notify=healthChanged)
    def health(self) -> dict:
        return self._health

    @pyqtSlot()
    def refreshAll(self) -> None:
        self.queryLogs("ALL", "ALL", "")
        self.refreshHealth()

    @pyqtSlot(str, str, str)
    def queryLogs(self, severity: str, category: str, search: str) -> None:
        entries: list[dict] = []
        if not shutil.which("journalctl"):
            self._logs = [{
                "time": datetime.now().strftime("%H:%M:%S"),
                "severity": "WARNING",
                "unit": "morganos-diagnostics",
                "message": "journalctl not available in current environment.",
            }]
            self.logsChanged.emit()
            return

        max_prio = SEVERITY_TO_MAX_PRIO.get(severity, "7")
        if not self.developerMode and severity == "ALL":
            max_prio = "6"

        cmd = ["journalctl", "-n", "250", "--no-pager", "-o", "json", "-p", f"0..{max_prio}"]
        if category == "KERNEL":
            cmd.append("-k")
        elif category == "BOOT":
            cmd.append("-b")
        elif category == "KWIN":
            cmd.extend(["_COMM=kwin_wayland", "-u", "plasma-kwin_wayland"])
        elif category == "PACMAN":
            cmd.extend(["SYSLOG_IDENTIFIER=pacman"])

        try:
            res = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
            query = search.strip().lower()
            for line in res.stdout.splitlines():
                if not line.strip():
                    continue
                try:
                    obj = json.loads(line)
                except json.JSONDecodeError:
                    continue
                msg = str(obj.get("MESSAGE", ""))
                unit = str(obj.get("_SYSTEMD_UNIT") or obj.get("SYSLOG_IDENTIFIER") or obj.get("_COMM") or "system")
                sev = PRIORITY_MAP.get(str(obj.get("PRIORITY", "6")), "INFO")
                if severity not in ("ALL", "") and sev != severity:
                    continue
                if query and query not in msg.lower() and query not in unit.lower():
                    continue
                ts_us = int(obj.get("__REALTIME_TIMESTAMP", 0))
                ts_str = datetime.fromtimestamp(ts_us / 1_000_000).strftime("%Y-%m-%d %H:%M:%S") if ts_us else ""
                entries.append({
                    "time": ts_str,
                    "severity": sev,
                    "unit": unit,
                    "message": msg,
                })
        except (OSError, subprocess.TimeoutExpired) as exc:
            entries.append({
                "time": datetime.now().strftime("%H:%M:%S"),
                "severity": "ERROR",
                "unit": "morganos-diagnostics",
                "message": f"Failed to query journald: {exc}",
            })

        entries.reverse()
        self._logs = entries
        self.logsChanged.emit()

    @pyqtSlot()
    def refreshHealth(self) -> None:
        mem_used_pct = 0
        uptime_str = "unknown"
        failed_units = 0

        try:
            meminfo = Path("/proc/meminfo").read_text(encoding="utf-8")
            vals = {}
            for line in meminfo.splitlines():
                parts = line.split()
                if len(parts) >= 2:
                    vals[parts[0].rstrip(":")] = int(parts[1])
            total = vals.get("MemTotal", 0)
            avail = vals.get("MemAvailable", 0)
            if total > 0:
                mem_used_pct = int(round(((total - avail) / total) * 100))
        except OSError:
            pass

        try:
            secs = int(float(Path("/proc/uptime").read_text(encoding="utf-8").split()[0]))
            mins, _ = divmod(secs, 60)
            hrs, mins = divmod(mins, 60)
            uptime_str = f"{hrs}h {mins}m"
        except (OSError, ValueError):
            pass

        if shutil.which("systemctl"):
            try:
                res = subprocess.run(["systemctl", "--failed", "--no-legend", "--plain"], capture_output=True, text=True, timeout=3)
                failed_units = len([l for l in res.stdout.splitlines() if l.strip()])
            except (OSError, subprocess.TimeoutExpired):
                pass

        disk_pct = 0
        try:
            usage = shutil.disk_usage("/")
            if usage.total > 0:
                disk_pct = int(round((usage.used / usage.total) * 100))
        except OSError:
            pass

        self._health = {
            "memoryPct": mem_used_pct,
            "diskPct": disk_pct,
            "uptime": uptime_str,
            "failedUnits": failed_units,
        }
        self.healthChanged.emit()

    @pyqtSlot(str)
    def exportLogs(self, fmt: str) -> None:
        ext = "log" if fmt == "log" else "txt"
        out_dir = Path.home() / "Documents"
        out_dir.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        out_file = out_dir / f"morganos-diagnostics-{stamp}.{ext}"
        lines = [
            f"[{e['time']}] [{e['severity']}] {e['unit']}: {e['message']}"
            for e in self._logs
        ]
        out_file.write_text("\n".join(lines) + "\n", encoding="utf-8")
        self.statusMessage.emit(f"Exported {len(lines)} log entries to {out_file}")

    @pyqtSlot()
    def copySummary(self) -> None:
        summary = [
            f"MorganOS Diagnostics Summary ({datetime.now().isoformat(timespec='seconds')})",
            f"Uptime: {self._health.get('uptime', 'n/a')} | RAM: {self._health.get('memoryPct', 0)}% | Disk: {self._health.get('diskPct', 0)}% | Failed Units: {self._health.get('failedUnits', 0)}",
            f"Developer Mode: {self.developerMode}",
            "--- Recent Entries ---",
        ]
        for entry in self._logs[:25]:
            summary.append(f"[{entry['time']}] [{entry['severity']}] {entry['unit']}: {entry['message']}")
        QGuiApplication.clipboard().setText("\n".join(summary))
        self.statusMessage.emit("Diagnostic summary copied to clipboard.")

    @pyqtSlot()
    def generateBugReport(self) -> None:
        desktop_dir = Path.home() / "Desktop"
        desktop_dir.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        report_file = desktop_dir / f"morganos-report-{stamp}.txt"

        sections: list[str] = [
            f"=== MorganOS Bug Report ({datetime.now().isoformat(timespec='seconds')}) ===",
            f"Health: {json.dumps(self._health)}",
            "",
        ]

        commands = [
            ("Failed Systemd Units", ["systemctl", "--failed", "--no-pager"]),
            ("Boot Warnings & Errors (journalctl -b -p warning..emerg)", ["journalctl", "-b", "-p", "warning..emerg", "-n", "120", "--no-pager"]),
            ("User Plasma / KWin Logs", ["journalctl", "--user", "-b", "-n", "100", "--no-pager"]),
        ]
        for title, cmd in commands:
            sections.append(f"--- {title} ---")
            if shutil.which(cmd[0]):
                try:
                    res = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
                    sections.append((res.stdout or res.stderr).strip() or "(none)")
                except (OSError, subprocess.TimeoutExpired) as exc:
                    sections.append(f"Error running {cmd[0]}: {exc}")
            else:
                sections.append(f"({cmd[0]} not available)")
            sections.append("")

        morgan_logs = Path.home() / ".local" / "share" / "morganos" / "logs"
        if morgan_logs.is_dir():
            sections.append("--- MorganOS App Logs ---")
            for lf in sorted(morgan_logs.glob("*.log"))[-5:]:
                sections.append(f"[{lf.name}]")
                try:
                    sections.append("\n".join(lf.read_text(encoding="utf-8", errors="replace").splitlines()[-40:]))
                except OSError:
                    pass
            sections.append("")

        content = "\n".join(sections)
        report_file.write_text(content, encoding="utf-8")
        QGuiApplication.clipboard().setText(content[:12000])
        self.statusMessage.emit(f"Saved bug report to {report_file} (and copied to clipboard).")

    @pyqtSlot()
    def toggleReportServer(self) -> None:
        if self._httpd is not None:
            self._httpd.shutdown()
            self._httpd.server_close()
            self._httpd = None
            self._http_thread = None
            self.configChanged.emit()
            self.statusMessage.emit("Stopped Bug Report HTTP server.")
            return

        self.generateBugReport()
        desktop_dir = Path.home() / "Desktop"
        handler = partial(SimpleHTTPRequestHandler, directory=str(desktop_dir))
        try:
            self._httpd = ThreadingHTTPServer(("0.0.0.0", 8000), handler)
        except OSError as exc:
            self._httpd = None
            self.statusMessage.emit(f"Failed to start port 8000 server: {exc}")
            return

        self._http_thread = threading.Thread(target=self._httpd.serve_forever, daemon=True)
        self._http_thread.start()
        self.configChanged.emit()

        local_ip = "127.0.0.1"
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
                s.connect(("1.1.1.1", 80))
                local_ip = s.getsockname()[0]
        except OSError:
            pass
        self.statusMessage.emit(
            f"Serving ~/Desktop at http://127.0.0.1:8000 (NAT) or http://{local_ip}:8000"
        )


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("System Monitor & Diagnostics")

    engine = QQmlApplicationEngine()
    qml_import = os.environ.get("MORGANOS_QML_PATH", "/usr/lib/qt6/qml")
    if Path(qml_import).exists():
        engine.addImportPath(qml_import)
    local_theme = Path(__file__).resolve().parents[2] / "desktop" / "theme"
    if local_theme.exists():
        engine.addImportPath(str(local_theme))

    bridge = DiagnosticsBridge()
    app._bridge = bridge
    engine.rootContext().setContextProperty("diagBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "DiagnosticsWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())

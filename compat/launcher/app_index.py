#!/usr/bin/env python3
"""Unified Application Index across Linux, Windows, Android, and macOS ecosystems."""

from __future__ import annotations

import configparser
import json
import shutil
import subprocess
from pathlib import Path

COMPAT_REGISTRY = Path.home() / ".local" / "share" / "morganos" / "compat-apps.json"
APPIMAGE_DIR = Path.home() / "Applications"


def _scan_desktop_files() -> list[dict]:
    apps: list[dict] = []
    seen_ids: set[str] = set()
    search_dirs = [
        Path.home() / ".local" / "share" / "applications",
        Path("/usr/share/applications"),
    ]
    for directory in search_dirs:
        if not directory.is_dir():
            continue
        for desktop_file in sorted(directory.glob("*.desktop")):
            if desktop_file.name in seen_ids:
                continue
            cp = configparser.ConfigParser(interpolation=None)
            try:
                cp.read(desktop_file, encoding="utf-8")
            except (configparser.Error, OSError):
                continue
            if not cp.has_section("Desktop Entry"):
                continue
            entry = cp["Desktop Entry"]
            if entry.get("NoDisplay", "false").lower() == "true":
                continue
            if entry.get("Type", "Application") != "Application":
                continue
            name = entry.get("Name", "").strip()
            exec_cmd = entry.get("Exec", "").strip()
            if not name or not exec_cmd:
                continue
            seen_ids.add(desktop_file.name)
            cats = [c for c in entry.get("Categories", "Utility").split(";") if c]
            apps.append({
                "id": desktop_file.stem,
                "name": name,
                "icon": entry.get("Icon", "application-x-executable"),
                "category": cats[0] if cats else "Utility",
                "environment": "Linux",
                "source": "Pacman / Desktop",
                "command": exec_cmd,
                "status": "Native",
            })
    return apps


def _scan_flatpaks() -> list[dict]:
    if not shutil.which("flatpak"):
        return []
    try:
        res = subprocess.run(
            ["flatpak", "list", "--app", "--columns=application,name"],
            capture_output=True,
            text=True,
            timeout=3,
        )
        if res.returncode != 0:
            return []
        apps: list[dict] = []
        for line in res.stdout.splitlines():
            parts = line.split("\t")
            if len(parts) >= 2:
                app_id, name = parts[0].strip(), parts[1].strip()
                apps.append({
                    "id": app_id,
                    "name": name,
                    "icon": app_id,
                    "category": "Flatpak",
                    "environment": "Linux",
                    "source": "Flatpak",
                    "command": f"flatpak run {app_id}",
                    "status": "Native",
                })
        return apps
    except (OSError, subprocess.TimeoutExpired):
        return []


def _scan_appimages() -> list[dict]:
    if not APPIMAGE_DIR.is_dir():
        return []
    apps: list[dict] = []
    for img in sorted(APPIMAGE_DIR.glob("*.AppImage")):
        apps.append({
            "id": img.stem,
            "name": img.stem,
            "icon": "application-x-executable",
            "category": "AppImage",
            "environment": "Linux",
            "source": "AppImage",
            "command": str(img),
            "status": "Native",
        })
    return apps


def _load_compat_registry() -> list[dict]:
    if not COMPAT_REGISTRY.is_file():
        return []
    try:
        data = json.loads(COMPAT_REGISTRY.read_text(encoding="utf-8"))
        return data if isinstance(data, list) else []
    except (OSError, json.JSONDecodeError):
        return []


def build_index() -> list[dict]:
    items = _scan_desktop_files() + _scan_flatpaks() + _scan_appimages() + _load_compat_registry()
    items.sort(key=lambda item: item.get("name", "").lower())
    return items


if __name__ == "__main__":
    print(json.dumps(build_index(), indent=2))

#!/usr/bin/env python3
"""Inspect installer/package metadata without executing untrusted binaries."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ECOSYSTEM_MAP = {
    ".exe": ("Windows", "Windows Compatibility Manager (Wine / Proton — Phase 5)"),
    ".msi": ("Windows", "Windows Compatibility Manager (Wine MSI — Phase 5)"),
    ".apk": ("Android", "Android Compatibility Manager (Waydroid — Phase 6)"),
    ".deb": ("Linux (.deb)", "Linux Package Import Workflow (Phase 4)"),
    ".rpm": ("Linux (.rpm)", "Linux Package Import Workflow (Phase 4)"),
    ".appimage": ("Linux (AppImage)", "Linux AppImage Launcher (Phase 4)"),
    ".dmg": ("macOS (Experimental)", "macOS Compatibility Manager (Darling — Phase 7, disabled by default)"),
    ".app": ("macOS (Experimental)", "macOS Compatibility Manager (Darling — Phase 7, disabled by default)"),
}


def inspect_path(target: Path) -> dict:
    ext = target.suffix.lower()
    ecosystem, handler = ECOSYSTEM_MAP.get(ext, ("Unknown", "No MorganOS compatibility handler registered"))
    sha256 = None
    size_bytes = 0

    if target.is_file():
        size_bytes = target.stat().st_size
        h = hashlib.sha256()
        with target.open("rb") as fh:
            for chunk in iter(lambda: fh.read(65536), b""):
                h.update(chunk)
        sha256 = h.hexdigest()

    return {
        "name": target.name,
        "path": str(target),
        "extension": ext,
        "ecosystem": ecosystem,
        "handler": handler,
        "sizeBytes": size_bytes,
        "sha256": sha256,
        "executed": False,
    }


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: inspect_package.py <file>", file=sys.stderr)
        return 1
    target = Path(sys.argv[1])
    if not target.exists():
        print(f"Error: File not found: {target}", file=sys.stderr)
        return 1
    print(json.dumps(inspect_path(target), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

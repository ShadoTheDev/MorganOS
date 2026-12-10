#!/usr/bin/env python3
"""Static validator for the MorganOS Phase 1 Archiso profile."""

from __future__ import annotations

import sys
from pathlib import Path

REQUIRED_FILES = [
    "archiso/profiledef.sh",
    "archiso/pacman.conf",
    "archiso/packages.x86_64",
    "archiso/efiboot/loader/loader.conf",
    "archiso/efiboot/loader/entries/01-morganos-x86_64-linux.conf",
    "archiso/syslinux/syslinux.cfg",
    "archiso/airootfs/etc/mkinitcpio.conf.d/archiso.conf",
    "archiso/airootfs/etc/hostname",
    "archiso/airootfs/etc/locale.conf",
    "archiso/airootfs/etc/locale.gen",
    "archiso/airootfs/etc/vconsole.conf",
    "archiso/airootfs/etc/os-release",
    "archiso/airootfs/etc/passwd",
    "archiso/airootfs/etc/group",
    "archiso/airootfs/etc/shadow",
    "archiso/airootfs/etc/gshadow",
    "archiso/airootfs/etc/sudoers.d/wheel",
    "archiso/airootfs/etc/sddm.conf.d/10-morganos.conf",
    "archiso/airootfs/etc/systemd/journald.conf.d/10-morganos.conf",
    "archiso/airootfs/etc/systemd/system-preset/10-morganos.preset",
]

REQUIRED_DOCS = [
    "README.md",
    "ROADMAP.md",
    "ARCHITECTURE.md",
    "CHANGELOG.md",
    "CONTRIBUTING.md",
    "INSTALLATION.md",
    "DEVELOPMENT.md",
    "COMPATIBILITY.md",
    "THIRD-PARTY-LICENSES.md",
]


def validate_packages(packages_file: Path) -> list[str]:
    errors: list[str] = []
    seen: set[str] = set()
    for lineno, raw_line in enumerate(packages_file.read_text(encoding="utf-8").splitlines(), start=1):
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        if " " in line or "\t" in line:
            errors.append(f"packages.x86_64:{lineno}: unexpected whitespace in package name '{line}'")
        if line in seen:
            errors.append(f"packages.x86_64:{lineno}: duplicate package '{line}'")
        seen.add(line)
    if len(seen) == 0:
        errors.append("packages.x86_64: package list is empty")
    return errors


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    errors: list[str] = []

    for rel_path in REQUIRED_FILES + REQUIRED_DOCS:
        if not (repo_root / rel_path).is_file():
            errors.append(f"Missing required file: {rel_path}")

    packages_file = repo_root / "archiso/packages.x86_64"
    if packages_file.is_file():
        errors.extend(validate_packages(packages_file))

    if errors:
        print("MorganOS profile validation FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    pkg_count = sum(
        1
        for line in packages_file.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.strip().startswith("#")
    )
    print(f"MorganOS profile validation PASSED ({len(REQUIRED_FILES)} profile files, {len(REQUIRED_DOCS)} docs, {pkg_count} packages).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

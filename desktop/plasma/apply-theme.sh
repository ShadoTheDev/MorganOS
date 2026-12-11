#!/usr/bin/env bash
set -euo pipefail

MARKER="${HOME}/.config/morganos/.theme-applied"
if [[ -f "${MARKER}" ]]; then
    exit 0
fi

mkdir -p "$(dirname "${MARKER}")"
if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
    plasma-apply-lookandfeel -a org.morganos.liquidglass || true
fi
touch "${MARKER}"

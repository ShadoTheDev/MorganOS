#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_DIR="${REPO_ROOT}/archiso"
WORK_DIR="${REPO_ROOT}/work"
OUT_DIR="${REPO_ROOT}/out"

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "Error: mkarchiso requires an Arch Linux host." >&2
    exit 1
fi

if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "Error: mkarchiso not found. Install 'archiso' first: sudo pacman -S archiso" >&2
    exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
    echo "Error: build-iso.sh must be run as root (sudo ./scripts/build-iso.sh)." >&2
    exit 1
fi

mkdir -p "${WORK_DIR}" "${OUT_DIR}"

echo "[MorganOS] Validating profile before build..."
python3 "${SCRIPT_DIR}/validate-profile.py"

echo "[MorganOS] Building ISO from ${PROFILE_DIR}..."
mkarchiso -v -w "${WORK_DIR}" -o "${OUT_DIR}" "${PROFILE_DIR}"

echo "[MorganOS] Build complete. Output files in ${OUT_DIR}:"
ls -lh "${OUT_DIR}"/*.iso

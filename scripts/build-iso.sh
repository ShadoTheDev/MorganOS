#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_DIR="${REPO_ROOT}/archiso"
WORK_DIR="${REPO_ROOT}/work"
OUT_DIR="${REPO_ROOT}/out"
AIROOTFS="${PROFILE_DIR}/airootfs"

CLEAN_WORK=1
if [[ "${1:-}" == "--no-clean" ]]; then
    CLEAN_WORK=0
fi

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

if [[ "${CLEAN_WORK}" -eq 1 && -d "${WORK_DIR}" ]]; then
    echo "[MorganOS] Cleaning previous work directory (${WORK_DIR})..."
    rm -rf "${WORK_DIR}"
fi

mkdir -p "${WORK_DIR}" "${OUT_DIR}"

echo "[MorganOS] Staging desktop Liquid Glass components into airootfs..."
install -d \
    "${AIROOTFS}/usr/lib/qt6/qml/MorganOS/LiquidGlass" \
    "${AIROOTFS}/usr/share/morganos/shell" \
    "${AIROOTFS}/usr/share/applications" \
    "${AIROOTFS}/usr/share/sddm/themes/morganos-glass" \
    "${AIROOTFS}/home/morgan/Desktop"

install -m 644 "${REPO_ROOT}/desktop/theme/MorganOS/LiquidGlass/"* \
    "${AIROOTFS}/usr/lib/qt6/qml/MorganOS/LiquidGlass/"
install -m 644 "${REPO_ROOT}/desktop/shell/"*.qml \
    "${AIROOTFS}/usr/share/morganos/shell/"
install -m 644 "${REPO_ROOT}/desktop/shell/morganos-shell-preview.desktop" \
    "${AIROOTFS}/usr/share/applications/"
install -m 755 "${REPO_ROOT}/desktop/shell/morganos-shell-preview.desktop" \
    "${AIROOTFS}/home/morgan/Desktop/"
install -m 644 "${REPO_ROOT}/desktop/sddm/morganos-glass/"* \
    "${AIROOTFS}/usr/share/sddm/themes/morganos-glass/"

echo "[MorganOS] Validating profile before build..."
python3 "${SCRIPT_DIR}/validate-profile.py"

echo "[MorganOS] Building ISO from ${PROFILE_DIR}..."
mkarchiso -v -w "${WORK_DIR}" -o "${OUT_DIR}" "${PROFILE_DIR}"

echo "[MorganOS] Build complete. Output files in ${OUT_DIR}:"
ls -lh "${OUT_DIR}"/*.iso

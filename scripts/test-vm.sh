#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${REPO_ROOT}/out"

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "Error: qemu-system-x86_64 not found. Install 'qemu-full' and 'edk2-ovmf'." >&2
    exit 1
fi

ISO_PATH="${1:-}"
if [[ -z "${ISO_PATH}" ]]; then
    ISO_PATH="$(find "${OUT_DIR}" -maxdepth 1 -name '*.iso' -print | sort | tail -n 1 || true)"
fi

if [[ -z "${ISO_PATH}" || ! -f "${ISO_PATH}" ]]; then
    echo "Error: No ISO found in ${OUT_DIR}. Run 'sudo ./scripts/build-iso.sh' first or pass an ISO path." >&2
    exit 1
fi

OVMF_CODE="/usr/share/edk2/x64/OVMF_CODE.4m.fd"
QEMU_ARGS=(
    -enable-kvm
    -cpu host
    -m 4096
    -smp 4
    -vga virtio
    -display gtk,gl=on
    -device virtio-net-pci,netdev=net0
    -netdev user,id=net0
    -cdrom "${ISO_PATH}"
    -boot d
)

if [[ -f "${OVMF_CODE}" ]]; then
    QEMU_ARGS+=(-drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}")
fi

echo "[MorganOS] Booting ${ISO_PATH} in QEMU..."
exec qemu-system-x86_64 "${QEMU_ARGS[@]}"

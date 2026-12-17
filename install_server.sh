#!/bin/bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
    SUDO="sudo"
else
    SUDO=""
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_V3="${SCRIPT_DIR}/dae-linux-x86_64_v3_avx2"
BIN_V2="${SCRIPT_DIR}/dae-linux-x86_64_v2_sse"

echo "Select the dae binary to install:"
echo "  1) v3_avx2  - requires AVX2 (newer x86_64 CPUs)"
echo "  2) v2_sse   - requires SSE4.2/POPCNT (older x86_64 CPUs, e.g. Intel Celeron J1900)"
read -rp "Enter 1 or 2 [default: 1]: " choice
case "${choice:-1}" in
    1)
        BIN_SRC="${BIN_V3}"
        CPU_FLAG="avx2"
        CPU_NAME="AVX2 (x86-64-v3)"
        ;;
    2)
        BIN_SRC="${BIN_V2}"
        CPU_FLAG="sse4_2"
        CPU_NAME="SSE4.2/POPCNT (x86-64-v2)"
        ;;
    *)
        echo "Error: invalid choice: ${choice}" >&2
        exit 1
        ;;
esac

if [[ ! -f "${BIN_SRC}" ]]; then
    echo "Error: binary not found: ${BIN_SRC}" >&2
    exit 1
fi

if [[ "$(uname -m)" == "x86_64" && -r /proc/cpuinfo ]] && ! grep -qw "${CPU_FLAG}" /proc/cpuinfo; then
    echo "Warning: this CPU does not report ${CPU_FLAG} support; $(basename "${BIN_SRC}") requires ${CPU_NAME} and may fail to start." >&2
fi

${SUDO} mkdir -p /etc/dae
${SUDO} install -m 644 "${SCRIPT_DIR}/config.dae" /etc/dae/config.dae
${SUDO} install -m 755 "${BIN_SRC}" /usr/bin/dae
${SUDO} install -m 644 "${SCRIPT_DIR}/dae.service" /etc/systemd/system/dae.service
${SUDO} install -m 644 "${SCRIPT_DIR}"/geo*.dat /etc/dae/
${SUDO} chmod 600 /etc/dae/config.dae

${SUDO} systemctl daemon-reload
${SUDO} systemctl enable dae
${SUDO} systemctl restart dae
${SUDO} systemctl status dae --no-pager

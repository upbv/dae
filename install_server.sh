#!/bin/bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
    SUDO="sudo"
else
    SUDO=""
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_SRC="${SCRIPT_DIR}/dae-linux-x86_64_v3_avx2"

if [[ ! -f "${BIN_SRC}" ]]; then
    echo "Error: binary not found: ${BIN_SRC}" >&2
    exit 1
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

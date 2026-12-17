#!/bin/bash
set -e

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

read -p "Input your proxy node name: " proxy_name
read -p "Input your proxy rul: " proxy_url
sudo mkdir -p /etc/dae
sudo cp "${SCRIPT_DIR}/config.dae" /etc/dae/ && sudo cp "${BIN_SRC}" /usr/bin/dae && sudo cp "${SCRIPT_DIR}/dae.service" /etc/systemd/system/ && sudo cp "${SCRIPT_DIR}"/geo* /etc/dae/
sudo sed -i "160 s/usa/${proxy_name}/" /etc/dae/config.dae
sudo sed -i "160 s|vless://|${proxy_url}|" /etc/dae/config.dae
sudo chmod 600 /etc/dae/config.dae
sudo systemctl daemon-reload
sudo systemctl enable --now dae
sudo systemctl status dae

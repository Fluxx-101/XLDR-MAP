
#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v pkg >/dev/null 2>&1; then
    echo "This installer is for Termux only." >&2
    exit 1
fi

echo "=================================="
echo "       XLDR-MAP TERMUX"
echo "=================================="

echo "[1/3] Updating packages..."

pkg update -y
pkg upgrade -y

echo "[2/3] Installing dependencies..."

pkg install -y \
    bash \
    coreutils \
    curl \
    jq \
    python \
    openssh \
    nmap \
    whois \
    dnsutils \
    iproute2 \
    net-tools

echo "[3/3] Installing xldr-map..."

exec bash "$SCRIPT_DIR/install-xldr-map.sh"

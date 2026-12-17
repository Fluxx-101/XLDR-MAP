
#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This installer requires Kali Linux or another APT system." >&2
    exit 1
fi

if [[ "$(id -u)" -eq 0 ]]; then
    SUDO=()
else
    command -v sudo >/dev/null 2>&1 || {
        echo "Install sudo or run as root." >&2
        exit 1
    }

    SUDO=(sudo)
fi

echo "=================================="
echo "         XLDR-MAP KALI"
echo "=================================="

echo "[1/3] Updating Kali..."

"${SUDO[@]}" apt-get update

echo "[2/3] Installing dependencies..."

"${SUDO[@]}" apt-get install -y \
    bash \
    coreutils \
    curl \
    jq \
    python3 \
    python3-pip \
    openssh-client \
    nmap \
    whois \
    dnsutils \
    iproute2 \
    pipx \
    hydra \
    hashcat

echo "[3/3] Installing xldr-map..."

exec bash "$SCRIPT_DIR/install-xldr-map.sh"

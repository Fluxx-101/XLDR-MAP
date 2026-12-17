
#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$(id -u)" -eq 0 ]]; then
    SUDO=()
else
    command -v sudo >/dev/null 2>&1 || {
        echo "Install sudo or run this installer as root." >&2
        exit 1
    }

    SUDO=(sudo)
fi

echo "=================================="
echo "        XLDR-MAP LINUX"
echo "=================================="

if command -v apt-get >/dev/null 2>&1; then

    echo "Detected APT package manager."

    "${SUDO[@]}" apt-get update

    "${SUDO[@]}" apt-get install -y \
        bash \
        coreutils \
        curl \
        jq \
        python3 \
        openssh-client \
        nmap \
        whois \
        dnsutils \
        iproute2 \
        pipx

elif command -v dnf >/dev/null 2>&1; then

    echo "Detected DNF package manager."

    "${SUDO[@]}" dnf install -y \
        bash \
        coreutils \
        curl \
        jq \
        python3 \
        openssh-clients \
        nmap \
        whois \
        bind-utils \
        iproute \
        pipx

elif command -v pacman >/dev/null 2>&1; then

    echo "Detected Pacman package manager."

    "${SUDO[@]}" pacman -Sy --needed --noconfirm \
        bash \
        coreutils \
        curl \
        jq \
        python \
        openssh \
        nmap \
        whois \
        bind \
        iproute2 \
        python-pipx

else

    echo "Unsupported package manager."
    echo "Install the required dependencies manually."
    exit 1

fi

echo "Installing xldr-map..."

exec bash "$SCRIPT_DIR/install-xldr-map.sh"

#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$(id -u)" -eq 0 ]]; then SUDO=(); else
  command -v sudo >/dev/null 2>&1 || { echo "Please install sudo or run as root." >&2; exit 1; }
  SUDO=(sudo)
fi

if command -v apt-get >/dev/null 2>&1; then
  "${SUDO[@]}" apt-get update
  "${SUDO[@]}" apt-get install -y bash coreutils curl jq python3 openssh-client nmap whois dnsutils iproute2 pipx
elif command -v dnf >/dev/null 2>&1; then
  "${SUDO[@]}" dnf install -y bash coreutils curl jq python3 openssh-clients nmap whois bind-utils iproute pipx
elif command -v pacman >/dev/null 2>&1; then
  "${SUDO[@]}" pacman -Sy --needed --noconfirm bash coreutils curl jq python openssh nmap whois bind iproute2 python-pipx
else
  echo "Unsupported package manager. Install Bash, curl, jq, Python 3, OpenSSH client, Nmap, whois, DNS tools, and iproute2 manually." >&2
  exit 1
fi

exec bash "$SCRIPT_DIR/install-xldr-map.sh"

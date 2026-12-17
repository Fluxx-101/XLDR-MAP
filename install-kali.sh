#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v apt-get >/dev/null 2>&1; then
  echo "APT was not found. This installer expects Kali Linux or another APT-based system." >&2
  exit 1
fi

if [[ "$(id -u)" -eq 0 ]]; then SUDO=(); else
  command -v sudo >/dev/null 2>&1 || { echo "Please install sudo or run as root." >&2; exit 1; }
  SUDO=(sudo)
fi

"${SUDO[@]}" apt-get update
"${SUDO[@]}" apt-get install -y bash coreutils curl jq python3 openssh-client nmap whois dnsutils iproute2 pipx hydra hashcat

exec bash "$SCRIPT_DIR/install-xldr-map.sh"

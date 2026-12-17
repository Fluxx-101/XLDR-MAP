#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v pkg >/dev/null 2>&1; then
  echo "This installer is for Termux. Use install-linux.sh, install-kali.sh, or install-ubuntu.sh elsewhere." >&2
  exit 1
fi

pkg update -y
pkg install -y bash coreutils curl jq python openssh nmap whois dnsutils iproute2

exec bash "$SCRIPT_DIR/install-xldr-map.sh"


#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/xldr-map"

if [[ ! -f "$SOURCE" ]]; then
    echo "Error: xldr-map was not found beside this installer." >&2
    echo "Keep xldr-map and install-xldr-map.sh in the same folder." >&2
    exit 1
fi

bash -n "$SOURCE"

if [[ -n "${XLDR_MAP_INSTALL_DIR:-}" ]]; then
    DEST_DIR="$XLDR_MAP_INSTALL_DIR"
elif [[ "${PREFIX:-}" == *"/com.termux/files/usr" ]]; then
    DEST_DIR="$PREFIX/bin"
elif [[ "$(id -u)" -eq 0 ]]; then
    DEST_DIR="/usr/local/bin"
else
    DEST_DIR="$HOME/.local/bin"
fi

mkdir -p "$DEST_DIR"

install -m 755 "$SOURCE" "$DEST_DIR/xldr-map"

EXPECTED="$(bash "$SOURCE" --version)"
ACTUAL="$("$DEST_DIR/xldr-map" --version)"

if [[ "$EXPECTED" != "$ACTUAL" ]]; then
    echo "Installation verification failed." >&2
    echo "Expected: $EXPECTED" >&2
    echo "Found: $ACTUAL" >&2
    exit 1
fi

echo
echo "$ACTUAL"
echo "Installed to: $DEST_DIR/xldr-map"

echo
echo "Try:"
echo "  xldr-map --help"
echo "  xldr-map -u myusername -e me@example.com --os"

case ":$PATH:" in
    *":$DEST_DIR:"*)
        ;;
    *)
        echo
        echo "Add this to ~/.bashrc:"
        echo "export PATH=\"$DEST_DIR:\$PATH\""
        echo
        echo "Then run:"
        echo "source ~/.bashrc"
        ;;
esac

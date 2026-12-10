#!/bin/bash
#
# bambu-switch installer (macOS)
#
#   Latest release:     curl -fsSL https://github.com/hulryung/bambu-studio-switch/releases/latest/download/install.sh | bash
#   Specific version:   curl -fsSL https://github.com/hulryung/bambu-studio-switch/releases/latest/download/install.sh | BAMBU_SWITCH_VERSION=1.0.0 bash
#   From a clone:       ./install.sh            (installs the bambu-switch next to this script)
#
# Environment:
#   BIN_DIR                 install directory (default: ~/.local/bin)
#   BAMBU_SWITCH_VERSION    release to install, e.g. 1.0.0 (default: latest)
#
set -euo pipefail

REPO="hulryung/bambu-studio-switch"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DEST="$BIN_DIR/bambu-switch"
VERSION="${BAMBU_SWITCH_VERSION:-latest}"

[[ "$(uname)" == "Darwin" ]] || { echo "bambu-switch is macOS only." >&2; exit 1; }

mkdir -p "$BIN_DIR"

# Run from a clone: install the local copy. Piped from curl: BASH_SOURCE is not a file, download a release.
src_file="${BASH_SOURCE[0]:-}"
if [[ -n "$src_file" && -f "$src_file" && -f "$(dirname "$src_file")/bambu-switch" ]]; then
    install -m 755 "$(dirname "$src_file")/bambu-switch" "$DEST"
else
    if [[ "$VERSION" == "latest" ]]; then
        base="https://github.com/$REPO/releases/latest/download"
    else
        base="https://github.com/$REPO/releases/download/v${VERSION#v}"
    fi
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    echo "Downloading bambu-switch ($VERSION)..."
    curl -fsSL "$base/bambu-switch" -o "$tmp/bambu-switch"
    curl -fsSL "$base/bambu-switch.sha256" -o "$tmp/bambu-switch.sha256"
    (cd "$tmp" && shasum -a 256 -c bambu-switch.sha256 >/dev/null) \
        || { echo "Checksum mismatch, not installing." >&2; exit 1; }
    install -m 755 "$tmp/bambu-switch" "$DEST"
fi
echo "Installed: $DEST ($("$DEST" version))"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo
        echo "Note: $BIN_DIR is not on your PATH. Add this line to ~/.zshrc:"
        echo "    export PATH=\"$BIN_DIR:\$PATH\""
        ;;
esac

# Launcher apps call the script by absolute path; refresh them if any exist.
if ls "$HOME/Applications/Bambu Studio - "*.app >/dev/null 2>&1; then
    "$DEST" app >/dev/null && echo "Updated launcher apps in ~/Applications."
fi

cat <<'EOF'

First time:
  bambu-switch init work      # the account logged in now becomes the 'work' profile
  bambu-switch add home       # add a 'home' profile
  bambu-switch home           # switch, then log in with the home account once
  bambu-switch app            # create launcher apps in ~/Applications
EOF

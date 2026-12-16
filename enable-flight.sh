#!/usr/bin/env bash
# Install a private copy so future theme updates cannot replace running code.
set -euo pipefail
cd "$(dirname "$0")"
dst="$HOME/.local/share/nismerf-scarlet-raven"
launcher="$HOME/.local/bin/omarchy-launch-screensaver"
for tool in quickshell timeout omarchy-shell; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done
test -x /usr/share/omarchy/bin/omarchy-launch-screensaver || { echo "Missing stock Omarchy launcher" >&2; exit 1; }
for item in "$launcher" "$dst"; do
    if [[ -e "$item" || -L "$item" ]]; then
        echo "Already present, left unchanged: $item" >&2
        exit 1
    fi
done
mkdir -p "$HOME/.local/share" "$HOME/.local/bin"
mkdir "$dst"
mkdir "$dst/screensaver"
install -m644 screensaver/{Raven.qml,raven.mp4} "$dst/screensaver/"
install -m755 screensaver/omarchy-launch-screensaver "$dst/launcher"
ln -sT "$dst/launcher" "$launcher"
echo "Flight installed. Check command -v omarchy-launch-screensaver in your desktop session."

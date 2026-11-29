#!/usr/bin/env bash
# Install Rootiest Iosevka from the latest GitHub release.
#
#   ./linux.sh             all TTF styles plus the Nerd Font variants
#   ./linux.sh --minimal   Regular, Bold, Italic and Oblique (plain + Nerd Font)
#   ./linux.sh --ttc       all styles as TTC collections (smaller on disk)
#   ./linux.sh --uninstall remove everything this script installed
#
# Also works piped: curl -fsSL <raw url of this file> | bash -s -- --minimal
set -euo pipefail

REPO="rootiest/rootiest-iosevka"
URL="https://github.com/$REPO/releases/latest/download"
PLAN="IosevkaRootiestV2"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/rootiest-iosevka"

MINIMAL=(
	"$PLAN-Regular.ttf" "$PLAN-Bold.ttf" "$PLAN-Italic.ttf" "$PLAN-Oblique.ttf"
	"${PLAN}NerdFont-Regular.ttf" "${PLAN}NerdFont-Bold.ttf"
	"${PLAN}NerdFont-Italic.ttf" "${PLAN}NerdFont-Oblique.ttf"
)

fetch_package() { # fetch_package <name>: download and unpack one archive
	echo "Downloading $1"
	curl -fL --progress-bar "$URL/RootiestIosevka-$1.tar.xz" | tar -xJ -C "$DEST"
}

case "${1:-}" in
--uninstall)
	rm -rf "$DEST"
	echo "Removed $DEST"
	;;
--minimal)
	mkdir -p "$DEST/minimal"
	for file in "${MINIMAL[@]}"; do
		echo "Downloading $file"
		curl -fsSL "$URL/$file" -o "$DEST/minimal/$file"
	done
	;;
--ttc)
	mkdir -p "$DEST"
	fetch_package TTC
	fetch_package NerdFont-TTC
	;;
"")
	mkdir -p "$DEST"
	fetch_package TTF
	fetch_package NerdFont
	;;
*)
	sed -n '2,9p' "$0" 2>/dev/null || true
	exit 1
	;;
esac

command -v fc-cache >/dev/null && fc-cache -f "$(dirname "$DEST")"
echo "Done."

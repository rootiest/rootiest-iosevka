#!/usr/bin/env bash
# Package dist/ and publish it as a GitHub release.
#
#   ./release.sh            package and publish v$FONT_VERSION
#   ./release.sh --dry-run  package only, into .build/release/
#
# Run ./build.sh first and commit any source changes. Needs: tar, xz, zip,
# sha256sum, gh (logged in) and push access to the Gitea origin.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=build.env
source "$ROOT/build.env"

DIST="${DIST:-$ROOT/dist}"
STAGE="$ROOT/.build/release/v$FONT_VERSION"
TAG="v$FONT_VERSION"
NAME="RootiestIosevka"

# Files offered on their own for the minimal install
MINIMAL=(
	"TTF/$PLAN-Regular.ttf"
	"TTF/$PLAN-Bold.ttf"
	"TTF/$PLAN-Italic.ttf"
	"TTF/$PLAN-Oblique.ttf"
	"NerdFont/${PLAN}NerdFont-Regular.ttf"
	"NerdFont/${PLAN}NerdFont-Bold.ttf"
	"NerdFont/${PLAN}NerdFont-Italic.ttf"
	"NerdFont/${PLAN}NerdFont-Oblique.ttf"
)

for dir in TTF TTF-Unhinted WOFF2 WOFF2-Unhinted NerdFont TTC NerdFont-TTC; do
	[[ -d "$DIST/$dir" ]] || {
		echo "missing $DIST/$dir, run ./build.sh first" >&2
		exit 1
	}
done

rm -rf "$STAGE" && mkdir -p "$STAGE"

pack() { # pack <archive-suffix> <paths relative to dist...>
	local archive="$STAGE/$NAME-$1.tar.xz"
	shift
	echo "packing $(basename "$archive")"
	tar -C "$DIST" -cf - "$@" | xz -9e -T0 >"$archive"
}

pack TTF TTF
pack TTF-Unhinted TTF-Unhinted
pack TTC TTC
pack NerdFont NerdFont
pack NerdFont-TTC NerdFont-TTC
pack WOFF2 WOFF2 "$PLAN.css"
pack WOFF2-Unhinted WOFF2-Unhinted "$PLAN-Unhinted.css"

# Zip copies of the install packages, for systems whose tar has no xz
for pkg in TTF NerdFont TTC NerdFont-TTC; do
	echo "zipping $NAME-$pkg.zip"
	(cd "$DIST" && zip -qr -9 "$STAGE/$NAME-$pkg.zip" "$pkg")
done

for file in "${MINIMAL[@]}"; do
	cp "$DIST/$file" "$STAGE/"
done

(cd "$STAGE" && sha256sum -- * >SHA256SUMS)
ls -lh "$STAGE"

[[ "${1:-}" == "--dry-run" ]] && exit 0

NOTES="Rootiest Iosevka $FONT_VERSION, built from Iosevka $IOSEVKA_VERSION and patched with Nerd Fonts $NERDFONTS_VERSION.

See the README for which package to download and how to install it."

# Tag on Gitea first: its push mirror deletes GitHub refs that Gitea lacks
git -C "$ROOT" tag "$TAG" 2>/dev/null || true
git -C "$ROOT" push origin "$TAG"

gh release create "$TAG" --repo "$GITHUB_REPO" --target main \
	--title "Rootiest Iosevka $FONT_VERSION" --notes "$NOTES" "$STAGE"/*

#!/usr/bin/env bash
# Build every Rootiest Iosevka format from source into dist/.
#
#   ./build.sh            full build (all formats, Nerd Font patch, TTCs)
#   ./build.sh --nerd     redo only the Nerd Font patch and TTCs from dist/TTF
#   JOBS=4 ./build.sh     set parallel jobs (default: fits free RAM and cores / 2)
#
# Needs: git, node + npm, ttfautohint, fontforge (with python), python3 with
# fontTools, curl, unzip.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NERD_ONLY=false
[[ "${1:-}" == "--nerd" ]] && NERD_ONLY=true
# shellcheck source=build.env
source "$ROOT/build.env"

# Each Iosevka worker needs up to ~1.2 GB, so size jobs by free memory too
MEM_JOBS=$(($(awk '/MemAvailable/ {print $2}' /proc/meminfo) / 1500000))
CPU_JOBS=$(($(nproc) / 2))
JOBS="${JOBS:-$((MEM_JOBS < CPU_JOBS ? MEM_JOBS : CPU_JOBS))}"
((JOBS >= 1)) || JOBS=1
WORK="$ROOT/.build"
IOSEVKA="$WORK/iosevka"
PATCHER="$WORK/font-patcher-$NERDFONTS_VERSION"
DIST="$ROOT/dist"

need() {
	for cmd in "$@"; do
		command -v "$cmd" >/dev/null || {
			echo "missing dependency: $cmd" >&2
			exit 1
		}
	done
}
need git node npm ttfautohint fontforge python3 curl unzip
python3 -c 'import fontTools' 2>/dev/null || {
	echo "missing dependency: python fontTools" >&2
	exit 1
}

mkdir -p "$WORK"

if ! $NERD_ONLY; then
	# Iosevka source at the pinned release
	if [[ "$(git -C "$IOSEVKA" describe --tags 2>/dev/null)" != "v$IOSEVKA_VERSION" ]]; then
		rm -rf "$IOSEVKA"
		git clone --quiet --depth 1 --branch "v$IOSEVKA_VERSION" \
			https://github.com/be5invis/Iosevka.git "$IOSEVKA"
	fi
	(cd "$IOSEVKA" && npm ci --no-audit --no-fund)
	cp "$ROOT/src/private-build-plans.toml" "$IOSEVKA/private-build-plans.toml"
fi

# Nerd Fonts patcher at the pinned release
if [[ ! -x "$PATCHER/font-patcher" ]]; then
	rm -rf "$PATCHER" && mkdir -p "$PATCHER"
	curl -fsSL -o "$WORK/FontPatcher.zip" \
		"https://github.com/ryanoasis/nerd-fonts/releases/download/v$NERDFONTS_VERSION/FontPatcher.zip"
	unzip -q "$WORK/FontPatcher.zip" -d "$PATCHER"
	chmod +x "$PATCHER/font-patcher"
fi

if $NERD_ONLY; then
	[[ -d "$DIST/TTF" ]] || {
		echo "missing $DIST/TTF, run a full ./build.sh first" >&2
		exit 1
	}
else
	echo "==> Building $PLAN with Iosevka $IOSEVKA_VERSION ($JOBS jobs)"
	(cd "$IOSEVKA" && npm run build -- "fonts::$PLAN" "fonts-unhinted::$PLAN" --jCmd="$JOBS")

	rm -rf "$DIST" && mkdir -p "$DIST"
	OUT="$IOSEVKA/dist/$PLAN"
	for dir in TTF TTF-Unhinted WOFF2 WOFF2-Unhinted; do
		cp -r "$OUT/$dir" "$DIST/$dir"
	done
	cp "$OUT/$PLAN.css" "$OUT/$PLAN-Unhinted.css" "$DIST/"
fi

# --complete adds every Nerd Fonts icon set, not just the default Seti + Devicons
echo "==> Patching with Nerd Fonts $NERDFONTS_VERSION"
rm -rf "$DIST/NerdFont" "$DIST/NerdFont-TTC" && mkdir -p "$DIST/NerdFont"
find "$DIST/TTF" -name '*.ttf' -print0 |
	xargs -0 -P "$JOBS" -I{} fontforge -quiet -script "$PATCHER/font-patcher" \
		--quiet --complete --outputdir "$DIST/NerdFont" {} >/dev/null

echo "==> Bundling TTC collections"
$NERD_ONLY || python3 "$ROOT/tools/make_ttc.py" "$DIST/TTF" "$DIST/TTC" "$PLAN" "$JOBS"
python3 "$ROOT/tools/make_ttc.py" "$DIST/NerdFont" "$DIST/NerdFont-TTC" "${PLAN}NerdFont" "$JOBS"

echo "==> Done: $DIST"
du -sh "$DIST"/*/

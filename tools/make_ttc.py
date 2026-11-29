#!/usr/bin/env python3
"""Bundle a folder of TTFs into one TTC per weight.

Italic and Oblique faces of the same width and weight share a slant, so most
of their outlines are identical. They are merged with glyph sharing
(otb-ttc-bundle -u), then every width and slope of a weight is bundled into
one collection. Uprights cannot share outlines with anything and are bundled
as they are.

Usage: make_ttc.py <ttf-dir> <out-dir> <file-prefix> [jobs]
"""

import subprocess
import sys
import tempfile
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from fontTools.ttLib import TTFont

OTB = ["npx", "--yes", "otb-ttc-bundle@1.7.5"]
WEIGHT_NAMES = {
    100: "Thin",
    200: "ExtraLight",
    300: "Light",
    400: "Regular",
    500: "Medium",
    600: "SemiBold",
    700: "Bold",
    800: "ExtraBold",
    900: "Heavy",
}


def describe(path):
    font = TTFont(path, lazy=True)
    os2 = font["OS/2"]
    slanted = font["post"].italicAngle != 0
    return os2.usWeightClass, os2.usWidthClass, slanted


def bundle(out, inputs, unify=False):
    cmd = OTB + (["-u"] if unify else []) + ["-o", str(out)] + [str(i) for i in inputs]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
    return out


def main():
    src, dst, prefix = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    jobs = int(sys.argv[4]) if len(sys.argv) > 4 else 6
    dst.mkdir(parents=True, exist_ok=True)

    groups = defaultdict(list)  # (weight, width, slanted) -> files
    for ttf in sorted(src.glob("*.ttf")):
        groups[describe(ttf)].append(ttf)

    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(jobs) as pool:
        parts = defaultdict(list)  # weight -> futures of ttf/ttc parts
        for (weight, width, slanted), files in sorted(groups.items()):
            if slanted and len(files) > 1:
                out = Path(tmp) / f"{weight}-{width}.ttc"
                parts[weight].append(pool.submit(bundle, out, files, True))
            else:
                for f in files:
                    parts[weight].append(pool.submit(lambda f=f: f))

        finals = []
        for weight, futures in sorted(parts.items()):
            inputs = [fut.result() for fut in futures]
            name = WEIGHT_NAMES.get(weight, str(weight))
            out = dst / f"{prefix}-{name}.ttc"
            finals.append(pool.submit(bundle, out, inputs))
        for fut in finals:
            print(fut.result())


if __name__ == "__main__":
    main()

# Rootiest Iosevka Fonts

An Iosevka variant for only the rootiest of programmers.
(and anyone else who likes fancy fonts)

This font prefers fancier and curvier character variants and maximum use of
ligatures.

The italic forms use more curves and fewer "flags" or "tails" than the
regular.

The oblique forms also introduce some alternate characters.

## Preview

**Regular:**
![Rootiest Iosevka V2 Font - Regular](./preview/iosevka-v2-regular.png)

**Italic:**
![Rootiest Iosevka V2 Font - Italic](./preview/iosevka-v2-italic.png)

**Oblique:**
![Rootiest Iosevka V2 Font - Oblique](./preview/iosevka-v2-oblique.png)

## Version

This is version 2.5.0 of the Rootiest Iosevka font, built with
[Iosevka](https://github.com/be5invis/Iosevka) 33.1.0 and patched with
[Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) 3.3.0.

Every style comes in 7 widths (Condensed to UltraExtended), 9 weights (Thin
to Heavy) and 3 slopes (Upright, Italic, Oblique).

## Downloads

The fonts are published as
[GitHub releases](https://github.com/rootiest/rootiest-iosevka/releases/latest).
This repository holds only the source, so cloning it is quick.

| Package | Contents |
| --- | --- |
| `RootiestIosevka-TTF` | All 189 styles as hinted TTF |
| `RootiestIosevka-TTF-Unhinted` | All 189 styles as unhinted TTF |
| `RootiestIosevka-TTC` | All styles as 9 TTC collections, one per weight |
| `RootiestIosevka-NerdFont` | All styles patched with the complete Nerd Font icon set |
| `RootiestIosevka-NerdFont-TTC` | The Nerd Font styles as TTC collections |
| `RootiestIosevka-WOFF2` | Web fonts with a ready-made CSS file |
| `RootiestIosevka-WOFF2-Unhinted` | Unhinted web fonts with CSS |

The TTC collections hold the same fonts as the TTF packages but take about a
quarter less disk space, because the Italic and Oblique faces share their
common glyphs. Use TTF if an app does not list fonts from a TTC.

Regular, Bold, Italic and Oblique are also attached to each release as single
files, in both plain and Nerd Font versions.

## Installation

The install scripts download from the latest release.

### Linux

```bash
git clone https://git.rootiest.dev/rootiest/rootiest-iosevka.git
./rootiest-iosevka/install/linux.sh            # everything (TTF + Nerd Font)
./rootiest-iosevka/install/linux.sh --minimal  # the 4 basic styles
./rootiest-iosevka/install/linux.sh --ttc      # everything, as TTC
```

Fonts go to `~/.local/share/fonts/rootiest-iosevka`. Remove them with
`--uninstall`.

### macOS

```bash
git clone https://git.rootiest.dev/rootiest/rootiest-iosevka.git
./rootiest-iosevka/install/mac.sh            # everything (TTF + Nerd Font)
./rootiest-iosevka/install/mac.sh --minimal  # the 4 basic styles
./rootiest-iosevka/install/mac.sh --ttc      # everything, as TTC
```

Fonts go to `~/Library/Fonts/rootiest-iosevka`. Remove them with
`--uninstall`.

### Windows

```powershell
git clone https://git.rootiest.dev/rootiest/rootiest-iosevka.git
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
.\rootiest-iosevka\install\windows.ps1            # everything (TTF + Nerd Font)
.\rootiest-iosevka\install\windows.ps1 -Minimal   # the 4 basic styles
.\rootiest-iosevka\install\windows.ps1 -Ttc       # everything, as TTC
```

Fonts install for the current user, so no administrator rights are needed.
Add `-AllUsers` in an administrator PowerShell to install system-wide, and
`-Uninstall` to remove them.

### Manual

Download a package from the
[latest release](https://github.com/rootiest/rootiest-iosevka/releases/latest),
unpack it and install the fonts with your system's font manager.

## Building

The build plan lives in
[`src/private-build-plans.toml`](./src/private-build-plans.toml) and the
pinned versions in [`build.env`](./build.env).

Requirements: `git`, `node` and `npm`, `ttfautohint`, `fontforge` (with
Python), `python3` with `fontTools`, `curl`, `unzip`, plus `xz`, `zip` and an
authenticated `gh` for releasing.

```bash
./build.sh                # build every format into dist/ (takes hours)
./build.sh --nerd         # redo only the Nerd Font patch and its TTCs
./release.sh --dry-run    # package dist/ into .build/release/
./release.sh              # package and publish a GitHub release
```

To update the font, bump the versions in `build.env`, rebuild and release.

## Thanks

This font wouldn't be possible without the following projects:

- [Iosevka](https://github.com/be5invis/Iosevka) -
  This is the base font whose character styles are used in this font.
  They did all the work here, I just built the font with my preferences.

- [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) -
  The Nerd Font variants are built using this patch.
  Provides a large set of glyphs and icons the font can render.

## License

This font is licensed under the [MIT License](./LICENSE).

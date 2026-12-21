# Tahoe Glass Blue: blue glass app icons

An icon set for Omarchy with 113 app icons. Each one is a pane of blue-tinted glass, lit from the
top left, with the app's mark in frosted white, like the tinted mode of iOS 26 and macOS Tahoe
icons. The white mark stays readable on light and dark panels alike.

The Tahoe Day and Tahoe Night themes apply it automatically
(`omarchy icons set tahoe-glass-blue`).

## Credit and licence

Derived from [MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme) by
vinceliuice, under GPL-3.0: see `COPYING`. This set is a derivative work under the same licence.

## Rebuilding

`tools/glass.py` rebuilds the set from a full-colour icon set such as MacTahoe. That colour source
set is not included here; build it from MacTahoe first. Usage is at the top of the script:

    python3 tools/glass.py --tint '#0a66f0' <colour set> <output folder> <work folder> [name ...]

It needs `rsvg-convert`, `magick` and `numpy`. A different `--tint` colour gives a different set.
Pass app names to rebuild only those icons.

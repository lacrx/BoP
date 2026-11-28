# Birds of Paradise: Ghostty

The [Ghostty](https://ghostty.org) config and colour theme Thomas runs on neo (macOS). Ghostty
replaced Terminal.app there on 2026-11-25, so herdr and pi can draw inline images. The
palette is ported from [`terminal-app/`](../terminal-app), then adjusted.

## Files

| File | What it is |
|---|---|
| `config` | Font, window size, theme and herdr-related settings |
| `themes/birds-of-paradise-terminal` | The 16-colour palette, ground, cursor and selection |
| `make-herdr-knight.py` | Builds the font for herdr's workhorse icon (macOS only) |

## Where the live copy is

These are copies. The live files are in Thomas's vault at
`~/vault/claude-brain/terminal/ghostty/`, symlinked from `~/.config/ghostty/`. This snapshot
was taken on 2026-11-28. Change the vault copy first, then copy it here.

## Install

```
mkdir -p ~/.config/ghostty/themes
cp config ~/.config/ghostty/config
cp themes/birds-of-paradise-terminal ~/.config/ghostty/themes/
```

Then press Cmd+Shift+, in Ghostty to reload the config.

Ghostty also bundles a theme called "Birds Of Paradise". It is a different, older palette.
This one is `birds-of-paradise-terminal`.

## The knight font

herdr's patched build shows workhorse as the chess knight U+265E (see
[`herdr/`](../herdr)). The config maps that one character to a font named Herdr Knight. That
font is Apple Symbols' knight, made a little narrower and taller, because Ghostty fits it to
one cell's width. Build it once on each Mac, then restart Ghostty:

```
python3 -m pip install --user fonttools
python3 make-herdr-knight.py
```

It writes `~/Library/Fonts/HerdrKnight.ttf`. It is derived from an Apple system font. So it is
built on each Mac and kept out of this repository. Without it, Ghostty uses Menlo's
smaller knight.

## Palette changes from the Terminal.app profile

On 2026-11-27 some slots changed from leftover profile colours to lighter steps of the theme.
The theme file lists the old values. Slots 5, 8 and 10 to 15 changed. The cursor stays
magenta `#a41742`; the selection is now coral `#ef5d32`. `bold-color` is gold `#efb732`, which
is why herdr's cream is one step off the foreground (see [`herdr/`](../herdr)).

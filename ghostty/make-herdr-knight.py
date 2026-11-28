"""Build HerdrKnight.ttf: Apple Symbols' U+265E knight, a little narrower and taller.

herdr's workhorse badge is U+265E (herdr/patches/machine-icons.patch). Ghostty draws
it from the font named in `font-codepoint-map` in ./config and fits it to one cell's
width, so a glyph scaled up evenly is scaled straight back down. Squeezing it
sideways is what buys height.

Run on neo, then restart Ghostty (a new font is not picked up by a config reload):
    python3 -m pip install --user fonttools   # once
    python3 ~/vault/claude-brain/terminal/ghostty/make-herdr-knight.py
It writes ~/Library/Fonts/HerdrKnight.ttf. The font is derived from an Apple system
font, so it is built on the machine and never committed.
"""
import os
import sys

from fontTools import subset
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

X_SCALE = float(sys.argv[1]) if len(sys.argv) > 1 else 0.92
Y_SCALE = float(sys.argv[2]) if len(sys.argv) > 2 else 1.04
SRC = "/System/Library/Fonts/Apple Symbols.ttf"
OUT = os.path.expanduser("~/Library/Fonts/HerdrKnight.ttf")
NAME = "Herdr Knight"

font = TTFont(SRC)
subsetter = subset.Subsetter(subset.Options(name_IDs=["*"], notdef_outline=True))
subsetter.populate(unicodes=[0x265E])
subsetter.subset(font)

glyph_name = font.getBestCmap()[0x265E]
glyphs = font.getGlyphSet()
box = font["glyf"][glyph_name]
box.recalcBounds(font["glyf"])
cx = (box.xMin + box.xMax) / 2
base = box.yMin
pen = TTGlyphPen(glyphs)
glyphs[glyph_name].draw(
    TransformPen(pen, (X_SCALE, 0, 0, Y_SCALE, cx - cx * X_SCALE, base - base * Y_SCALE))
)
font["glyf"][glyph_name] = pen.glyph()

for record in font["name"].names:
    if record.nameID in (1, 4, 16):
        record.string = NAME
    elif record.nameID == 6:
        record.string = NAME.replace(" ", "")

font.save(OUT)
print(f"wrote {OUT} (x {X_SCALE}, y {Y_SCALE})")

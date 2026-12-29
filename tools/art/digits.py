#!/usr/bin/env python3
"""Draws the atlas of the numbers on gates and crates: game/assets/art/digits.png.

Red holds the filling, green the filling plus its outline, so the shader can paint both. Prints the width of every character for
digits.gd. Needs Pillow and the font in game/assets/fonts.
"""
import pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
CHARS = "0123456789+-x?!/%k.MAX"
CELL, COLS, ROWS, SIZE, STROKE = 128, 8, 4, 92, 11
font = ImageFont.truetype(str(ROOT / "game/assets/fonts/BowlbyOne-Regular.ttf"), SIZE * 4)
sheet = Image.new("RGBA", (CELL * COLS, CELL * ROWS), (0, 0, 0, 0))
widths = {}
for i, ch in enumerate(CHARS):
    if ch in widths:
        continue
    show = {"-": "\u2212", "x": "\u00d7"}.get(ch, ch)
    if font.getlength(show) == 0:
        show = ch
    big = CELL * 4
    fill, line = Image.new("L", (big, big)), Image.new("L", (big, big))
    box = font.getbbox("0")
    y = big / 2 - (box[1] + box[3]) / 2
    w = font.getlength(show)
    ImageDraw.Draw(fill).text((big / 2 - w / 2, y), show, font=font, fill=255)
    ImageDraw.Draw(line).text((big / 2 - w / 2, y), show, font=font, fill=255, stroke_width=STROKE * 4, stroke_fill=255)
    fill, line = (m.filter(ImageFilter.GaussianBlur(5)).resize((CELL, CELL), Image.LANCZOS) for m in (fill, line))
    cell = Image.merge("RGBA", (fill, line, Image.new("L", (CELL, CELL)), Image.new("L", (CELL, CELL), 255)))
    sheet.paste(cell, ((i % COLS) * CELL, (i // COLS) * CELL))
    widths[ch] = round(w / 4 / CELL, 3)
out = ROOT / "game/assets/art/digits.png"
sheet.save(out, optimize=True)
print(CHARS)
print(widths)

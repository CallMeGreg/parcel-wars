#!/usr/bin/env python3
"""Turns the two rendered pictures (game/tests/look.gd, --what=icon) into the icon files the exports need.

    tools/art/icons.py            renders both and writes game/assets/icons/

iOS wants a full square without transparency and rounds it itself. macOS wants the rounded shape with its margin and shadow drawn in.
"""
import os, pathlib, subprocess, tempfile
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT") or str(pathlib.Path.home() / "Library/Caches/total-chaos/Godot.app/Contents/MacOS/Godot")
OUT = ROOT / "game/assets/icons"


def render(variant, folder):
    path = pathlib.Path(folder) / f"{variant}.png"
    subprocess.run([GODOT, "--path", str(ROOT / "game"), "--resolution", "320x200", "res://tests/look.tscn", "--", "--what=icon", f"--icon={variant}",
                    "--size=2048x2048", "--frames=6", f"--out={path}"], check=True, capture_output=True, timeout=90)
    return Image.open(path).convert("RGB").resize((1024, 1024), Image.LANCZOS)


def mac(square):
    big, side, radius = 4, 824, 185
    mask = Image.new("L", (side * big, side * big), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, side * big - 1, side * big - 1), radius * big, fill=255)
    mask = mask.resize((side, side), Image.LANCZOS)
    at = ((1024 - side) // 2, (1024 - side) // 2)
    shadow = Image.new("L", (1024, 1024), 0)
    shadow.paste(mask.point(lambda v: v * 0.42), (at[0], at[1] + 12))
    out = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    out.putalpha(shadow.filter(ImageFilter.GaussianBlur(14)))
    face = square.resize((side, side), Image.LANCZOS).convert("RGBA")
    face.putalpha(mask)
    layer = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    layer.paste(face, at)
    return Image.alpha_composite(out, layer)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        for variant, name in (("prod", "icon"), ("test", "icon_test")):
            square = render(variant, folder)
            square.save(OUT / f"{name}_1024.png", optimize=True)
            mac(square).save(OUT / f"{name}_macos_1024.png", optimize=True)
            if variant == "prod":
                square.resize((256, 256), Image.LANCZOS).save(OUT / "app.png", optimize=True)
                mac(square).save(OUT / "icon.ico", sizes=[(n, n) for n in (256, 128, 64, 48, 32, 16)])
    print(*sorted(p.name for p in OUT.iterdir() if p.suffix in (".png", ".ico")))

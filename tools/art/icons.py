#!/usr/bin/env python3
"""Turns rendered pictures (game/tests/app_icon.gd and look.gd) into the icon files and the launch picture that the exports need.

    tools/art/icons.py            renders everything and writes game/assets/icons/

iOS wants a full square without transparency and rounds it itself. macOS wants the rounded shape with its margin and shadow drawn in. The
launch picture is the closed box the game begins with.
"""
import os, pathlib, subprocess, tempfile
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT") or str(pathlib.Path.home() / "Library/Caches/parcel-wars/Godot.app/Contents/MacOS/Godot")
OUT = ROOT / "game/assets/icons"


def render(folder, scene, *options):
    path = pathlib.Path(folder) / "picture.png"
    subprocess.run([GODOT, "--path", str(ROOT / "game"), "--resolution", "320x200", f"res://tests/{scene}.tscn", "--", *options, f"--out={path}"],
                   check=True, capture_output=True, timeout=90)
    return Image.open(path).convert("RGB")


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
            square = render(folder, "app_icon", f"--icon={variant}", "--size=2048").resize((1024, 1024), Image.LANCZOS)
            square.save(OUT / f"{name}_1024.png", optimize=True)
            mac(square).save(OUT / f"{name}_macos_1024.png", optimize=True)
            if variant == "prod":
                square.resize((256, 256), Image.LANCZOS).save(OUT / "app.png", optimize=True)
                mac(square).save(OUT / "icon.ico", sizes=[(n, n) for n in (256, 128, 64, 48, 32, 16)])
        # Few colours are enough for cardboard, and keep the app small.
        lid = render(folder, "look", "--what=screen", "--screen=lid", "--size=1170x2532", "--frames=10")
        lid.quantize(96, dither=Image.Dither.FLOYDSTEINBERG).convert("RGB").save(OUT / "icon_launch@3x.png", optimize=True)
        lid.resize((780, 1688), Image.LANCZOS).quantize(96, dither=Image.Dither.FLOYDSTEINBERG).convert("RGB").save(OUT / "icon_launch@2x.png", optimize=True)
    print(*sorted(p.name for p in OUT.iterdir() if p.suffix in (".png", ".ico")))

#!/usr/bin/env python3
"""
Modular 16x24 chibi sprite assembler for the 4 MCs (consistent proportions & Master Palette).
Colors & details match docs/assets/reference_circle_photo.png.
"""

from pathlib import Path
import numpy as np
from PIL import Image

OUTLINE = (24, 20, 37, 255)      # #181425
SKIN = (232, 183, 150, 255)      # #e8b796
SKIN_SHADE = (194, 133, 105, 255)# #c28569
HAIR_DARK = (38, 43, 68, 255)    # #262b44
BLACK = (24, 20, 37, 255)        # #181425
DARK_GRAY = (58, 68, 102, 255)   # #3a4466
MID_GRAY = (139, 155, 180, 255)  # #8b9bb4
LIGHT_GRAY = (192, 203, 220, 255)# #c0cbdc
WHITE = (255, 255, 255, 255)     # #ffffff
GOLD = (254, 174, 52, 255)       # #feae34
RED = (228, 59, 68, 255)         # #e43b44
BROWN = (115, 62, 57, 255)       # #733e39
GLASSES = (90, 105, 136, 255)    # #5a6988


def draw_mc(
    shirt: tuple,
    accent: tuple | None = None,
    cap: bool = False,
    glasses: bool = False,
    long_hair: bool = False,
    varsity: bool = False,
    smile: bool = False,
) -> Image.Image:
    # 16x24 RGBA canvas
    c = np.zeros((24, 16, 4), dtype=np.uint8)

    def rect(x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
        c[y0:y1, x0:x1] = color

    # Head base (x: 4..12, y: 3..11)
    rect(4, 3, 12, 11, SKIN)
    rect(4, 10, 12, 11, SKIN_SHADE)

    # Hair / Cap
    if cap:
        rect(4, 2, 12, 5, WHITE)
        rect(3, 4, 13, 5, LIGHT_GRAY)  # cap brim
    else:
        rect(4, 2, 12, 5, HAIR_DARK)
        rect(3, 3, 5, 7, HAIR_DARK)
        rect(11, 3, 13, 7, HAIR_DARK)
        # Center-part hair silhouette
        c[4, 7] = SKIN
        c[4, 8] = SKIN
        if long_hair:
            rect(3, 6, 4, 10, HAIR_DARK)
            rect(12, 6, 13, 10, HAIR_DARK)

    # Eyes
    c[7, 6] = OUTLINE
    c[7, 9] = OUTLINE
    if glasses:
        rect(5, 6, 8, 9, GLASSES)
        rect(8, 6, 11, 9, GLASSES)
        c[7, 6] = OUTLINE
        c[7, 9] = OUTLINE
        c[7, 7] = SKIN
        c[7, 8] = SKIN
        c[6, 6] = LIGHT_GRAY
        c[6, 9] = LIGHT_GRAY

    # Mouth
    if smile:
        c[9, 7] = WHITE
        c[9, 8] = WHITE
    else:
        c[9, 7] = BROWN
        c[9, 8] = BROWN

    # Torso (x: 4..12, y: 11..18)
    rect(4, 11, 12, 18, shirt)
    # Arms
    rect(3, 12, 4, 17, shirt)
    rect(12, 12, 13, 17, shirt)
    c[17, 3] = SKIN
    c[17, 12] = SKIN

    if varsity:
        # Majid's black-and-gold varsity jacket over white tee
        rect(6, 11, 10, 18, WHITE)
        rect(5, 11, 6, 18, GOLD)
        rect(10, 11, 11, 18, GOLD)
    elif accent is not None:
        # Agung's subtle chest graphic
        rect(9, 13, 11, 15, accent)

    # Pants & Shoes (y: 18..23)
    rect(4, 18, 12, 21, DARK_GRAY)
    c[20, 7] = 0  # gap between legs
    c[20, 8] = 0
    rect(4, 21, 7, 23, BROWN)
    rect(9, 21, 12, 23, BROWN)

    # Clean 1px outer dark outline
    out = c.copy()
    opaque = c[:, :, 3] == 255
    for y in range(24):
        for x in range(16):
            if opaque[y, x]:
                continue
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < 24 and 0 <= nx < 16 and opaque[ny, nx]:
                    out[y, x] = OUTLINE
                    break
    return Image.fromarray(out, "RGBA")


def main() -> None:
    out_dir = Path(__file__).resolve().parents[2] / "game" / "assets" / "sprites"
    out_dir.mkdir(parents=True, exist_ok=True)

    roster = {
        "mc_majid_idle.png": dict(shirt=HAIR_DARK, varsity=True),
        "mc_khoirul_idle.png": dict(shirt=LIGHT_GRAY, cap=True, glasses=True),
        "mc_aan_idle.png": dict(shirt=HAIR_DARK),
        "mc_agung_idle.png": dict(shirt=HAIR_DARK, accent=RED, long_hair=True, smile=True),
    }
    for filename, kwargs in roster.items():
        img = draw_mc(**kwargs)
        path = out_dir / filename
        img.save(path, "PNG")
        print(f"Generated: {path}")


if __name__ == "__main__":
    main()

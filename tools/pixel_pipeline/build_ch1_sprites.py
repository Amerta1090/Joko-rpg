#!/usr/bin/env python3
"""
Generates Chapter 1 extra pixel-art sprites (strictly palette-locked):
- enemy_bike_thief.png (32x32 Phantom Bike Thief Boss)
- npc_simbok_idle.png (16x24 Simbok of Soto Simbok)
- prop_handoko.png (16x16 Handoko Japanese basket bike)
"""

from pathlib import Path
import numpy as np
from PIL import Image

OUTLINE = (24, 20, 37, 255)
SKIN = (232, 183, 150, 255)
SKIN_SHADE = (194, 133, 105, 255)
DARK_GRAY = (58, 68, 102, 255)
MID_GRAY = (139, 155, 180, 255)
LIGHT_GRAY = (192, 203, 220, 255)
WHITE = (255, 255, 255, 255)
RED = (228, 59, 68, 255)
GOLD = (254, 174, 52, 255)
NEON = (200, 255, 82, 255)
BLUE = (18, 78, 137, 255)
CYAN = (0, 153, 219, 255)
BROWN = (115, 62, 57, 255)
WOOD_LIGHT = (228, 166, 114, 255)
PURPLE = (104, 56, 108, 255)


def outline_pass(c: np.ndarray) -> Image.Image:
    h, w, _ = c.shape
    out = c.copy()
    opaque = c[:, :, 3] == 255
    for y in range(h):
        for x in range(w):
            if opaque[y, x]:
                continue
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and opaque[ny, nx]:
                    out[y, x] = OUTLINE
                    break
    return Image.fromarray(out, "RGBA")


def draw_bike_thief() -> Image.Image:
    c = np.zeros((32, 32, 4), dtype=np.uint8)
    # Hooded phantom thief riding a stolen dark bike silhouette
    c[4:12, 12:22] = DARK_GRAY      # hood
    c[7:11, 14:20] = OUTLINE        # shadow face
    c[8:10, 15:17] = NEON           # glowing eerie eye
    c[8:10, 18:20] = NEON
    c[12:22, 10:23] = PURPLE        # cloak
    c[13:16, 12:21] = RED           # scarf
    # Stolen Jeremy wheels & frame underneath
    c[22:29, 4:11] = OUTLINE
    c[24:27, 6:9] = LIGHT_GRAY
    c[22:29, 21:28] = OUTLINE
    c[24:27, 23:26] = LIGHT_GRAY
    c[20:24, 9:23] = BLUE           # Jeremy's blue MTB frame!
    c[18:21, 20:24] = GOLD
    return outline_pass(c)


def draw_simbok() -> Image.Image:
    c = np.zeros((24, 16, 4), dtype=np.uint8)
    c[2:5, 5:11] = LIGHT_GRAY       # tied gray hair / bun
    c[4:11, 4:12] = SKIN
    c[10:11, 4:12] = SKIN_SHADE
    c[6, 6] = OUTLINE
    c[6, 9] = OUTLINE
    c[8, 7:9] = BROWN
    c[11:20, 4:12] = RED            # warm kebaya/apron
    c[13:19, 6:10] = WHITE          # apron front
    c[12:17, 3:4] = RED
    c[12:17, 12:13] = RED
    c[17, 3] = SKIN
    c[17, 12] = SKIN
    c[20:23, 4:12] = BROWN
    return outline_pass(c)


def draw_handoko() -> Image.Image:
    """16x16 iconic Japanese cruiser bike with front basket (Handoko!)."""
    c = np.zeros((16, 16, 4), dtype=np.uint8)
    # Wheels
    c[9:14, 1:6] = OUTLINE
    c[10:13, 2:5] = LIGHT_GRAY
    c[9:14, 10:15] = OUTLINE
    c[10:13, 11:14] = LIGHT_GRAY
    # Curved cruiser frame (cyan/white)
    c[8:11, 4:12] = CYAN
    c[6:9, 4:6] = BROWN             # saddle
    c[5:9, 10:12] = LIGHT_GRAY      # handlebar
    # Front Japanese basket (gold/wood)!
    c[5:9, 12:15] = GOLD
    c[6:8, 13:14] = WOOD_LIGHT
    return outline_pass(c)


def main() -> None:
    out = Path(__file__).resolve().parents[2] / "game" / "assets" / "sprites"
    out.mkdir(parents=True, exist_ok=True)
    draw_bike_thief().save(out / "enemy_bike_thief.png", "PNG")
    draw_simbok().save(out / "npc_simbok_idle.png", "PNG")
    draw_handoko().save(out / "prop_handoko.png", "PNG")
    print("Generated Ch.1 sprites (bike_thief, simbok, handoko).")


if __name__ == "__main__":
    main()

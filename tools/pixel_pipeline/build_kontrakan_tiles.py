#!/usr/bin/env python3
"""
Generates a palette-locked 16x16 tileset for Joko Kanthil Residence (Kontrakan)
plus Bu Emma's 16x24 NPC sprite.
"""

from pathlib import Path
import numpy as np
from PIL import Image

# All colors strictly from tools/pixel_pipeline/palette.json
OUTLINE = (24, 20, 37, 255)       # #181425
WALL_DARK = (58, 68, 102, 255)    # #3a4466
WALL_MID = (90, 105, 136, 255)    # #5a6988
WALL_LIGHT = (192, 203, 220, 255) # #c0cbdc
WOOD_LIGHT = (228, 166, 114, 255) # #e4a672
WOOD_MID = (184, 111, 80, 255)    # #b86f50
WOOD_DARK = (115, 62, 57, 255)    # #733e39
GARAGE_LIGHT = (139, 155, 180, 255) # #8b9bb4
GARAGE_DARK = (90, 105, 136, 255) # #5a6988
GRASS_LIGHT = (99, 199, 77, 255)  # #63c74d
GRASS_DARK = (62, 137, 72, 255)   # #3e8948
RED = (228, 59, 68, 255)          # #e43b44
WHITE = (255, 255, 255, 255)      # #ffffff
BLUE = (18, 78, 137, 255)         # #124e89
GOLD = (254, 174, 52, 255)        # #feae34
PURPLE = (104, 56, 108, 255)      # #68386c
SKIN = (232, 183, 150, 255)       # #e8b796
SKIN_SHADE = (194, 133, 105, 255) # #c28569
BLACK = (24, 20, 37, 255)         # #181425


def make_tileset(out_path: Path) -> None:
    # 8 tiles in a single row: 128 x 16
    # 0: Wood floor, 1: Garage concrete, 2: Grass yard, 3: Wall
    # 4: Bed, 5: Bike Jeremy, 6: Wooden table, 7: Door mat
    atlas = np.zeros((16, 128, 4), dtype=np.uint8)

    def tile(idx: int) -> np.ndarray:
        return atlas[:, idx * 16:(idx + 1) * 16]

    # 0: Wood floor
    t = tile(0)
    t[:, :] = WOOD_LIGHT
    t[0, :] = WOOD_MID
    t[8, :] = WOOD_MID
    t[0:8, 7] = WOOD_MID
    t[8:16, 15] = WOOD_MID

    # 1: Garage concrete
    t = tile(1)
    t[:, :] = GARAGE_LIGHT
    t[0, :] = GARAGE_DARK
    t[:, 0] = GARAGE_DARK
    t[5, 6] = GARAGE_DARK
    t[11, 12] = GARAGE_DARK

    # 2: Grass yard
    t = tile(2)
    t[:, :] = GRASS_LIGHT
    for y, x in ((3, 3), (4, 4), (10, 11), (11, 10), (13, 3), (2, 12)):
        t[y, x] = GRASS_DARK

    # 3: Wall
    t = tile(3)
    t[:, :] = WALL_MID
    t[0:3, :] = WALL_LIGHT
    t[12:16, :] = WALL_DARK
    t[15, :] = OUTLINE
    t[0, :] = OUTLINE

    # 4: Bed (red blanket + white pillow)
    t = tile(4)
    t[:, :] = WOOD_LIGHT
    t[1:15, 2:14] = OUTLINE
    t[2:14, 3:13] = RED
    t[2:6, 4:12] = WHITE
    t[6, 3:13] = WALL_LIGHT

    # 5: Bike Jeremy (mountain bike silhouette)
    t = tile(5)
    t[:, :] = GARAGE_LIGHT
    # Wheels
    t[9:14, 2:6] = OUTLINE
    t[10:13, 3:5] = WALL_LIGHT
    t[9:14, 10:14] = OUTLINE
    t[10:13, 11:13] = WALL_LIGHT
    # Frame (blue/gold MTB)
    t[7:10, 4:12] = BLUE
    t[6, 5:8] = OUTLINE   # seat
    t[5:8, 10:12] = GOLD  # handlebars

    # 6: Wooden table
    t = tile(6)
    t[:, :] = WOOD_LIGHT
    t[2:14, 1:15] = OUTLINE
    t[3:11, 2:14] = WOOD_MID
    t[11:13, 2:14] = WOOD_DARK

    # 7: Door mat
    t = tile(7)
    t[:, :] = WOOD_LIGHT
    t[3:13, 2:14] = OUTLINE
    t[4:12, 3:13] = GOLD
    t[6:10, 5:11] = WOOD_DARK

    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(atlas, "RGBA").save(out_path, "PNG")
    print(f"Generated tileset: {out_path}")


def make_bu_emma(out_path: Path) -> None:
    c = np.zeros((24, 16, 4), dtype=np.uint8)

    def rect(x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
        c[y0:y1, x0:x1] = color

    # Head + Hijab (purple)
    rect(3, 2, 13, 12, PURPLE)
    rect(5, 4, 11, 10, SKIN)
    rect(5, 9, 11, 10, SKIN_SHADE)
    c[6, 6] = OUTLINE
    c[6, 9] = OUTLINE
    c[8, 7] = WOOD_DARK
    c[8, 8] = WOOD_DARK

    # Dress/Blouse (purple + gold trim)
    rect(4, 11, 12, 20, PURPLE)
    rect(7, 12, 9, 19, GOLD)
    rect(3, 12, 4, 17, PURPLE)
    rect(12, 12, 13, 17, PURPLE)
    c[17, 3] = SKIN
    c[17, 12] = SKIN
    rect(4, 20, 12, 23, WALL_DARK)

    # 1px outline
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
    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(out, "RGBA").save(out_path, "PNG")
    print(f"Generated NPC: {out_path}")


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[2]
    make_tileset(root / "game/assets/tilesets/kontrakan_tiles.png")
    make_bu_emma(root / "game/assets/sprites/npc_bu_emma_idle.png")

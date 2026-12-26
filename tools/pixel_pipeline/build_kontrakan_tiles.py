#!/usr/bin/env python3
"""
Upgraded pixel-art art pack generator (strictly palette-locked, zero mixels):
- kontrakan_tiles.png (16x16 x 12 rich Indonesian kontrakan tiles: floor, rug, wall w/ baseboard, window, laptop table, garage shutter, cobblestone path, fence, lamp, etc.)
- npc_bu_emma_idle.png (16x24)
- npc_pak_joko_idle.png (16x24 REAL human Pak RT with mustache, dark Javanese coat & eerie lantern!)
- battle_bg_gang.png (480x270 atmospheric Jogja Kontrakan alley battle stage!)
"""

from pathlib import Path
import numpy as np
from PIL import Image

# Strict Master Palette colors
OUTLINE = (24, 20, 37, 255)         # #181425
NIGHT_DEEP = (38, 43, 68, 255)      # #262b44
WALL_DARK = (58, 68, 102, 255)      # #3a4466
WALL_MID = (90, 105, 136, 255)      # #5a6988
GRAY_MID = (139, 155, 180, 255)     # #8b9bb4
GRAY_LIGHT = (192, 203, 220, 255)   # #c0cbdc
WHITE = (255, 255, 255, 255)        # #ffffff
CREAM = (234, 212, 170, 255)        # #ead4aa
WOOD_LIGHT = (228, 166, 114, 255)   # #e4a672
WOOD_MID = (184, 111, 80, 255)      # #b86f50
WOOD_DARK = (115, 62, 57, 255)      # #733e39
ROOF_DARK = (62, 39, 49, 255)       # #3e2731
RED = (228, 59, 68, 255)            # #e43b44
DARK_RED = (162, 38, 51, 255)       # #a22633
GOLD = (254, 174, 52, 255)          # #feae34
YELLOW = (254, 231, 97, 255)        # #fee761
GRASS_LIGHT = (99, 199, 77, 255)    # #63c74d
GRASS_MID = (62, 137, 72, 255)      # #3e8948
GRASS_DARK = (38, 92, 66, 255)      # #265c42
BLUE = (18, 78, 137, 255)           # #124e89
CYAN = (0, 153, 219, 255)           # #0099db
SKY_GLOW = (44, 232, 245, 255)      # #2ce8f5
PURPLE = (104, 56, 108, 255)        # #68386c
SKIN = (232, 183, 150, 255)         # #e8b796
SKIN_SHADE = (194, 133, 105, 255)   # #c28569
NEON = (200, 255, 82, 255)          # #c8ff52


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


def make_tileset(out_path: Path) -> None:
    # 12 tiles (192 x 16):
    # 0: Ceramic warm tile, 1: Garage concrete, 2: Grass yard, 3: Plastered wall + baseboard
    # 4: Cozy Bed, 5: Bike Jeremy, 6: Table w/ Laptop & Mug, 7: Doorway Mat
    # 8: Woven Rug, 9: Wall Window, 10: Cobblestone Path, 11: Potted Plant
    atlas = np.zeros((16, 192, 4), dtype=np.uint8)

    def tile(idx: int) -> np.ndarray:
        return atlas[:, idx * 16:(idx + 1) * 16]

    # 0: Warm ceramic floor tile (cozy kontrakan floor, subtle grout)
    t = tile(0)
    t[:, :] = CREAM
    t[0, :] = WOOD_LIGHT
    t[:, 0] = WOOD_LIGHT
    t[15, :] = WOOD_MID
    t[:, 15] = WOOD_MID
    t[2, 2] = WHITE

    # 1: Garage concrete floor (textured speckles)
    t = tile(1)
    t[:, :] = GRAY_MID
    t[0, :] = WALL_MID
    t[:, 0] = WALL_MID
    for y, x in ((3, 5), (7, 11), (12, 4), (10, 13)):
        t[y, x] = WALL_MID
    for y, x in ((4, 6), (11, 5)):
        t[y, x] = GRAY_LIGHT

    # 2: Lush grass yard with blades
    t = tile(2)
    t[:, :] = GRASS_MID
    for y, x in ((2, 3), (3, 4), (6, 11), (7, 12), (12, 5), (13, 6), (10, 2)):
        t[y, x] = GRASS_LIGHT
    for y, x in ((4, 3), (8, 11), (14, 5), (11, 13)):
        t[y, x] = GRASS_DARK

    # 3: Wall with top trim & wooden baseboard
    t = tile(3)
    t[0:3, :] = NIGHT_DEEP
    t[3:12, :] = WALL_DARK
    t[4:11, 1:15] = WALL_MID
    t[12:15, :] = WOOD_DARK
    t[12, :] = WOOD_MID
    t[15, :] = OUTLINE

    # 4: Bed with shadow, red blanket & fluffy pillow
    t = tile(4)
    t[:, :] = CREAM
    t[1:15, 2:14] = OUTLINE
    t[2:6, 3:13] = WHITE
    t[5, 3:13] = GRAY_LIGHT
    t[6:14, 3:13] = RED
    t[12:14, 3:13] = DARK_RED
    t[6, 3:13] = GOLD

    # 5: Bike Jeremy (blue/gold mountain bike)
    t = tile(5)
    t[:, :] = GRAY_MID
    t[9:14, 2:6] = OUTLINE
    t[10:13, 3:5] = GRAY_LIGHT
    t[9:14, 10:14] = OUTLINE
    t[10:13, 11:13] = GRAY_LIGHT
    t[7:10, 4:12] = BLUE
    t[6, 5:8] = OUTLINE
    t[5:8, 10:12] = GOLD

    # 6: Table with Amikom Laptop & Coffee Mug
    t = tile(6)
    t[:, :] = CREAM
    t[2:14, 1:15] = OUTLINE
    t[3:11, 2:14] = WOOD_MID
    t[11:13, 2:14] = WOOD_DARK
    # Laptop
    t[4:8, 4:9] = NIGHT_DEEP
    t[5:7, 5:8] = SKY_GLOW
    t[8, 4:9] = GRAY_LIGHT
    # Coffee mug
    t[6:9, 11:13] = WHITE
    t[6, 11:13] = WOOD_DARK

    # 7: Door mat
    t = tile(7)
    t[:, :] = CREAM
    t[3:13, 2:14] = OUTLINE
    t[4:12, 3:13] = WOOD_MID
    t[5:11, 4:12] = GOLD
    t[7:9, 6:10] = WOOD_DARK

    # 8: Cozy woven rug (red & gold)
    t = tile(8)
    t[:, :] = DARK_RED
    t[1:15, 1:15] = RED
    t[2:14, 2:14] = GOLD
    t[3:13, 3:13] = DARK_RED
    t[6:10, 6:10] = GOLD

    # 9: Wall Window (glowing sky pane)
    t = tile(9)
    t[:, :] = tile(3)
    t[3:11, 3:13] = OUTLINE
    t[4:10, 4:12] = BLUE
    t[4:7, 4:8] = CYAN
    t[4:6, 5:7] = SKY_GLOW
    t[7, 4:12] = WOOD_LIGHT
    t[4:10, 8] = WOOD_LIGHT

    # 10: Cobblestone path
    t = tile(10)
    t[:, :] = WALL_MID
    t[1:7, 1:7] = GRAY_LIGHT
    t[1:7, 8:15] = GRAY_MID
    t[8:15, 1:9] = GRAY_MID
    t[8:15, 10:15] = GRAY_LIGHT

    # 11: Potted plant
    t = tile(11)
    t[:, :] = CREAM
    t[9:15, 5:11] = OUTLINE
    t[10:14, 6:10] = WOOD_MID
    t[3:10, 4:12] = GRASS_DARK
    t[4:9, 5:11] = GRASS_MID
    t[4:7, 6:10] = GRASS_LIGHT

    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(atlas, "RGBA").save(out_path, "PNG")


def make_pak_joko_sprite(out_path: Path) -> None:
    """16x24 proper human Pak Joko (RT) sprite: stern face, mustache, dark warden coat, glowing lantern!"""
    c = np.zeros((24, 16, 4), dtype=np.uint8)
    # Neat slicked-back hair + forehead
    c[2:5, 4:12] = NIGHT_DEEP
    c[4:11, 4:12] = SKIN
    c[10:11, 4:12] = SKIN_SHADE
    # Stern eyebrows & eyes
    c[6, 5:8] = NIGHT_DEEP
    c[6, 8:11] = NIGHT_DEEP
    c[7, 6] = OUTLINE
    c[7, 9] = OUTLINE
    # Signature thin mustache!
    c[9, 6:10] = NIGHT_DEEP
    # Dark Javanese warden coat + gold collar/clasp
    c[11:19, 4:12] = ROOF_DARK
    c[11:13, 6:10] = NIGHT_DEEP
    c[12:14, 7:9] = GOLD
    # Arms
    c[12:17, 3:4] = ROOF_DARK
    c[12:17, 12:13] = ROOF_DARK
    c[17, 3] = SKIN
    c[17, 12] = SKIN
    # Eerie glowing lantern held in right hand!
    c[16:20, 13:15] = NEON
    c[15, 13:15] = WALL_DARK
    # Dark trousers & shoes
    c[19:21, 4:12] = NIGHT_DEEP
    c[20, 7:9] = 0
    c[21:23, 4:7] = OUTLINE
    c[21:23, 9:12] = OUTLINE
    out_path.parent.mkdir(parents=True, exist_ok=True)
    outline_pass(c).save(out_path, "PNG")


def make_battle_bg(out_path: Path) -> None:
    """480x270 atmospheric Jogja Kontrakan alley battle stage (strict palette)."""
    w, h = 480, 270
    c = np.zeros((h, w, 4), dtype=np.uint8)

    # Twilight/night sky bands
    c[0:48, :] = OUTLINE
    c[48:92, :] = NIGHT_DEEP
    c[92:125, :] = WALL_DARK
    # Stars & crescent moon
    for sy, sx in ((16, 60), (24, 140), (14, 220), (32, 310), (18, 410), (42, 95), (38, 370)):
        c[sy:sy+2, sx:sx+2] = YELLOW
    c[18:36, 405:423] = YELLOW
    c[18:34, 411:425] = OUTLINE

    # Distant Jogja house silhouettes & tiled roofs (y: 80..132)
    for hx, hw, hh in ((10, 90, 48), (110, 110, 56), (250, 95, 50), (355, 115, 54)):
        top = 132 - hh
        c[top:132, hx:hx+hw] = NIGHT_DEEP
        c[top-10:top, hx-4:hx+hw+4] = ROOF_DARK
        # Warm lit windows
        for wx in range(hx + 14, hx + hw - 18, 28):
            c[top+14:top+26, wx:wx+12] = GOLD
            c[top+16:top+24, wx+2:wx+10] = YELLOW

    # Kontrakan low brick wall & wooden fence along horizon (y: 128..146)
    c[128:146, :] = WOOD_DARK
    c[128:131, :] = WOOD_MID
    for fx in range(0, w, 24):
        c[126:146, fx:fx+3] = OUTLINE

    # Eerie glowing Pak Joko Streetlamp on left-center!
    c[62:144, 226:230] = WALL_MID
    c[58:64, 220:236] = OUTLINE
    c[64:74, 222:234] = NEON
    c[66:72, 224:232] = WHITE

    # Cobblestone alley battle ground (y: 146..270)
    c[146:154, :] = GRASS_DARK
    c[154:270, :] = WALL_DARK
    # Subtle horizontal perspective paving lines
    for py in (164, 178, 196, 218, 244):
        c[py:py+2, :] = NIGHT_DEEP
    for py, step in ((154, 28), (166, 36), (180, 44), (198, 56)):
        for px in range(0, w, step):
            c[py:py+12, px:px+2] = NIGHT_DEEP

    # Subtle green lantern pool of light on ground
    c[160:192, 185:270] = WALL_MID

    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(c, "RGBA").save(out_path, "PNG")


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[2]
    make_tileset(root / "game/assets/tilesets/kontrakan_tiles.png")
    make_pak_joko_sprite(root / "game/assets/sprites/npc_pak_joko_idle.png")
    make_battle_bg(root / "game/assets/tilesets/battle_bg_gang.png")
    print("Generated upgraded Kontrakan tiles, Pak Joko human sprite, and Battle Arena backdrop!")

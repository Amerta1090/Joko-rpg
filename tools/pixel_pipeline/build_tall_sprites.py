#!/usr/bin/env python3
"""
Tall 32x48 Heroic 16-Bit JRPG Character Sprites (Octopath / Chrono Trigger / Sea of Stars proportions)
+ Custom 16-Bit Pixel Art Title Emblem Banner for The Legends of Joko Kanthil.
Strictly palette-locked, zero mixels, rich hair volume, expressive silhouettes & dynamic stride!
"""

from pathlib import Path
import numpy as np
from PIL import Image

OUTLINE = (24, 20, 37, 255)         # #181425
NIGHT_DEEP = (38, 43, 68, 255)      # #262b44
SLATE_DARK = (58, 68, 102, 255)     # #3a4466
SLATE_MID = (90, 105, 136, 255)     # #5a6988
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
BLUE = (18, 78, 137, 255)           # #124e89
CYAN = (0, 153, 219, 255)           # #0099db
PURPLE = (104, 56, 108, 255)        # #68386c
PURPLE_HI = (181, 80, 136, 255)     # #b55088
SKIN_HI = (234, 212, 170, 255)      # #ead4aa
SKIN = (232, 183, 150, 255)         # #e8b796
SKIN_SH = (194, 133, 105, 255)      # #c28569
SKIN_DEEP = (140, 82, 60, 255)      # #8c523c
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


def draw_tall_hero(
    style: str,
    step: int = 0,  # 0=idle, 1=stride A, 2=stride B
) -> Image.Image:
    """
    32x48 Tall Heroic JRPG Sprite (Octopath / Chrono Trigger proportions):
    - Distinct expressive head & hair volume (y: 4..19)
    - Detailed layered jacket/shirt/tunic with folds & collar (y: 20..34)
    - Long readable legs & sneakers with dynamic walk stride (y: 34..46)
    """
    c = np.zeros((48, 32, 4), dtype=np.uint8)
    bob = -1 if step in (1, 2) else 0

    def rect(x0: int, y0: int, x1: int, y1: int, col: tuple) -> None:
        c[max(0, y0):min(48, y1), max(0, x0):min(32, x1)] = col

    # --- 1. HEAD & FACE (expressive 3/4-inspired front view, x: 10..22, y: 7..19) ---
    s_hi = SKIN if style == "agung" else SKIN_HI
    s_mid = SKIN_SH if style == "agung" else SKIN
    s_sh = SKIN_DEEP if style == "agung" else SKIN_SH
    rect(10, 8 + bob, 22, 18 + bob, s_mid)
    rect(11, 18 + bob, 21, 19 + bob, s_sh)     # tapered jawline (not a square box!)
    rect(12, 19 + bob, 20, 20 + bob, s_sh)     # chin
    rect(11, 8 + bob, 18, 11 + bob, s_hi)      # forehead highlight
    rect(20, 10 + bob, 22, 17 + bob, s_sh)     # right cheek depth shadow
    # Ears
    rect(9, 12 + bob, 10, 15 + bob, s_sh)
    rect(22, 12 + bob, 23, 15 + bob, s_sh)

    # --- 2. CHARACTER-SPECIFIC HAIR / HEADGEAR & EXPRESSION ---
    if style == "majid":
        # Tousled parted hero hair + signature glasses!
        rect(9, 4 + bob, 23, 9 + bob, NIGHT_DEEP)
        rect(10, 3 + bob, 21, 6 + bob, NIGHT_DEEP)
        rect(11, 4 + bob, 17, 6 + bob, SLATE_DARK)
        rect(8, 6 + bob, 11, 12 + bob, NIGHT_DEEP)
        rect(21, 6 + bob, 24, 12 + bob, NIGHT_DEEP)
        rect(11, 8 + bob, 14, 10 + bob, NIGHT_DEEP)
        rect(17, 8 + bob, 20, 10 + bob, NIGHT_DEEP)
        # Signature rectangular dark glasses!
        rect(11, 11 + bob, 15, 15 + bob, OUTLINE)
        rect(17, 11 + bob, 21, 15 + bob, OUTLINE)
        rect(15, 12 + bob, 17, 13 + bob, OUTLINE)
        rect(12, 12 + bob, 14, 14 + bob, SKIN_HI)
        rect(18, 12 + bob, 20, 14 + bob, SKIN_HI)
        c[13 + bob, 13] = OUTLINE
        c[13 + bob, 19] = OUTLINE
        rect(14, 16 + bob, 18, 17 + bob, SKIN_DEEP)
        c[16 + bob, 15] = WHITE
        c[16 + bob, 16] = WHITE

    elif style == "khoirul":
        # Signature White Baseball Cap + Round Glasses!
        rect(9, 3 + bob, 23, 8 + bob, WHITE)
        rect(10, 2 + bob, 22, 5 + bob, WHITE)
        rect(18, 4 + bob, 23, 8 + bob, GRAY_LIGHT)
        rect(8, 7 + bob, 25, 9 + bob, GRAY_LIGHT)   # long cap visor brim
        rect(9, 8 + bob, 24, 9 + bob, GRAY_MID)
        # Back hair peeking under cap
        rect(9, 9 + bob, 11, 13 + bob, NIGHT_DEEP)
        rect(21, 9 + bob, 23, 13 + bob, NIGHT_DEEP)
        # Glasses frames + calm alert eyes
        rect(11, 11 + bob, 15, 15 + bob, SLATE_DARK)
        rect(17, 11 + bob, 21, 15 + bob, SLATE_DARK)
        rect(15, 12 + bob, 17, 13 + bob, SLATE_DARK)
        rect(12, 12 + bob, 14, 14 + bob, SKIN_HI)
        rect(18, 12 + bob, 20, 14 + bob, SKIN_HI)
        c[13 + bob, 13] = OUTLINE
        c[13 + bob, 19] = OUTLINE
        rect(14, 16 + bob, 18, 17 + bob, SKIN_DEEP)

    elif style == "aan":
        # Sharp center-parted hair + stoic serious brows!
        rect(9, 4 + bob, 23, 9 + bob, NIGHT_DEEP)
        rect(11, 3 + bob, 21, 6 + bob, SLATE_DARK)
        rect(8, 6 + bob, 11, 14 + bob, NIGHT_DEEP)
        rect(21, 6 + bob, 24, 14 + bob, NIGHT_DEEP)
        # Clean center part V-gap
        rect(15, 7 + bob, 17, 10 + bob, SKIN_HI)
        # Serious furrowed brows + sharp eyes + deadpan mouth
        rect(11, 11 + bob, 15, 12 + bob, OUTLINE)
        rect(17, 11 + bob, 21, 12 + bob, OUTLINE)
        rect(12, 12 + bob, 14, 14 + bob, OUTLINE)
        rect(18, 12 + bob, 20, 14 + bob, OUTLINE)
        c[12 + bob, 12] = WHITE
        c[12 + bob, 18] = WHITE
        rect(14, 16 + bob, 18, 17 + bob, SKIN_DEEP)

    elif style == "agung":
        # Masculine short-medium messy center-part hair (stops at ear level!) + tan skin + stache & wide grin!
        rect(9, 4 + bob, 23, 9 + bob, NIGHT_DEEP)
        rect(10, 3 + bob, 22, 5 + bob, SLATE_DARK)
        rect(8, 6 + bob, 10, 12 + bob, NIGHT_DEEP)    # masculine short sides (no bob!)
        rect(22, 6 + bob, 24, 12 + bob, NIGHT_DEEP)
        rect(15, 7 + bob, 17, 10 + bob, s_hi)
        # Mischievous eyes + mustache + wide white toothy grin!
        rect(12, 12 + bob, 14, 14 + bob, OUTLINE)
        rect(18, 12 + bob, 20, 14 + bob, OUTLINE)
        c[12 + bob, 12] = WHITE
        c[12 + bob, 18] = WHITE
        rect(13, 15 + bob, 19, 16 + bob, OUTLINE)     # clear mustache
        rect(13, 16 + bob, 19, 18 + bob, WHITE)       # big cheeky grin!

    elif style == "pak_joko":
        # Stern slicked-back dark hair + sharp brows + thin Pak RT mustache!
        rect(10, 4 + bob, 22, 8 + bob, NIGHT_DEEP)
        rect(11, 4 + bob, 20, 6 + bob, SLATE_DARK)
        rect(9, 7 + bob, 11, 12 + bob, NIGHT_DEEP)
        rect(21, 7 + bob, 23, 12 + bob, NIGHT_DEEP)
        rect(11, 11 + bob, 15, 12 + bob, OUTLINE)
        rect(17, 11 + bob, 21, 12 + bob, OUTLINE)
        rect(12, 12 + bob, 14, 14 + bob, OUTLINE)
        rect(18, 12 + bob, 20, 14 + bob, OUTLINE)
        rect(13, 15 + bob, 19, 16 + bob, OUTLINE)    # signature mustache!
        rect(14, 17 + bob, 18, 18 + bob, SKIN_DEEP)

    elif style == "bu_emma":
        # Neat draped purple hijab with highlights & warm motherly smile
        rect(8, 3 + bob, 24, 21 + bob, PURPLE)
        rect(10, 4 + bob, 20, 7 + bob, PURPLE_HI)
        rect(11, 8 + bob, 21, 18 + bob, SKIN)
        rect(12, 17 + bob, 20, 18 + bob, SKIN_SH)
        rect(12, 12 + bob, 14, 14 + bob, OUTLINE)
        rect(18, 12 + bob, 20, 14 + bob, OUTLINE)
        c[12 + bob, 12] = WHITE
        c[12 + bob, 18] = WHITE
        rect(14, 15 + bob, 18, 16 + bob, SKIN_DEEP)

    # --- 3. NECK & LAYERED OUTFIT / TORSO (x: 9..23, y: 20..34) ---
    rect(14, 19 + bob, 18, 21 + bob, SKIN_SH)
    la = 21 + bob + (-1 if step == 2 else (1 if step == 1 else 0))
    ra = 21 + bob + (-1 if step == 1 else (1 if step == 2 else 0))

    if style == "majid":
        # Iconic Black-and-Gold Varsity Jacket open over White T-Shirt!
        rect(9, 20 + bob, 23, 34 + bob, NIGHT_DEEP)
        rect(10, 21 + bob, 13, 33 + bob, SLATE_DARK)   # left jacket sheen
        rect(13, 21 + bob, 19, 34 + bob, WHITE)        # white inner tee
        rect(17, 22 + bob, 19, 34 + bob, GRAY_LIGHT)   # inner tee fold shadow
        rect(12, 20 + bob, 13, 34 + bob, GOLD)         # gold varsity trim!
        rect(19, 20 + bob, 20, 34 + bob, GOLD)
        rect(9, 33 + bob, 23, 34 + bob, GOLD)          # gold hem cuff
        # Arms w/ gold shoulder stripes
        rect(6, la, 9, la + 10, NIGHT_DEEP)
        rect(7, la, 8, la + 3, GOLD)
        rect(23, ra, 26, ra + 10, OUTLINE)
        rect(24, ra, 25, ra + 3, GOLD)
        rect(6, la + 9, 9, la + 12, SKIN)
        rect(23, ra + 9, 26, ra + 12, SKIN_SH)

    elif style == "khoirul":
        # Light Gray Runner Sweater + Athletic Crossbody Strap!
        rect(9, 20 + bob, 23, 34 + bob, GRAY_LIGHT)
        rect(10, 21 + bob, 16, 26 + bob, WHITE)
        rect(19, 22 + bob, 23, 34 + bob, GRAY_MID)
        rect(9, 32 + bob, 23, 34 + bob, GRAY_MID)
        # Diagonal runner strap
        for k in range(11):
            rect(10 + k, 21 + k + bob, 12 + k, 23 + k + bob, WOOD_DARK)
        rect(6, la, 9, la + 10, GRAY_LIGHT)
        rect(23, ra, 26, ra + 10, GRAY_MID)
        rect(6, la + 9, 9, la + 12, SKIN)
        rect(23, ra + 9, 26, ra + 12, SKIN_SH)

    elif style == "aan":
        # Clean Fitted Black T-Shirt + Wristwatch + Stoic Folded-Ready Arms!
        rect(9, 20 + bob, 23, 34 + bob, NIGHT_DEEP)
        rect(10, 21 + bob, 17, 27 + bob, SLATE_DARK)
        rect(19, 22 + bob, 23, 34 + bob, OUTLINE)
        rect(13, 20 + bob, 19, 22 + bob, OUTLINE)      # crew collar
        rect(6, la, 9, la + 5, NIGHT_DEEP)             # short sleeves!
        rect(23, ra, 26, ra + 5, OUTLINE)
        rect(6, la + 5, 9, la + 12, SKIN)
        rect(23, ra + 5, 26, ra + 12, SKIN_SH)
        rect(6, la + 8, 9, la + 10, GRAY_LIGHT)        # wristwatch!

    elif style == "agung":
        # Black Graphic T-Shirt (with red Himpunan emblem!) + Tan Arms
        rect(9, 20 + bob, 23, 34 + bob, NIGHT_DEEP)
        rect(10, 21 + bob, 17, 26 + bob, SLATE_DARK)
        rect(19, 22 + bob, 23, 34 + bob, OUTLINE)
        rect(16, 24 + bob, 20, 28 + bob, RED)          # iconic red chest print!
        rect(17, 25 + bob, 19, 27 + bob, YELLOW)
        rect(6, la, 9, la + 6, NIGHT_DEEP)
        rect(23, ra, 26, ra + 6, OUTLINE)
        rect(6, la + 6, 9, la + 12, s_mid)
        rect(23, ra + 6, 26, ra + 12, s_sh)

    elif style == "pak_joko":
        # Dark Javanese Warden Coat + Gold Clasp + Glowing Eerie Green Lantern!
        rect(8, 20 + bob, 24, 36 + bob, ROOF_DARK)
        rect(10, 21 + bob, 16, 34 + bob, WOOD_DARK)
        rect(15, 20 + bob, 17, 36 + bob, NIGHT_DEEP)   # center placket
        rect(15, 23 + bob, 17, 25 + bob, GOLD)         # warden clasp
        rect(15, 28 + bob, 17, 30 + bob, GOLD)
        rect(6, la, 8, la + 10, ROOF_DARK)
        rect(24, ra, 26, ra + 10, OUTLINE)
        rect(6, la + 9, 8, la + 12, SKIN)
        rect(24, ra + 9, 26, ra + 12, SKIN_SH)
        # Eerie glowing green lantern held in right hand!
        rect(25, ra + 8, 30, ra + 16, SLATE_DARK)
        rect(26, ra + 9, 29, ra + 15, NEON)
        rect(27, ra + 11, 28, ra + 13, WHITE)

    elif style == "bu_emma":
        # Modest Purple Tunic with Gold Batik Center Trim
        rect(9, 20 + bob, 23, 38 + bob, PURPLE)
        rect(10, 21 + bob, 14, 36 + bob, PURPLE_HI)
        rect(15, 21 + bob, 17, 38 + bob, GOLD)
        rect(6, la, 9, la + 10, PURPLE)
        rect(23, ra, 26, ra + 10, ROOF_DARK)
        rect(6, la + 9, 9, la + 12, SKIN)
        rect(23, ra + 9, 26, ra + 12, SKIN_SH)

    # --- 4. LONG LEGS & SNEAKERS WITH DYNAMIC STRIDE (y: 34..46) ---
    pants_col = NIGHT_DEEP if style in ("pak_joko", "aan") else SLATE_DARK
    pants_sh = OUTLINE if style in ("pak_joko", "aan") else NIGHT_DEEP
    if style != "bu_emma":
        rect(10, 34 + bob, 15, 42 + bob, pants_col)
        rect(17, 34 + bob, 22, 42 + bob, pants_sh)
    else:
        rect(10, 38 + bob, 22, 43 + bob, NIGHT_DEEP)

    lf = 41 if step == 1 else 43
    rf = 41 if step == 2 else 43
    shoe_col = RED if style == "khoirul" else WOOD_DARK
    rect(9, lf, 15, lf + 4, shoe_col)
    rect(9, lf + 3, 15, lf + 4, WHITE)      # crisp sneaker sole
    rect(17, rf, 23, rf + 4, shoe_col)
    rect(17, rf + 3, 23, rf + 4, WHITE)

    return outline_pass(c)


def draw_title_emblem(out_path: Path) -> None:
    """
    240x56 Ornate 16-Bit Pixel Art Title Crest (Medieval Shield + Eerie Lantern + Gold Ribbon)
    for the 10/10 Live 2.5D Diorama Title Screen!
    """
    w, h = 240, 56
    c = np.zeros((h, w, 4), dtype=np.uint8)

    # Ornate dark indigo banner ribbon with notched ends
    c[10:46, 16:224] = NIGHT_DEEP
    c[12:44, 18:222] = OUTLINE
    # Gold double border & corner rivets
    c[10:12, 16:224] = GOLD
    c[44:46, 16:224] = GOLD
    c[10:46, 16:18] = GOLD
    c[10:46, 222:224] = GOLD
    c[12:14, 18:222] = WOOD_MID
    c[42:44, 18:222] = WOOD_DARK
    # Swallowtail banner wings on left & right
    for y in range(14, 42):
        indent = abs(y - 28) // 2
        c[y, 4 + indent:16] = DARK_RED
        c[y, 224:236 - indent] = DARK_RED
        if y in (14, 41):
            c[y, 4 + indent:16] = GOLD
            c[y, 224:236 - indent] = GOLD

    # Top central crest medallion (glowing Pak Joko lantern jewel + gold crown!)
    c[2:14, 108:132] = OUTLINE
    c[3:13, 110:130] = GOLD
    c[5:11, 115:125] = OUTLINE
    c[6:10, 116:124] = NEON
    c[7:9, 118:122] = WHITE

    # Corner gold diamond studs
    for cy, cx in ((14, 22), (14, 218), (41, 22), (41, 218)):
        c[cy - 1:cy + 2, cx - 1:cx + 2] = YELLOW

    out_path.parent.mkdir(parents=True, exist_ok=True)
    outline_pass(c).save(out_path, "PNG")
    print(f"Generated Title Emblem: {out_path}")


def main() -> None:
    root = Path(__file__).resolve().parents[2]
    spr_dir = root / "game/assets/sprites"
    spr_dir.mkdir(parents=True, exist_ok=True)

    for name in ("majid", "khoirul", "aan", "agung"):
        for step, suf in ((0, "idle"), (1, "walk1"), (2, "walk2")):
            draw_tall_hero(name, step=step).save(spr_dir / f"mc_{name}_{suf}.png", "PNG")
    draw_tall_hero("bu_emma", step=0).save(spr_dir / "npc_bu_emma_idle.png", "PNG")
    draw_tall_hero("pak_joko", step=0).save(spr_dir / "npc_pak_joko_idle.png", "PNG")
    draw_title_emblem(root / "game/assets/tilesets/title_emblem.png")
    print("Generated all tall 32x48 protagonist sprites & Title Emblem!")


if __name__ == "__main__":
    main()

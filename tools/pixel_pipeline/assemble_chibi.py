#!/usr/bin/env python3
"""
Modular 16x24 chibi sprite assembler for the 4 MCs (idle + 2 walk frames),
plus Pak Joko and The Dawn Bell Peddler (Tukang Sayur) enemy sprites.
All colors strictly from tools/pixel_pipeline/palette.json.
"""

from pathlib import Path
import numpy as np
from PIL import Image

OUTLINE = (24, 20, 37, 255)      # #181425
SKIN = (232, 183, 150, 255)      # #e8b796
SKIN_SHADE = (194, 133, 105, 255)# #c28569
HAIR_DARK = (38, 43, 68, 255)    # #262b44
DARK_GRAY = (58, 68, 102, 255)   # #3a4466
MID_GRAY = (139, 155, 180, 255)  # #8b9bb4
LIGHT_GRAY = (192, 203, 220, 255)# #c0cbdc
WHITE = (255, 255, 255, 255)     # #ffffff
GOLD = (254, 174, 52, 255)       # #feae34
RED = (228, 59, 68, 255)         # #e43b44
GREEN = (99, 199, 77, 255)       # #63c74d
DARK_GREEN = (62, 137, 72, 255)  # #3e8948
NEON = (200, 255, 82, 255)       # #c8ff52
BROWN = (115, 62, 57, 255)       # #733e39
GLASSES = (90, 105, 136, 255)    # #5a6988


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


def draw_mc(
    shirt: tuple,
    accent: tuple | None = None,
    cap: bool = False,
    glasses: bool = False,
    long_hair: bool = False,
    varsity: bool = False,
    smile: bool = False,
    step: int = 0,  # 0=idle, 1=left foot up, 2=right foot up
) -> Image.Image:
    c = np.zeros((24, 16, 4), dtype=np.uint8)
    bob = -1 if step in (1, 2) else 0

    def rect(x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
        c[max(0, y0):min(24, y1), max(0, x0):min(16, x1)] = color

    # Head base
    rect(4, 3 + bob, 12, 11 + bob, SKIN)
    rect(4, 10 + bob, 12, 11 + bob, SKIN_SHADE)

    if cap:
        rect(4, 2 + bob, 12, 5 + bob, WHITE)
        rect(3, 4 + bob, 13, 5 + bob, LIGHT_GRAY)
    else:
        rect(4, 2 + bob, 12, 5 + bob, HAIR_DARK)
        rect(3, 3 + bob, 5, 7 + bob, HAIR_DARK)
        rect(11, 3 + bob, 13, 7 + bob, HAIR_DARK)
        c[4 + bob, 7] = SKIN
        c[4 + bob, 8] = SKIN
        if long_hair:
            rect(3, 6 + bob, 4, 10 + bob, HAIR_DARK)
            rect(12, 6 + bob, 13, 10 + bob, HAIR_DARK)

    # Eyes
    c[7 + bob, 6] = OUTLINE
    c[7 + bob, 9] = OUTLINE
    if glasses:
        rect(5, 6 + bob, 8, 9 + bob, GLASSES)
        rect(8, 6 + bob, 11, 9 + bob, GLASSES)
        c[7 + bob, 6] = OUTLINE
        c[7 + bob, 9] = OUTLINE
        c[7 + bob, 7] = SKIN
        c[7 + bob, 8] = SKIN
        c[6 + bob, 6] = LIGHT_GRAY
        c[6 + bob, 9] = LIGHT_GRAY

    # Mouth
    if smile:
        c[9 + bob, 7] = WHITE
        c[9 + bob, 8] = WHITE
    else:
        c[9 + bob, 7] = BROWN
        c[9 + bob, 8] = BROWN

    # Torso & swinging arms
    rect(4, 11 + bob, 12, 18 + bob, shirt)
    left_arm_y = 12 + bob + (-1 if step == 2 else (1 if step == 1 else 0))
    right_arm_y = 12 + bob + (-1 if step == 1 else (1 if step == 2 else 0))
    rect(3, left_arm_y, 4, left_arm_y + 5, shirt)
    rect(12, right_arm_y, 13, right_arm_y + 5, shirt)
    c[min(22, left_arm_y + 5), 3] = SKIN
    c[min(22, right_arm_y + 5), 12] = SKIN

    if varsity:
        rect(6, 11 + bob, 10, 18 + bob, WHITE)
        rect(5, 11 + bob, 6, 18 + bob, GOLD)
        rect(10, 11 + bob, 11, 18 + bob, GOLD)
    elif accent is not None:
        rect(9, 13 + bob, 11, 15 + bob, accent)

    # Pants & alternating stride shoes
    rect(4, 18 + bob, 12, 21 + bob, DARK_GRAY)
    c[20 + bob, 7] = 0
    c[20 + bob, 8] = 0
    left_foot_y = 20 if step == 1 else 21
    right_foot_y = 20 if step == 2 else 21
    rect(4, left_foot_y, 7, left_foot_y + 2, BROWN)
    rect(9, right_foot_y, 12, right_foot_y + 2, BROWN)
    return outline_pass(c)


def draw_tukang_sayur() -> Image.Image:
    """32x32 battle/overworld sprite for The Dawn Bell Peddler (Tukang Sayur)."""
    c = np.zeros((32, 32, 4), dtype=np.uint8)

    def rect(x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
        c[y0:y1, x0:x1] = color

    # Rider cap & head
    rect(11, 4, 21, 8, RED)
    rect(12, 8, 20, 14, SKIN)
    c[10, 14] = OUTLINE
    c[10, 18] = OUTLINE
    rect(11, 14, 21, 21, DARK_GREEN)  # jacket
    # Vegetable baskets on both sides of motorbike
    rect(3, 14, 11, 23, BROWN)
    rect(4, 12, 10, 15, GREEN)        # veggies!
    rect(21, 14, 29, 23, BROWN)
    rect(22, 12, 28, 15, GREEN)
    rect(23, 13, 25, 15, RED)         # chili/tomato
    # Motorbike body & loud bell
    rect(10, 21, 22, 27, DARK_GRAY)
    rect(13, 25, 19, 30, OUTLINE)     # wheel
    rect(15, 27, 17, 29, LIGHT_GRAY)
    rect(14, 16, 18, 19, GOLD)        # THE CURSED BELL!
    return outline_pass(c)


def draw_enemy_blob(primary: tuple, eye_color: tuple, lantern: bool = False) -> Image.Image:
    """32x32 crisp retro enemy sprite."""
    c = np.zeros((32, 32, 4), dtype=np.uint8)

    def rect(x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
        c[y0:y1, x0:x1] = color

    if lantern:
        # Bayangan Lampu RT (floating haunted lantern)
        rect(11, 4, 21, 8, DARK_GRAY)
        rect(9, 8, 23, 22, primary)
        rect(12, 10, 20, 20, NEON)
        rect(14, 13, 16, 16, OUTLINE)
        rect(17, 13, 19, 16, OUTLINE)
        rect(11, 22, 21, 25, DARK_GRAY)
    else:
        # Kucing Garong Gang
        rect(8, 11, 24, 26, primary)
        rect(8, 7, 12, 12, primary)   # left ear
        rect(20, 7, 24, 12, primary)  # right ear
        rect(11, 15, 14, 18, eye_color)
        rect(18, 15, 21, 18, eye_color)
        c[16, 12] = OUTLINE
        c[16, 19] = OUTLINE
        rect(14, 20, 18, 22, WHITE)   # fangs
        rect(24, 16, 28, 24, primary) # tail
    return outline_pass(c)


def main() -> None:
    out_dir = Path(__file__).resolve().parents[2] / "game" / "assets" / "sprites"
    out_dir.mkdir(parents=True, exist_ok=True)

    roster = {
        "majid": dict(shirt=HAIR_DARK, varsity=True),
        "khoirul": dict(shirt=LIGHT_GRAY, cap=True, glasses=True),
        "aan": dict(shirt=HAIR_DARK),
        "agung": dict(shirt=HAIR_DARK, accent=RED, long_hair=True, smile=True),
    }
    for name, kwargs in roster.items():
        for step, suffix in ((0, "idle"), (1, "walk1"), (2, "walk2")):
            path = out_dir / f"mc_{name}_{suffix}.png"
            draw_mc(**kwargs, step=step).save(path, "PNG")
            print(f"Generated: {path.name}")

    draw_tukang_sayur().save(out_dir / "enemy_tukang_sayur.png", "PNG")
    draw_enemy_blob(DARK_GRAY, GOLD, lantern=False).save(out_dir / "enemy_kucing_garong.png", "PNG")
    draw_enemy_blob(HAIR_DARK, NEON, lantern=True).save(out_dir / "enemy_lampu_rt.png", "PNG")
    print("Generated enemy battle sprites.")


if __name__ == "__main__":
    main()

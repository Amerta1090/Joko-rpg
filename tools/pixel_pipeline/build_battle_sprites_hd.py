#!/usr/bin/env python3
"""
Dedicated High-Detail 48x64 Side-View JRPG Battle Sprites (Octopath / Chrono Trigger quality)
with 6 frames per MC: idle1, idle2, attack, cast, hurt, victory!
Plus 48x32 Summon Bike sprites (Jeremy MTB & Handoko Basket Cruiser) and slash VFX.
All characters face LEFT (ready to strike enemies on the left!).
Strictly Master Palette, zero mixels.
"""

from pathlib import Path
import numpy as np
from PIL import Image

OUTLINE = (24, 20, 37, 255)
NIGHT_DEEP = (38, 43, 68, 255)
SLATE_DARK = (58, 68, 102, 255)
SLATE_MID = (90, 105, 136, 255)
GRAY_MID = (139, 155, 180, 255)
GRAY_LIGHT = (192, 203, 220, 255)
WHITE = (255, 255, 255, 255)
CREAM = (234, 212, 170, 255)
WOOD_LIGHT = (228, 166, 114, 255)
WOOD_MID = (184, 111, 80, 255)
WOOD_DARK = (115, 62, 57, 255)
RED = (228, 59, 68, 255)
GOLD = (254, 174, 52, 255)
YELLOW = (254, 231, 97, 255)
BLUE = (18, 78, 137, 255)
CYAN = (0, 153, 219, 255)
SKY = (44, 232, 245, 255)
SKIN_HI = (234, 212, 170, 255)
SKIN = (232, 183, 150, 255)
SKIN_SH = (194, 133, 105, 255)
SKIN_DEEP = (140, 82, 60, 255)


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


def draw_battle_hero(style: str, pose: str) -> Image.Image:
    """
    48x64 HD Battle Sprite facing LEFT in dynamic side-3/4 combat stance!
    Poses: idle1, idle2, attack, cast, hurt, victory
    """
    c = np.zeros((64, 48, 4), dtype=np.uint8)

    # Pose offsets (dynamic silhouette changes per animation state!)
    lean_x = -4 if pose == "attack" else (4 if pose == "hurt" else 0)
    bob_y = 2 if pose == "idle2" else (-2 if pose == "victory" else (1 if pose == "attack" else 0))

    def rect(x0: int, y0: int, x1: int, y1: int, col: tuple) -> None:
        c[max(0, y0):min(64, y1), max(0, x0):min(48, x1)] = col

    s_hi = SKIN if style == "agung" else SKIN_HI
    s_mid = SKIN_SH if style == "agung" else SKIN
    s_sh = SKIN_DEEP if style == "agung" else SKIN_SH

    hx = 17 + lean_x
    hy = 10 + bob_y

    # --- 1. HEAD (3/4 profile facing LEFT, 15x16 px) ---
    rect(hx, hy + 2, hx + 14, hy + 15, s_mid)
    rect(hx + 1, hy + 15, hx + 13, hy + 17, s_sh)     # jawline
    rect(hx + 1, hy + 3, hx + 8, hy + 7, s_hi)       # forehead light
    rect(hx + 11, hy + 4, hx + 14, hy + 15, s_sh)    # back cheek shadow
    rect(hx + 13, hy + 8, hx + 15, hy + 12, s_sh)    # ear

    # --- 2. HAIR / CAP / GLASSES / EXPRESSION ---
    if style == "majid":
        rect(hx - 1, hy - 2, hx + 15, hy + 5, NIGHT_DEEP)
        rect(hx + 1, hy - 3, hx + 13, hy + 1, SLATE_DARK)
        rect(hx + 11, hy + 2, hx + 16, hy + 11, NIGHT_DEEP)
        rect(hx - 1, hy + 3, hx + 3, hy + 7, NIGHT_DEEP)
        # Crisp glasses facing left
        rect(hx + 1, hy + 7, hx + 6, hy + 11, OUTLINE)
        rect(hx + 7, hy + 7, hx + 12, hy + 11, OUTLINE)
        rect(hx + 6, hy + 8, hx + 7, hy + 9, OUTLINE)
        rect(hx + 2, hy + 8, hx + 5, hy + 10, s_hi)
        rect(hx + 8, hy + 8, hx + 11, hy + 10, s_hi)
        c[hy + 9, hx + 3] = OUTLINE
        c[hy + 9, hx + 9] = OUTLINE
    elif style == "khoirul":
        # White runner cap with visor pointing LEFT!
        rect(hx - 4, hy + 2, hx + 14, hy + 5, GRAY_LIGHT)  # visor forward left!
        rect(hx - 3, hy + 4, hx + 13, hy + 5, GRAY_MID)
        rect(hx, hy - 3, hx + 14, hy + 3, WHITE)
        rect(hx + 11, hy + 4, hx + 15, hy + 10, NIGHT_DEEP)
        # Glasses
        rect(hx + 1, hy + 7, hx + 6, hy + 11, SLATE_DARK)
        rect(hx + 7, hy + 7, hx + 12, hy + 11, SLATE_DARK)
        rect(hx + 2, hy + 8, hx + 5, hy + 10, s_hi)
        rect(hx + 8, hy + 8, hx + 11, hy + 10, s_hi)
        c[hy + 9, hx + 3] = OUTLINE
        c[hy + 9, hx + 9] = OUTLINE
    elif style == "aan":
        rect(hx - 1, hy - 2, hx + 15, hy + 5, NIGHT_DEEP)
        rect(hx + 2, hy - 3, hx + 12, hy + 1, SLATE_DARK)
        rect(hx + 11, hy + 3, hx + 16, hy + 12, NIGHT_DEEP)
        rect(hx + 5, hy + 2, hx + 7, hy + 5, s_hi)  # center part
        # Determined eyebrows & sharp eyes
        rect(hx + 1, hy + 6, hx + 6, hy + 7, OUTLINE)
        rect(hx + 7, hy + 6, hx + 12, hy + 7, OUTLINE)
        rect(hx + 2, hy + 8, hx + 4, hy + 10, OUTLINE)
        rect(hx + 8, hy + 8, hx + 10, hy + 10, OUTLINE)
        c[hy + 8, hx + 2] = WHITE
        c[hy + 8, hx + 8] = WHITE
    elif style == "agung":
        rect(hx - 1, hy - 2, hx + 15, hy + 5, NIGHT_DEEP)
        rect(hx + 1, hy - 3, hx + 13, hy + 1, SLATE_DARK)
        rect(hx + 11, hy + 3, hx + 15, hy + 11, NIGHT_DEEP)
        rect(hx + 2, hy + 8, hx + 4, hy + 10, OUTLINE)
        rect(hx + 8, hy + 8, hx + 10, hy + 10, OUTLINE)
        c[hy + 8, hx + 2] = WHITE
        c[hy + 8, hx + 8] = WHITE
        rect(hx + 3, hy + 12, hx + 10, hy + 13, OUTLINE)  # stache

    # Mouth per pose
    if pose == "hurt":
        rect(hx + 4, hy + 13, hx + 9, hy + 15, OUTLINE)
    elif pose in ("attack", "victory") or style == "agung":
        rect(hx + 3, hy + 13, hx + 9, hy + 15, WHITE)
    else:
        rect(hx + 4, hy + 13, hx + 8, hy + 14, SKIN_DEEP)

    # --- 3. TORSO & HEROIC OUTFIT (y: 27..45) ---
    tx = 16 + lean_x
    ty = 27 + bob_y
    rect(tx + 5, ty - 1, tx + 10, ty + 2, s_sh)  # neck

    if style == "majid":
        rect(tx, ty + 1, tx + 16, ty + 18, NIGHT_DEEP)
        rect(tx + 2, ty + 2, tx + 9, ty + 17, WHITE)       # white tee
        rect(tx + 1, ty + 1, tx + 3, ty + 18, GOLD)        # varsity gold trim
        rect(tx + 9, ty + 1, tx + 11, ty + 18, GOLD)
        rect(tx, ty + 17, tx + 16, ty + 19, GOLD)
    elif style == "khoirul":
        rect(tx, ty + 1, tx + 16, ty + 18, GRAY_LIGHT)
        rect(tx + 1, ty + 2, tx + 8, ty + 10, WHITE)
        rect(tx + 11, ty + 3, tx + 16, ty + 18, GRAY_MID)
        for k in range(12):
            rect(tx + 2 + k, ty + 2 + k, tx + 4 + k, ty + 4 + k, WOOD_DARK)
    elif style == "aan":
        rect(tx, ty + 1, tx + 16, ty + 18, NIGHT_DEEP)
        rect(tx + 1, ty + 2, tx + 9, ty + 10, SLATE_DARK)
        rect(tx + 12, ty + 3, tx + 16, ty + 18, OUTLINE)
    elif style == "agung":
        rect(tx, ty + 1, tx + 16, ty + 18, NIGHT_DEEP)
        rect(tx + 1, ty + 2, tx + 9, ty + 9, SLATE_DARK)
        rect(tx + 3, ty + 6, tx + 8, ty + 11, RED)         # red Himpunan chest print
        rect(tx + 4, ty + 7, tx + 7, ty + 10, YELLOW)

    # --- 4. DYNAMIC ARMS PER POSE ---
    sleeve_col = GRAY_LIGHT if style == "khoirul" else NIGHT_DEEP
    if pose == "attack":
        # Forward punching/striking arm extended LEFT + motion streak!
        rect(tx - 11, ty + 4, tx + 2, ty + 9, sleeve_col)
        rect(tx - 13, ty + 4, tx - 9, ty + 9, s_mid)
        rect(tx - 15, ty + 5, tx - 12, ty + 8, YELLOW)     # impact spark on fist!
        rect(tx + 14, ty + 6, tx + 20, ty + 12, sleeve_col)
    elif pose == "cast":
        # Both arms raised channeling Manifestation energy!
        rect(tx - 4, ty - 7, tx + 1, ty + 6, sleeve_col)
        rect(tx - 4, ty - 10, tx + 1, ty - 6, s_mid)
        rect(tx + 15, ty - 7, tx + 20, ty + 6, sleeve_col)
        rect(tx + 15, ty - 10, tx + 20, ty - 6, s_mid)
        # Glowing cast aura orbs above hands!
        orb = SKY if style in ("majid", "khoirul") else (GOLD if style == "aan" else RED)
        rect(tx - 5, ty - 14, tx + 2, ty - 10, orb)
        rect(tx + 14, ty - 14, tx + 21, ty - 10, orb)
    elif pose == "victory":
        # Heroic right-arm fist pump skyward!
        rect(tx - 3, ty - 10, tx + 2, ty + 5, sleeve_col)
        rect(tx - 3, ty - 13, tx + 2, ty - 9, s_mid)
        rect(tx + 15, ty + 5, tx + 19, ty + 14, sleeve_col)
    elif pose == "hurt":
        # Arms flung back in recoil
        rect(tx - 3, ty + 8, tx + 2, ty + 15, sleeve_col)
        rect(tx + 15, ty + 2, tx + 22, ty + 8, sleeve_col)
        rect(tx + 20, ty + 1, tx + 24, ty + 6, s_sh)
    else:
        # Dynamic JRPG battle ready stance (front guard arm forward!)
        arm_drop = 1 if pose == "idle2" else 0
        rect(tx - 5, ty + 4 + arm_drop, tx + 1, ty + 11 + arm_drop, sleeve_col)
        rect(tx - 7, ty + 6 + arm_drop, tx - 3, ty + 11 + arm_drop, s_mid)
        rect(tx + 15, ty + 5 + arm_drop, tx + 19, ty + 14 + arm_drop, sleeve_col)
        rect(tx + 15, ty + 13 + arm_drop, tx + 19, ty + 17 + arm_drop, s_sh)

    # --- 5. WIDE COMBAT STANCE LEGS & SNEAKERS (y: 45..61) ---
    pants_col = NIGHT_DEEP if style == "aan" else SLATE_DARK
    shoe_col = RED if style == "khoirul" else WOOD_DARK
    ly = 45 + (1 if pose == "idle2" else 0)
    # Front leg forward left, back leg braced right (true RPG side stance!)
    l_shift = -3 if pose == "attack" else (2 if pose == "hurt" else 0)
    rect(tx - 1 + l_shift, ly, tx + 6 + l_shift, 58, pants_col)
    rect(tx + 10, ly, tx + 17, 58, NIGHT_DEEP)
    rect(tx - 4 + l_shift, 57, tx + 6 + l_shift, 62, shoe_col)
    rect(tx - 4 + l_shift, 60, tx + 6 + l_shift, 62, WHITE)
    rect(tx + 9, 57, tx + 19, 62, shoe_col)
    rect(tx + 9, 60, tx + 19, 62, WHITE)

    return outline_pass(c)


def draw_summon_bike(is_handoko: bool) -> Image.Image:
    """48x32 crisp Summon Bike sprite facing LEFT with speed-lines for Majid's signature move!"""
    c = np.zeros((32, 48, 4), dtype=np.uint8)
    # Wheels (x: 4..16 and 28..40, y: 17..29)
    for wx in (4, 28):
        c[18:29, wx:wx + 11] = OUTLINE
        c[20:27, wx + 2:wx + 9] = GRAY_LIGHT
        c[22:25, wx + 4:wx + 7] = OUTLINE
    # Frame
    frame_col = CYAN if is_handoko else BLUE
    c[14:19, 10:34] = frame_col
    c[10:18, 12:16] = frame_col     # front fork
    c[11:18, 28:32] = frame_col     # seat tube
    c[9:12, 26:34] = WOOD_DARK      # saddle
    c[7:11, 10:16] = GOLD if not is_handoko else GRAY_LIGHT  # handlebar
    if is_handoko:
        # Iconic Japanese front basket on left!
        c[9:17, 3:11] = GOLD
        c[11:15, 5:9] = WOOD_LIGHT
    else:
        # Mountain bike glowing headlight
        c[10:14, 7:11] = YELLOW
    # Trailing speed streaks on right
    c[12:14, 38:47] = SKY
    c[18:20, 41:47] = YELLOW
    return outline_pass(c)


def main() -> None:
    root = Path(__file__).resolve().parents[2]
    out_dir = root / "game/assets/sprites/battle"
    out_dir.mkdir(parents=True, exist_ok=True)

    for hero in ("majid", "khoirul", "aan", "agung"):
        for pose in ("idle1", "idle2", "attack", "cast", "hurt", "victory"):
            draw_battle_hero(hero, pose).save(out_dir / f"battle_{hero}_{pose}.png", "PNG")
    draw_summon_bike(False).save(out_dir / "vfx_bike_jeremy.png", "PNG")
    draw_summon_bike(True).save(out_dir / "vfx_bike_handoko.png", "PNG")
    print("Generated 24 HD 48x64 battle sprites + Jeremy & Handoko summon bikes!")


if __name__ == "__main__":
    main()

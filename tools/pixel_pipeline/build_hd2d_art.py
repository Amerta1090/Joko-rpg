#!/usr/bin/env python3
"""
HD-2D Pixel Art Texture, Normal Map & Detailed 24x32 Character Sprite Generator.
Uses hue-shifted shading (cool shadows, warm highlights), ordered Bayer 4x4 dithering,
and matching Sobel pixel-art Normal Maps so Godot 4.8 3D lights catch every pixel!
"""

import math
import random
from pathlib import Path
import numpy as np
from PIL import Image

BAYER4 = np.array([
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
], dtype=np.float32) / 16.0

# Master Palette (strictly from palette.json)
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
BRICK_RED = (162, 38, 51, 255)      # #a22633
RED = (228, 59, 68, 255)            # #e43b44
ORANGE = (247, 118, 34, 255)        # #f77622
GOLD = (254, 174, 52, 255)          # #feae34
YELLOW = (254, 231, 97, 255)        # #fee761
GRASS_LIGHT = (99, 199, 77, 255)    # #63c74d
GRASS_MID = (62, 137, 72, 255)      # #3e8948
GRASS_DARK = (38, 92, 66, 255)      # #265c42
GRASS_DEEP = (25, 60, 62, 255)      # #193c3e
BLUE = (18, 78, 137, 255)           # #124e89
CYAN = (0, 153, 219, 255)           # #0099db
PURPLE = (104, 56, 108, 255)        # #68386c
SKIN_HI = (234, 212, 170, 255)      # #ead4aa
SKIN = (232, 183, 150, 255)         # #e8b796
SKIN_SH = (194, 133, 105, 255)      # #c28569
SKIN_DEEP = (140, 82, 60, 255)      # #8c523c
NEON = (200, 255, 82, 255)          # #c8ff52


def height_to_normal(height: np.ndarray, strength: float = 2.4) -> Image.Image:
    """Generates a crisp tangent-space pixel normal map from a heightfield."""
    h, w = height.shape
    dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx = -dx * strength
    ny = -dy * strength
    nz = np.ones_like(height)
    length = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx /= length
    ny /= length
    nz /= length
    rgb = np.zeros((h, w, 3), dtype=np.uint8)
    rgb[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255, 0, 255).astype(np.uint8)
    rgb[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255, 0, 255).astype(np.uint8)
    rgb[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255, 0, 255).astype(np.uint8)
    return Image.fromarray(rgb, "RGB")


def save_tex_pair(out_dir: Path, name: str, rgba: np.ndarray, height: np.ndarray) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba, "RGBA").save(out_dir / f"{name}.png", "PNG")
    height_to_normal(height).save(out_dir / f"{name}_normal.png", "PNG")


def gen_wood_floor(out_dir: Path) -> None:
    """32x32 warm Indonesian plank/terracotta floor with grain & Bayer dithering."""
    rng = random.Random(101)
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.7, dtype=np.float32)
    for y in range(32):
        plank_y = y % 8
        offset = 16 if (y // 8) % 2 == 1 else 0
        for x in range(32):
            px = (x + offset) % 32
            if plank_y == 0 or px == 0:
                rgba[y, x] = WOOD_DARK
                h[y, x] = 0.2
            elif plank_y == 1:
                rgba[y, x] = CREAM if BAYER4[y % 4, x % 4] < 0.45 else WOOD_LIGHT
                h[y, x] = 0.9
            else:
                v = 0.5 + 0.25 * math.sin((x + y * 0.3) * 0.4) + rng.uniform(-0.15, 0.15)
                if v > 0.62 + BAYER4[y % 4, x % 4] * 0.2:
                    rgba[y, x] = WOOD_LIGHT
                elif v < 0.35:
                    rgba[y, x] = WOOD_MID
                else:
                    rgba[y, x] = WOOD_LIGHT if (x + y) % 3 != 0 else WOOD_MID
                h[y, x] = 0.65 + v * 0.15
    save_tex_pair(out_dir, "tex_wood_floor", rgba, h)


def gen_plaster_wall(out_dir: Path) -> None:
    """32x32 Javanese plaster-and-brick wall with dark wood trim & baseboard."""
    rng = random.Random(202)
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.75, dtype=np.float32)
    for y in range(32):
        for x in range(32):
            if y < 3:
                rgba[y, x] = WOOD_DARK if y != 1 else WOOD_MID
                h[y, x] = 0.9
            elif y >= 26:
                rgba[y, x] = ROOF_DARK if y in (26, 31) else WOOD_DARK
                h[y, x] = 0.85
            else:
                # Exposed weathered brick patch in lower-left corner
                in_brick = (14 <= y <= 24 and 4 <= x <= 14)
                if in_brick:
                    by, bx = y % 4, (x + (2 if (y // 4) % 2 else 0)) % 6
                    if by == 0 or bx == 0:
                        rgba[y, x] = WOOD_DARK
                        h[y, x] = 0.35
                    else:
                        rgba[y, x] = BRICK_RED if rng.random() > 0.3 else WOOD_MID
                        h[y, x] = 0.82
                else:
                    noise = rng.uniform(0.0, 1.0)
                    if y < 6 or noise > 0.82:
                        rgba[y, x] = CREAM
                    elif noise < 0.22:
                        rgba[y, x] = WOOD_LIGHT
                        h[y, x] = 0.68
                    else:
                        rgba[y, x] = CREAM if BAYER4[y % 4, x % 4] < 0.7 else WOOD_LIGHT
    save_tex_pair(out_dir, "tex_plaster_wall", rgba, h)


def gen_cobble_alley(out_dir: Path) -> None:
    """32x32 moody wet cobblestone alley street (Jogja gang malam)."""
    rng = random.Random(303)
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.3, dtype=np.float32)
    for y in range(32):
        row = y // 8
        sy = y % 8
        for x in range(32):
            sx = (x + (4 if row % 2 else 0)) % 8
            if sy == 0 or sx == 0:
                rgba[y, x] = OUTLINE
                h[y, x] = 0.1
            elif sy == 1 or sx == 1:
                rgba[y, x] = GRAY_MID if rng.random() > 0.35 else SLATE_MID
                h[y, x] = 0.85
            elif sy == 7 or sx == 7:
                rgba[y, x] = NIGHT_DEEP
                h[y, x] = 0.45
            else:
                rgba[y, x] = SLATE_DARK if BAYER4[y % 4, x % 4] > 0.35 else SLATE_MID
                h[y, x] = 0.72
    save_tex_pair(out_dir, "tex_cobble_alley", rgba, h)


def gen_grass_yard(out_dir: Path) -> None:
    """32x32 lush tropical pixel grass with blade clusters & tiny flowers."""
    rng = random.Random(404)
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.55, dtype=np.float32)
    for y in range(32):
        for x in range(32):
            r = rng.random()
            if r < 0.22:
                rgba[y, x] = GRASS_DARK
                h[y, x] = 0.4
            elif r < 0.72:
                rgba[y, x] = GRASS_MID
                h[y, x] = 0.55
            else:
                rgba[y, x] = GRASS_LIGHT
                h[y, x] = 0.75
    # Add cute pixel grass blades & tiny yellow/white wildflowers
    for fy, fx in ((5, 7), (18, 22), (26, 9)):
        rgba[fy, fx] = YELLOW
        rgba[fy + 1, fx] = GRASS_DARK
        h[fy, fx] = 0.9
    save_tex_pair(out_dir, "tex_grass_yard", rgba, h)


def gen_roof_tile(out_dir: Path) -> None:
    """32x32 Javanese terracotta clay roof tiles (genteng Jogja)."""
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.5, dtype=np.float32)
    for y in range(32):
        ty = y % 8
        for x in range(32):
            tx = (x + (4 if (y // 8) % 2 else 0)) % 8
            if ty == 7 or tx == 0:
                rgba[y, x] = ROOF_DARK
                h[y, x] = 0.2
            elif ty <= 2:
                rgba[y, x] = ORANGE if tx in (2, 3, 4) else WOOD_MID
                h[y, x] = 0.9
            else:
                rgba[y, x] = BRICK_RED if tx in (2, 3, 4, 5) else WOOD_DARK
                h[y, x] = 0.65
    save_tex_pair(out_dir, "tex_roof_tile", rgba, h)


def gen_garage_floor(out_dir: Path) -> None:
    """32x32 concrete garage floor with subtle speckles & seam lines."""
    rng = random.Random(505)
    rgba = np.zeros((32, 32, 4), dtype=np.uint8)
    h = np.full((32, 32), 0.6, dtype=np.float32)
    for y in range(32):
        for x in range(32):
            if y == 0 or x == 0:
                rgba[y, x] = SLATE_DARK
                h[y, x] = 0.25
            else:
                r = rng.random()
                rgba[y, x] = GRAY_LIGHT if r > 0.85 else (SLATE_MID if r < 0.2 else GRAY_MID)
                h[y, x] = 0.6 + (r - 0.5) * 0.15
    save_tex_pair(out_dir, "tex_garage_floor", rgba, h)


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


def draw_hd2d_character(
    shirt_hi: tuple,
    shirt_mid: tuple,
    shirt_sh: tuple,
    pants: tuple = SLATE_DARK,
    cap: bool = False,
    glasses: bool = False,
    long_hair: bool = False,
    varsity: bool = False,
    accent: tuple | None = None,
    smile: bool = False,
    mustache: bool = False,
    hijab: bool = False,
    lantern: bool = False,
    step: int = 0,
) -> Image.Image:
    """Detailed 24x32 Octopath-proportioned pixel sprite with hue-shifted 3-tone shading."""
    c = np.zeros((32, 24, 4), dtype=np.uint8)
    bob = -1 if step in (1, 2) else 0

    def rect(x0: int, y0: int, x1: int, y1: int, col: tuple) -> None:
        c[max(0, y0):min(32, y1), max(0, x0):min(24, x1)] = col

    # Head (x: 7..17, y: 4..14) with 3-tone skin shading
    rect(7, 4 + bob, 17, 14 + bob, SKIN)
    rect(8, 5 + bob, 15, 7 + bob, SKIN_HI)       # forehead highlight
    rect(7, 12 + bob, 17, 14 + bob, SKIN_SH)     # chin shadow
    rect(15, 6 + bob, 17, 13 + bob, SKIN_SH)     # right cheek shadow

    # Hair / Cap / Hijab
    if hijab:
        rect(6, 2 + bob, 18, 15 + bob, PURPLE)
        rect(8, 5 + bob, 16, 13 + bob, SKIN)
        rect(8, 12 + bob, 16, 13 + bob, SKIN_SH)
        rect(7, 3 + bob, 15, 5 + bob, (181, 80, 136, 255))  # highlight
    elif cap:
        rect(6, 2 + bob, 18, 6 + bob, WHITE)
        rect(7, 2 + bob, 15, 4 + bob, WHITE)
        rect(5, 5 + bob, 19, 7 + bob, GRAY_LIGHT)  # cap brim
        rect(6, 6 + bob, 18, 7 + bob, GRAY_MID)
    else:
        rect(6, 2 + bob, 18, 6 + bob, NIGHT_DEEP)
        rect(7, 3 + bob, 15, 5 + bob, SLATE_DARK)  # hair sheen
        rect(5, 4 + bob, 8, 10 + bob, NIGHT_DEEP)
        rect(16, 4 + bob, 19, 10 + bob, NIGHT_DEEP)
        # Center-part forehead gap
        rect(11, 5 + bob, 13, 7 + bob, SKIN_HI)
        if long_hair:
            rect(5, 9 + bob, 7, 14 + bob, NIGHT_DEEP)
            rect(17, 9 + bob, 19, 14 + bob, NIGHT_DEEP)

    # Eyes & brows
    rect(9, 8 + bob, 11, 10 + bob, OUTLINE)
    rect(13, 8 + bob, 15, 10 + bob, OUTLINE)
    c[8 + bob, 9] = WHITE   # eye glint
    c[8 + bob, 13] = WHITE
    if glasses:
        rect(8, 7 + bob, 12, 11 + bob, SLATE_MID)
        rect(12, 7 + bob, 16, 11 + bob, SLATE_MID)
        rect(9, 8 + bob, 11, 10 + bob, SKIN)
        rect(13, 8 + bob, 15, 10 + bob, SKIN)
        c[9 + bob, 9] = OUTLINE
        c[9 + bob, 14] = OUTLINE
        c[8 + bob, 9] = WHITE
        c[8 + bob, 13] = WHITE

    # Mouth / Mustache
    if mustache:
        rect(9, 11 + bob, 15, 12 + bob, NIGHT_DEEP)
    elif smile:
        rect(10, 11 + bob, 14, 13 + bob, WHITE)
        c[11 + bob, 10] = SKIN_DEEP
        c[11 + bob, 13] = SKIN_DEEP
    else:
        rect(10, 12 + bob, 14, 13 + bob, SKIN_DEEP)

    # Neck & Torso (x: 6..18, y: 14..24) with 3-tone shading
    rect(10, 14 + bob, 14, 15 + bob, SKIN_SH)
    rect(6, 15 + bob, 18, 24 + bob, shirt_mid)
    rect(7, 15 + bob, 13, 18 + bob, shirt_hi)
    rect(15, 16 + bob, 18, 24 + bob, shirt_sh)
    rect(6, 22 + bob, 18, 24 + bob, shirt_sh)

    if varsity:
        rect(9, 15 + bob, 15, 24 + bob, WHITE)
        rect(13, 15 + bob, 15, 24 + bob, GRAY_LIGHT)
        rect(8, 15 + bob, 9, 24 + bob, GOLD)
        rect(15, 15 + bob, 16, 24 + bob, GOLD)
    elif accent is not None:
        rect(12, 17 + bob, 15, 20 + bob, accent)
    elif hijab:
        rect(11, 15 + bob, 13, 24 + bob, GOLD)

    # Arms
    la = 16 + bob + (-1 if step == 2 else (1 if step == 1 else 0))
    ra = 16 + bob + (-1 if step == 1 else (1 if step == 2 else 0))
    rect(4, la, 6, la + 6, shirt_mid)
    rect(18, ra, 20, ra + 6, shirt_sh)
    rect(4, la + 5, 6, la + 7, SKIN)
    rect(18, ra + 5, 20, ra + 7, SKIN_SH)

    if lantern:
        # Pak Joko's eerie green-gold lantern in hand!
        rect(19, ra + 4, 23, ra + 10, SLATE_DARK)
        rect(20, ra + 5, 22, ra + 9, NEON)
        c[ra + 6, 21] = WHITE

    # Pants & Sneakers (y: 24..31)
    rect(7, 24 + bob, 17, 28 + bob, pants)
    rect(11, 26 + bob, 13, 29 + bob, (0, 0, 0, 0))
    lf = 27 if step == 1 else 28
    rf = 27 if step == 2 else 28
    rect(6, lf, 11, lf + 3, WOOD_DARK)
    rect(6, lf + 2, 11, lf + 3, WHITE)   # sneaker sole
    rect(13, rf, 18, rf + 3, WOOD_DARK)
    rect(13, rf + 2, 18, rf + 3, WHITE)

    return outline_pass(c)


def main() -> None:
    root = Path(__file__).resolve().parents[2]
    tex_dir = root / "game/assets/textures_3d"
    spr_dir = root / "game/assets/sprites"

    gen_wood_floor(tex_dir)
    gen_plaster_wall(tex_dir)
    gen_cobble_alley(tex_dir)
    gen_grass_yard(tex_dir)
    gen_roof_tile(tex_dir)
    gen_garage_floor(tex_dir)

    roster = {
        "majid": dict(shirt_hi=SLATE_DARK, shirt_mid=NIGHT_DEEP, shirt_sh=OUTLINE, varsity=True),
        "khoirul": dict(shirt_hi=WHITE, shirt_mid=GRAY_LIGHT, shirt_sh=GRAY_MID, cap=True, glasses=True),
        "aan": dict(shirt_hi=SLATE_DARK, shirt_mid=NIGHT_DEEP, shirt_sh=OUTLINE),
        "agung": dict(shirt_hi=SLATE_DARK, shirt_mid=NIGHT_DEEP, shirt_sh=OUTLINE, accent=RED, long_hair=True, smile=True),
    }
    for name, kw in roster.items():
        for step, suf in ((0, "idle"), (1, "walk1"), (2, "walk2")):
            draw_hd2d_character(**kw, step=step).save(spr_dir / f"mc_{name}_{suf}.png", "PNG")

    draw_hd2d_character(shirt_hi=PURPLE, shirt_mid=PURPLE, shirt_sh=ROOF_DARK, hijab=True).save(spr_dir / "npc_bu_emma_idle.png", "PNG")
    draw_hd2d_character(shirt_hi=WOOD_DARK, shirt_mid=ROOF_DARK, shirt_sh=OUTLINE, pants=NIGHT_DEEP, mustache=True, lantern=True).save(spr_dir / "npc_pak_joko_idle.png", "PNG")
    print("Generated 6 HD-2D texture+normal pairs and upgraded 24x32 shaded sprites!")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Generates ornate 16-bit pixel-art 9-slice UI frames (for StyleBoxTexture)
and 10 crisp 16x16 pixel icons (Commands + 6 Elements), plus adds glasses to Majid's 48x48 portrait!
Strictly Master Palette, zero mixels, zero semi-transparent halos.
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
GOLD = (254, 174, 52, 255)          # #feae34
YELLOW = (254, 231, 97, 255)        # #fee761
WOOD_DARK = (115, 62, 57, 255)      # #733e39
WOOD_MID = (184, 111, 80, 255)      # #b86f50
RED = (228, 59, 68, 255)            # #e43b44
DARK_RED = (162, 38, 51, 255)       # #a22633
GREEN = (99, 199, 77, 255)          # #63c74d
DARK_GREEN = (62, 137, 72, 255)     # #3e8948
CYAN = (0, 153, 219, 255)           # #0099db
SKY = (44, 232, 245, 255)           # #2ce8f5
NEON = (200, 255, 82, 255)          # #c8ff52
PURPLE = (181, 80, 136, 255)        # #b55088


def make_9slice(bg_a: tuple, bg_b: tuple, border_hi: tuple, border_lo: tuple, corner_gem: tuple, out_path: Path) -> None:
    """32x32 ornate pixel-art 9-slice frame with subtle stone dither, double bevel & corner gems."""
    c = np.zeros((32, 32, 4), dtype=np.uint8)
    # Subtle checkerboard pixel texture fill
    for y in range(2, 30):
        for x in range(2, 30):
            c[y, x] = bg_a if ((x + y) % 4 != 0) else bg_b
    # Outer 1px dark pixel border (rounded pixel corners)
    c[0, 2:30] = OUTLINE
    c[31, 2:30] = OUTLINE
    c[2:30, 0] = OUTLINE
    c[2:30, 31] = OUTLINE
    for y, x in ((1, 1), (1, 30), (30, 1), (30, 30)):
        c[y, x] = OUTLINE
    # Metallic/gold inner bevel (top/left bright, bottom/right shaded)
    c[1, 2:30] = border_hi
    c[2:30, 1] = border_hi
    c[30, 2:30] = border_lo
    c[2:30, 30] = border_lo
    c[2, 3:29] = border_lo
    c[29, 3:29] = OUTLINE
    # Corner jewel rivets (3x3 pixel studs!)
    for cy, cx in ((3, 3), (3, 28), (28, 3), (28, 28)):
        c[cy - 1:cy + 2, cx - 1:cx + 2] = border_lo
        c[cy, cx] = corner_gem
    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(c, "RGBA").save(out_path, "PNG")


def draw_icon_16(pixels: list[str], cmap: dict[str, tuple], out_path: Path) -> None:
    c = np.zeros((16, 16, 4), dtype=np.uint8)
    for y, row in enumerate(pixels):
        for x, ch in enumerate(row):
            if ch in cmap:
                c[y, x] = cmap[ch]
    out_path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(c, "RGBA").save(out_path, "PNG")


def build_all_icons(icon_dir: Path) -> None:
    cm = {
        "o": OUTLINE, "w": WHITE, "l": GRAY_LIGHT, "m": GRAY_MID, "s": SLATE_MID,
        "g": GOLD, "y": YELLOW, "r": RED, "d": DARK_RED, "e": GREEN, "k": DARK_GREEN,
        "c": CYAN, "b": SKY, "n": NEON, "p": PURPLE, "u": WOOD_MID, "v": WOOD_DARK,
    }

    # 1. Attack (Diagonal steel blade)
    draw_icon_16([
        "................",
        "...........oo...",
        "..........owwo..",
        ".........owwlo..",
        "........owwlo...",
        ".......owwlo....",
        "......owwlo.....",
        ".....owwlo......",
        "...ooowlo.......",
        "...ogglo........",
        "....oggo........",
        "...ouoggo.......",
        "..ouvo.oo.......",
        "..ovo...........",
        "...o............",
        "................",
    ], cm, icon_dir / "icon_attack.png")

    # 2. Skill (Glowing gold RPG star)
    draw_icon_16([
        ".......oo.......",
        "......oyyo......",
        "......oyyo......",
        ".....oyggyo.....",
        "....oyggggyo....",
        ".oooyggwwggyo...",
        "oyyggggwwggyyo..",
        "oyyggggwwggyyo..",
        ".oooyggggggyo...",
        "....oyggggyo....",
        ".....oyggyo.....",
        "......oyyo......",
        "......oyyo......",
        ".......oo.......",
        "................",
        "................",
    ], cm, icon_dir / "icon_skill.png")

    # 3. Item (Emerald RPG potion)
    draw_icon_16([
        "......oooo......",
        "......ouuo......",
        ".....oovvoo.....",
        "......ollo......",
        ".....olwwlo.....",
        "....oleeeelo....",
        "...olewweeeeo...",
        "...oleeeeeeko...",
        "...oleeeeeeko...",
        "...oleeeeeeko...",
        "...okeeeeeeko...",
        "....okkkkkko....",
        ".....oooooo.....",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "icon_item.png")

    # 4. Guard (Heater shield)
    draw_icon_16([
        "................",
        "..oooooooooooo..",
        ".oggggggggggggo.",
        ".oglwwwwwwwwlgo.",
        ".oglwwsssswwlgo.",
        ".oglwwsssswwlgo.",
        ".oglwwsggsswlgo.",
        ".oglwwsggsswlgo.",
        "..oglwwsswwlgo..",
        "..oglwwwwwwlgo..",
        "...ogllwwllgo...",
        "....ogllllgo....",
        ".....oggggo.....",
        "......oooo......",
        "................",
        "................",
    ], cm, icon_dir / "icon_guard.png")

    # 5. Element: Stride (Wind / Running speed bolt)
    draw_icon_16([
        "................",
        ".....ooooooo....",
        "...oobbbbbbo....",
        "..obwwbbbco.....",
        "....ooccco......",
        "..oooooooooo....",
        ".obbbwwwwbbbo...",
        "..ooocccccoo....",
        "......ooooooo...",
        "....oobbbbbbo...",
        "...obbbccco.....",
        "....ooooo.......",
        "................",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "elem_stride.png")

    # 6. Element: Resolve (Golden fist/crest)
    draw_icon_16([
        "................",
        ".....oooooo.....",
        "...ooyyyyyyoo...",
        "..oyyggggggyyo..",
        "..oygwwggwwgyo..",
        "..oygwwggwwgyo..",
        "..oyggggggggyo..",
        "...oyggggggyo...",
        "....oyggggyo....",
        ".....oyggyo.....",
        "......oyyo......",
        ".......oo.......",
        "................",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "elem_resolve.png")

    # 7. Element: Jester (Chaos mask)
    draw_icon_16([
        "................",
        "..ooo......ooo..",
        ".orrrro..orrrro.",
        ".oryrrooorryrro.",
        "..orrrrrrrrrro..",
        "..orwwrrrrwwro..",
        "..orworrrrowro..",
        "..orrrrrrrrrro..",
        "...orwwwwwwro...",
        "...orddddddro...",
        "....orddddro....",
        ".....oooooo.....",
        "................",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "elem_jester.png")

    # 8. Element: Code (Cyan tech bolt)
    draw_icon_16([
        "................",
        "........oooo....",
        ".......obbbo....",
        "......obwbo.....",
        ".....obwbo......",
        "....obwboooo....",
        "...obwwbbbbbo...",
        "...oooccccbbo...",
        "........obbo....",
        ".......obbo.....",
        "......obbo......",
        ".....occo.......",
        ".....ooo........",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "elem_code.png")

    # 9. Element: Lantern (Eerie green lantern)
    draw_icon_16([
        "......oooo......",
        ".....osssso.....",
        "....osggggso....",
        "....oonnnnoo....",
        "...oonwwwwnoo...",
        "...oonwnnwnoo...",
        "...oonnnnnnoo...",
        "...oonnnnnnoo...",
        "...oonnnnnnoo...",
        "....oonnnnoo....",
        "....osggggso....",
        ".....osssso.....",
        "......oooo......",
        "................",
        "................",
        "................",
    ], cm, icon_dir / "elem_lantern.png")


def add_glasses_to_majid_portrait(path: Path) -> None:
    """Adds crisp 1px dark-framed pixel glasses onto Majid's 48x48 portrait."""
    if not path.exists():
        return
    img = Image.open(path).convert("RGBA")
    arr = np.array(img)
    # Left lens around x: 13..20, y: 17..22; right lens around x: 22..29, y: 17..22
    for x0, x1 in ((13, 20), (22, 29)):
        arr[17, x0:x1+1] = OUTLINE
        arr[22, x0:x1+1] = OUTLINE
        arr[17:23, x0] = OUTLINE
        arr[17:23, x1] = OUTLINE
        arr[18, x0 + 1] = WHITE  # crisp lens glint
    arr[19, 20:23] = OUTLINE     # bridge
    Image.fromarray(arr, "RGBA").save(path, "PNG")


def main() -> None:
    root = Path(__file__).resolve().parents[2]
    ui_dir = root / "game/assets/ui"
    icon_dir = ui_dir / "icons"

    make_9slice(NIGHT_DEEP, OUTLINE, GOLD, WOOD_MID, YELLOW, ui_dir / "ui_panel_ornate.png")
    make_9slice(SLATE_DARK, NIGHT_DEEP, GRAY_MID, SLATE_MID, GRAY_LIGHT, ui_dir / "ui_btn_normal.png")
    make_9slice(SLATE_MID, SLATE_DARK, YELLOW, GOLD, WHITE, ui_dir / "ui_btn_hover.png")
    make_9slice(WOOD_DARK, OUTLINE, GOLD, WOOD_DARK, YELLOW, ui_dir / "ui_btn_pressed.png")
    build_all_icons(icon_dir)
    add_glasses_to_majid_portrait(root / "game/assets/portraits/portrait_majid.png")
    print("Generated ornate 9-slice UI frames, 9 pixel icons, and added Majid portrait glasses!")


if __name__ == "__main__":
    main()

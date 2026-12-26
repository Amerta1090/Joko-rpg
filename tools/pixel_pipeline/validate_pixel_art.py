#!/usr/bin/env python3
"""
Pixel art QA validator: enforces binary alpha (0/255) and Master Palette compliance.

Usage:
  python3 validate_pixel_art.py game/assets/sprites/ game/assets/portraits/
"""

import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image

PALETTE_PATH = Path(__file__).parent / "palette.json"


def load_palette_set() -> set[tuple[int, int, int]]:
    data = json.loads(PALETTE_PATH.read_text(encoding="utf-8"))
    out = set()
    for h in data["colors"]:
        h = h.lstrip("#")
        out.add((int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)))
    return out


def validate_file(path: Path, allowed: set[tuple[int, int, int]]) -> list[str]:
    errors: list[str] = []
    img = Image.open(path).convert("RGBA")
    arr = np.array(img)
    alphas = np.unique(arr[:, :, 3])
    bad_alphas = [int(a) for a in alphas if a not in (0, 255)]
    if bad_alphas:
        errors.append(f"semi-transparent pixels found (alpha values: {bad_alphas[:5]})")

    opaque = arr[arr[:, :, 3] == 255][:, :3]
    if len(opaque) > 0:
        unique_colors = set(map(tuple, np.unique(opaque, axis=0).tolist()))
        off_palette = unique_colors - allowed
        if off_palette:
            sample = list(off_palette)[:5]
            errors.append(f"{len(off_palette)} off-palette colors (sample: {sample})")
    return errors


def main() -> int:
    targets = [Path(p) for p in sys.argv[1:]]
    if not targets:
        print("Usage: validate_pixel_art.py <file_or_dir> ...", file=sys.stderr)
        return 2

    allowed = load_palette_set()
    files: list[Path] = []
    for t in targets:
        if t.is_dir():
            files.extend(sorted(t.rglob("*.png")))
        elif t.is_file() and t.suffix.lower() == ".png":
            files.append(t)

    if not files:
        print("No PNG files found to validate.")
        return 0

    failures = 0
    for f in files:
        errs = validate_file(f, allowed)
        if errs:
            failures += 1
            print(f"FAIL: {f}")
            for e in errs:
                print(f"  - {e}")
        else:
            img = Image.open(f)
            print(f"PASS: {f} ({img.width}x{img.height})")

    print(f"\nValidated {len(files)} PNG(s), {failures} failure(s).")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())

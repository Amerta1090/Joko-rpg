#!/usr/bin/env python3
"""
Anti-mixel pixel art quantizer for The Legends of Joko Kanthil.
Converts high-res AI illustrations into crisp, palette-locked, binary-alpha pixel art.

Usage:
  python3 quantize_sprite.py input.png output.png --size 64x64 --remove-bg --outline
"""

import argparse
import json
from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image

PALETTE_PATH = Path(__file__).parent / "palette.json"


def load_palette(path: Path = PALETTE_PATH) -> tuple[np.ndarray, tuple[int, int, int]]:
    data = json.loads(path.read_text(encoding="utf-8"))
    rgb = []
    for h in data["colors"]:
        h = h.lstrip("#")
        rgb.append((int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)))
    oh = data["outline"].lstrip("#")
    outline_rgb = (int(oh[0:2], 16), int(oh[2:4], 16), int(oh[4:6], 16))
    return np.array(rgb, dtype=np.int32), outline_rgb


def remove_corner_bg(arr: np.ndarray, tolerance: int = 32) -> np.ndarray:
    """Flood-fill remove background starting from the 4 corners."""
    h, w, _ = arr.shape
    out = arr.copy()
    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    corners = [(0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1)]
    bg_samples = [out[y, x, :3].astype(np.int32) for y, x in corners if out[y, x, 3] > 0]
    if not bg_samples:
        return out
    bg_ref = np.median(bg_samples, axis=0)

    for cy, cx in corners:
        if not visited[cy, cx]:
            visited[cy, cx] = True
            q.append((cy, cx))

    tol_sq = tolerance * tolerance * 3
    while q:
        y, x = q.popleft()
        if out[y, x, 3] == 0:
            is_bg = True
        else:
            diff = out[y, x, :3].astype(np.int32) - bg_ref
            is_bg = int(np.dot(diff, diff)) <= tol_sq
        if not is_bg:
            continue
        out[y, x, 3] = 0
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))
    return out


def crop_to_content(img: Image.Image) -> Image.Image:
    bbox = img.getbbox()
    return img.crop(bbox) if bbox else img


def fit_to_grid(img: Image.Image, target_w: int, target_h: int, margin: int = 0) -> Image.Image:
    """Fit image inside target_w x target_h preserving aspect ratio with crisp sampling."""
    inner_w = max(1, target_w - margin * 2)
    inner_h = max(1, target_h - margin * 2)
    scale = min(inner_w / img.width, inner_h / img.height)
    new_w = max(1, int(round(img.width * scale)))
    new_h = max(1, int(round(img.height * scale)))
    # Use BOX for clean downsampling, then harden alpha & quantize palette.
    resized = img.resize((new_w, new_h), Image.Resampling.BOX)
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    off_x = (target_w - new_w) // 2
    off_y = target_h - new_h - margin
    canvas.paste(resized, (off_x, off_y))
    return canvas


def quantize_to_palette(arr: np.ndarray, palette: np.ndarray, alpha_thresh: int = 128) -> np.ndarray:
    """Map all opaque pixels to nearest palette color (perceptual RGB weights) and harden alpha."""
    out = np.zeros_like(arr)
    opaque = arr[:, :, 3] >= alpha_thresh
    if not np.any(opaque):
        return out
    pixels = arr[opaque][:, :3].astype(np.int32)  # (N, 3)
    # Perceptual weights (redmean approximation)
    weights = np.array([2, 4, 3], dtype=np.int32)
    diffs = pixels[:, None, :] - palette[None, :, :]  # (N, P, 3)
    dists = np.sum((diffs * diffs) * weights, axis=2)
    nearest_idx = np.argmin(dists, axis=1)
    out[opaque, :3] = palette[nearest_idx].astype(np.uint8)
    out[opaque, 3] = 255
    return out


def add_outline(arr: np.ndarray, outline_rgb: tuple[int, int, int]) -> np.ndarray:
    h, w, _ = arr.shape
    out = arr.copy()
    opaque = arr[:, :, 3] == 255
    for y in range(h):
        for x in range(w):
            if opaque[y, x]:
                continue
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and opaque[ny, nx]:
                    out[y, x, :3] = outline_rgb
                    out[y, x, 3] = 255
                    break
    return out


def process_image(
    src: Path,
    dst: Path,
    target_w: int,
    target_h: int,
    do_remove_bg: bool = False,
    bg_tolerance: int = 32,
    do_outline: bool = False,
) -> None:
    palette, outline_rgb = load_palette()
    img = Image.open(src).convert("RGBA")
    if do_remove_bg:
        arr = remove_corner_bg(np.array(img), tolerance=bg_tolerance)
        img = crop_to_content(Image.fromarray(arr, "RGBA"))
    margin = 1 if do_outline else 0
    fitted = fit_to_grid(img, target_w, target_h, margin=margin)
    quantized = quantize_to_palette(np.array(fitted), palette)
    if do_outline:
        quantized = add_outline(quantized, outline_rgb)
    dst.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(quantized, "RGBA").save(dst, "PNG")


def main() -> None:
    parser = argparse.ArgumentParser(description="Quantize image to Joko Kanthil pixel art.")
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--size", required=True, help="Target WxH, e.g. 64x64")
    parser.add_argument("--remove-bg", action="store_true")
    parser.add_argument("--bg-tol", type=int, default=32)
    parser.add_argument("--outline", action="store_true")
    args = parser.parse_args()

    w_str, h_str = args.size.lower().split("x")
    process_image(
        args.input,
        args.output,
        int(w_str),
        int(h_str),
        do_remove_bg=args.remove_bg,
        bg_tolerance=args.bg_tol,
        do_outline=args.outline,
    )
    print(f"OK: {args.output} ({w_str}x{h_str})")


if __name__ == "__main__":
    main()

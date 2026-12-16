#!/usr/bin/env python3
"""Crop reference UI elements, remove the background with rembg and clean edges.

Usage (after adding crop boxes to the manifest):
  python3 scripts/extract_wow_assets.py \
    --tablet references/8373.png --phone references/8372.png

Coordinates in wow_asset_manifest.json are pixel coordinates in the supplied
reference image: [left, top, right, bottom]. Screenshots are not auto-detected;
explicit crop boxes prevent accidental extraction of neighboring UI/text.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "scripts" / "wow_asset_manifest.json"
OUTPUT = ROOT / "assets" / "wow_pixar"


def load_remover():
    try:
        from rembg import remove
    except ImportError as exc:
        raise SystemExit(
            "rembg is required for extraction. Install with: "
            "python3 -m pip install rembg"
        ) from exc
    return remove


def parse_box(raw: Any, image_size: tuple[int, int], name: str) -> tuple[int, int, int, int]:
    if not isinstance(raw, list) or len(raw) != 4 or any(not isinstance(v, int) for v in raw):
        raise ValueError(f"{name}: expected integer crop box [left, top, right, bottom]")
    left, top, right, bottom = raw
    width, height = image_size
    if left < 0 or top < 0 or right > width or bottom > height or right <= left or bottom <= top:
        raise ValueError(f"{name}: crop box {raw} is outside source image {width}x{height}")
    return left, top, right, bottom


def remove_white_fringe(image: Image.Image) -> Image.Image:
    """Trim faint matte halos and unmatte partially transparent edge pixels."""
    rgba = image.convert("RGBA")
    alpha = rgba.getchannel("A")
    # Remove isolated, low-confidence edge pixels, then soften the hard cutoff.
    alpha = alpha.point(lambda a: 0 if a < 18 else min(255, round((a - 18) * 255 / 237)))
    alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.35))

    rgb = rgba.convert("RGB")
    px = rgb.load()
    ap = alpha.load()
    width, height = rgb.size
    # The references are bright UI screenshots. Remove the white matte from
    # antialiased edge pixels using the estimated alpha, avoiding gray rims.
    for y in range(height):
        for x in range(width):
            a = ap[x, y] / 255.0
            if a <= 0.02:
                ap[x, y] = 0
                continue
            if a < 0.98:
                r, g, b = px[x, y]
                px[x, y] = tuple(
                    max(0, min(255, round((channel - (1 - a) * 255) / a)))
                    for channel in (r, g, b)
                )
    rgb.putalpha(alpha)
    return rgb


def crop_and_cut(source: Path, box: list[int], remover, name: str) -> Image.Image:
    with Image.open(source) as opened:
        source_image = opened.convert("RGB")
    crop = source_image.crop(parse_box(box, source_image.size, name))
    result = remover(crop)
    if isinstance(result, bytes):
        from io import BytesIO

        result = Image.open(BytesIO(result))
    if not isinstance(result, Image.Image):
        raise TypeError(f"{name}: rembg returned an unsupported image result")
    result = remove_white_fringe(result)
    bounds = result.getchannel("A").getbbox()
    if bounds is None:
        raise ValueError(f"{name}: background removal produced an empty image")
    return result.crop(bounds)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tablet", type=Path, help="8373.png tablet reference")
    parser.add_argument("--phone", type=Path, help="8372.png smartphone reference")
    parser.add_argument("--manifest", type=Path, default=MANIFEST)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()

    if not args.manifest.is_file():
        raise SystemExit(f"Manifest not found: {args.manifest}")
    manifest = json.loads(args.manifest.read_text(encoding="utf-8"))
    inputs = {"tablet": args.tablet, "phone": args.phone}
    for key, path in inputs.items():
        if path is not None and not path.is_file():
            raise SystemExit(f"{key} reference not found: {path}")

    entries = manifest.get("assets", [])
    if not entries:
        raise SystemExit("Manifest has no asset definitions")

    incomplete = [entry.get("name", "<unnamed>") for entry in entries if not entry.get("boxes")]
    if incomplete:
        print(
            "Crop regions are intentionally unset until source PNGs are available. "
            "Add per-reference boxes in the manifest; no assets were changed.\n"
            + "\n".join(f" - {name}" for name in incomplete),
            file=sys.stderr,
        )
        return 2

    available = {key: path for key, path in inputs.items() if path is not None}
    if not available:
        raise SystemExit("Provide --tablet and/or --phone input reference files")
    remover = load_remover()
    args.output.mkdir(parents=True, exist_ok=True)

    written = 0
    for entry in entries:
        name = entry["name"]
        boxes = entry["boxes"]
        choice = next((key for key in ("tablet", "phone") if key in boxes and key in available), None)
        if choice is None:
            raise ValueError(f"{name}: no crop box for an available reference")
        image = crop_and_cut(available[choice], boxes[choice], remover, name)
        destination = args.output / f"{name}.png"
        image.save(destination, format="PNG", optimize=True)
        written += 1
        print(f"wrote {destination.relative_to(ROOT)} ({image.width}x{image.height})")

    print(f"Extracted {written} transparent PNG assets")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

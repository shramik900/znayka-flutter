#!/usr/bin/env python3
"""Build a labeled visual contact sheet for the original Figma PNG export."""
from __future__ import annotations
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = ROOT / "znayka_flutter" / "assets" / "images" / "figma"
OUT = ROOT / "build" / "figma-asset-audit"
MANIFEST = ASSET_DIR / "asset-manifest.json"
OUT.mkdir(parents=True, exist_ok=True)

manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
assets = manifest["assets"]
font = ImageFont.load_default()
cell_w, cell_h = 360, 300
cols = 4
rows = (len(assets) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cell_w, rows * cell_h), "#E9EEF5")
draw = ImageDraw.Draw(sheet)
metadata = []

for index, item in enumerate(assets):
    path = ASSET_DIR / item["file"]
    with Image.open(path) as source:
        source.load()
        width, height = source.size
        rgba = source.convert("RGBA")
    x = (index % cols) * cell_w
    y = (index // cols) * cell_h
    draw.rounded_rectangle((x + 8, y + 8, x + cell_w - 8, y + cell_h - 8), radius=14, fill="#FFFFFF")
    max_w, max_h = cell_w - 34, 220
    scale = min(max_w / width, max_h / height)
    thumb = rgba.resize((max(1, round(width * scale)), max(1, round(height * scale))), Image.Resampling.LANCZOS)
    px = x + (cell_w - thumb.width) // 2
    py = y + 16 + (max_h - thumb.height) // 2
    sheet.paste(thumb, (px, py), thumb)
    label_y = y + 246
    draw.text((x + 18, label_y), f'{index + 1:02d}. {item["file"][:16]}…', fill="#18345F", font=font)
    draw.text((x + 18, label_y + 18), f'{width} × {height} px  |  {item["bytes"]:,} bytes', fill="#60748E", font=font)
    metadata.append({"index": index + 1, "file": item["file"], "width": width, "height": height, "bytes": path.stat().st_size, "mode": Image.open(path).mode})

sheet.save(OUT / "figma-38-assets-contact-sheet.jpg", quality=92, optimize=True)
(OUT / "figma-38-assets-metadata.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"Created contact sheet for {len(metadata)} assets at {OUT}")

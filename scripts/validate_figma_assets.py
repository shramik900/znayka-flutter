#!/usr/bin/env python3
"""Validate the visual PNG assets that are currently bundled by the Flutter app."""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP_DIR = ROOT / "znayka_flutter"
ASSET_DIR = APP_DIR / "assets" / "pixar_fresh"
PUBSPEC_PATH = APP_DIR / "pubspec.yaml"
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def fail(message: str) -> None:
    print(f"Visual asset validation FAILED: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    if not ASSET_DIR.is_dir():
        fail(f"asset directory not found: {ASSET_DIR}")
    if not PUBSPEC_PATH.is_file():
        fail(f"pubspec.yaml not found: {PUBSPEC_PATH}")

    pubspec = PUBSPEC_PATH.read_text(encoding="utf-8")
    if "assets/pixar_fresh/" not in pubspec:
        fail("assets/pixar_fresh/ is not declared in pubspec.yaml")

    assets = sorted(ASSET_DIR.glob("*.png"))
    if not assets:
        fail(f"no PNG assets found in {ASSET_DIR}")

    for path in assets:
        data = path.read_bytes()
        if len(data) < len(PNG_SIGNATURE) or data[:8] != PNG_SIGNATURE:
            fail(f"invalid or empty PNG file: {path.name}")

    print(
        f"Visual asset validation OK: {len(assets)} PNG files; "
        "directory exists, files are valid PNGs, and Flutter asset declaration is present."
    )


if __name__ == "__main__":
    main()

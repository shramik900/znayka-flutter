#!/usr/bin/env python3
"""Validate the original Figma PNG export before Flutter bundles app assets."""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = ROOT / "znayka_flutter" / "assets" / "images" / "figma"
MANIFEST_PATH = ASSET_DIR / "asset-manifest.json"


def fail(message: str) -> None:
    print(f"Figma asset validation FAILED: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    # Some project branches use the curated pixar_fresh asset set and do not
    # contain the optional raw Figma export. Do not block Android builds when
    # that optional directory has not been added; validate it strictly once it
    # exists so incomplete exports are still caught.
    if not ASSET_DIR.exists():
        print(
            "Figma asset validation SKIPPED: optional raw export directory "
            "is not present; the app uses its configured asset set."
        )
        return
    if not MANIFEST_PATH.is_file():
        fail(f"manifest not found: {MANIFEST_PATH}")

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    entries = manifest.get("assets")
    expected_count = manifest.get("asset_count")
    if not isinstance(entries, list) or not isinstance(expected_count, int):
        fail("manifest must contain integer asset_count and assets array")
    if len(entries) != expected_count:
        fail(f"manifest declares {expected_count} assets but lists {len(entries)}")

    listed = set()
    for entry in entries:
        name = entry.get("file")
        if not isinstance(name, str) or Path(name).name != name or not name.lower().endswith(".png"):
            fail(f"invalid PNG filename in manifest: {name!r}")
        if name in listed:
            fail(f"duplicate manifest entry: {name}")
        listed.add(name)

        path = ASSET_DIR / name
        if not path.is_file():
            fail(f"missing asset: {name}")
        data = path.read_bytes()
        if len(data) != entry.get("bytes"):
            fail(f"size mismatch for {name}: expected {entry.get('bytes')}, got {len(data)}")
        if data[:8] != b"\x89PNG\r\n\x1a\n":
            fail(f"invalid PNG signature: {name}")
        digest = hashlib.sha256(data).hexdigest()
        if digest != entry.get("sha256"):
            fail(f"SHA-256 mismatch for {name}")

    actual = {p.name for p in ASSET_DIR.glob("*.png")}
    if actual != listed:
        missing = sorted(listed - actual)
        untracked = sorted(actual - listed)
        fail(f"manifest/directory mismatch; missing={missing}, untracked={untracked}")

    print(f"Figma asset validation OK: {len(listed)} PNG files; sizes, signatures and SHA-256 verified.")
    print("Flutter bundles this directory through the assets declaration in pubspec.yaml.")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Safely unpack and validate the uploaded CC0 city asset archive."""
from pathlib import Path, PurePosixPath
import shutil
import stat
import sys
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[2]
ARCHIVE = ROOT / "godot" / "incoming" / "znayka-city-assets.zip"
DEST = ROOT / "godot" / "assets" / "city"
PREFIX = "godot/assets/city/"

def fail(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)

if not ARCHIVE.is_file():
    fail(f"missing uploaded archive: {ARCHIVE.relative_to(ROOT)}")

try:
    with zipfile.ZipFile(ARCHIVE) as archive:
        entries = [item for item in archive.infolist() if not item.is_dir()]
        if not entries:
            fail("archive is empty")

        planned = []
        for item in entries:
            name = item.filename
            path = PurePosixPath(name)
            if path.is_absolute() or ".." in path.parts or not name.startswith(PREFIX):
                fail(f"unexpected archive path: {name}")
            mode = item.external_attr >> 16
            if stat.S_ISLNK(mode):
                fail(f"symbolic links are not allowed: {name}")
            relative = Path(*path.parts[3:])
            if not relative.parts:
                fail(f"invalid asset path: {name}")
            planned.append((item, relative))

        # Extract only after every archive path has passed validation.
        DEST.mkdir(parents=True, exist_ok=True)
        for item, relative in planned:
            target = DEST / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(item) as source, target.open("wb") as output:
                shutil.copyfileobj(source, output)

except zipfile.BadZipFile:
    fail("uploaded file is not a valid ZIP archive")

# Kenney City Kit GLBs reference these sibling texture paths. Keep each kit's
# own CC0 atlas; omitting either file makes Godot import the buildings untextured.
TEXTURE_SOURCES = {
    DEST / "Suburban" / "Models" / "Textures" / "colormap.png":
        "https://api.flockbay.com/bootstrap/library/models/v1/f0ac3d83eb0e38b7d6729c8615ce3c558a298e59d3840562e6eddc8de8f181a4/Textures/colormap.png",
    DEST / "Commercial" / "Models" / "Textures" / "colormap.png":
        "https://api.flockbay.com/bootstrap/library/models/v1/a0ea260e935dd2287836fc074c9f6994c0f12fc968554d7b9290f8a74ac29db7/Textures/colormap.png",
}
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
for target, url in TEXTURE_SOURCES.items():
    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        request = urllib.request.Request(url, headers={"User-Agent": "Znayka-Godot-asset-import/1.0"})
        with urllib.request.urlopen(request, timeout=30) as response:
            texture = response.read()
    except Exception as error:
        fail(f"could not download required CC0 texture for {target.parent.parent.parent.name}: {error}")
    if not texture.startswith(PNG_SIGNATURE) or not 8_000 <= len(texture) <= 20_000:
        fail(f"invalid or unexpected CC0 texture payload for {target.parent.parent.parent.name}: {len(texture)} bytes")
    target.write_bytes(texture)
    print(f"Restored {target.relative_to(ROOT)} ({len(texture)} bytes)")

files = [p for p in DEST.rglob("*") if p.is_file()]
glb = [p for p in files if p.suffix.lower() == ".glb"]
gltf = [p for p in files if p.suffix.lower() == ".gltf"]
licenses = [p for p in files if p.name.lower() in {"license.txt", "license", "license.md"}]
manifest = DEST / "asset_manifest.json"

if len(glb) < 80:
    fail(f"expected at least 80 GLB models, found {len(glb)}")
if len(gltf) < 40:
    fail(f"expected at least 40 glTF models, found {len(gltf)}")
if len(licenses) < 3:
    fail(f"expected 3 preserved CC0 license files, found {len(licenses)}")
if not manifest.is_file():
    fail("asset_manifest.json is missing")

print(f"City assets extracted: {len(files)} files")
print(f"Models: {len(glb)} GLB + {len(gltf)} glTF")
print(f"CC0 license files: {len(licenses)}")
print(f"Manifest: {manifest.relative_to(ROOT)}")

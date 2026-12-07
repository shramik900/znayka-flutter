#!/usr/bin/env bash
set -euo pipefail
ROOT="godot/assets/models"
mkdir -p "$ROOT"
BASE="https://raw.githubusercontent.com/Ariescar/gobkit-free-assets/main"
curl --fail --location --retry 3 "$BASE/animal/Corgi.glb" -o "$ROOT/Corgi.glb"
curl --fail --location --retry 3 "$BASE/animal/Duck.glb" -o "$ROOT/Duck.glb"
python3 - <<'PY'
import json, pathlib, struct
root = pathlib.Path("godot/assets/models")
for name in ("Corgi.glb", "Duck.glb"):
    data = (root / name).read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise SystemExit(f"{name}: invalid GLB header")
    version, declared_size, json_size = struct.unpack_from("<III", data, 4)
    if version != 2 or declared_size != len(data):
        raise SystemExit(f"{name}: invalid GLB version or declared length")
    doc = json.loads(data[20:20 + json_size].decode("utf-8").rstrip(" \\0"))
    if not doc.get("skins") or not doc.get("animations"):
        raise SystemExit(f"{name}: expected rigged model with embedded animation")
    print(f"Verified {name}: {len(data):,} bytes; skins={len(doc['skins'])}; animations={len(doc['animations'])}")
PY

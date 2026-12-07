#!/usr/bin/env bash
set -euo pipefail
ROOT="godot/assets/models"
mkdir -p "$ROOT"

# Both models are from Gobkit's public CC0 1.0 library. Keep the published
# URLs verbatim; do not infer alternate paths from filenames.
curl --fail --location --retry 3 "https://gobkit.com/freebies/human019/Schoolboy.glb" -o "$ROOT/Schoolboy.glb"
curl --fail --location --retry 3 "https://gobkit.com/freebies/human018/TinToyRobot.glb" -o "$ROOT/TinToyRobot.glb"

python3 - <<'PY'
import json, pathlib, struct
root = pathlib.Path("godot/assets/models")
expected = {
    "Schoolboy.glb": {"Idle", "Walk", "Run", "Special"},
    "TinToyRobot.glb": {"Idle", "Walk", "Run", "Special"},
}
for name, required in expected.items():
    data = (root / name).read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise SystemExit(f"{name}: invalid GLB header")
    version, declared_size, json_size = struct.unpack_from("<III", data, 4)
    if version != 2 or declared_size != len(data):
        raise SystemExit(f"{name}: invalid GLB version or declared length")
    doc = json.loads(data[20:20 + json_size].decode("utf-8").rstrip(" \\0"))
    if not doc.get("skins"):
        raise SystemExit(f"{name}: expected a skinned character")
    names = {clip.get("name", "") for clip in doc.get("animations", [])}
    missing = required - names
    if missing:
        raise SystemExit(f"{name}: missing named animation clips: {sorted(missing)}")
    print(f"Verified {name}: {len(data):,} bytes; skins={len(doc['skins'])}; animations={len(names)} ({', '.join(sorted(names))})")
PY

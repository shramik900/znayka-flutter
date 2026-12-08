#!/usr/bin/env bash
set -euo pipefail
ROOT="godot/assets/models"
mkdir -p "$ROOT"

# Both models are from Gobkit's public CC0 1.0 library. Keep the published
# URLs verbatim; do not infer alternate paths from filenames.
curl --fail --location --retry 3 "https://gobkit.com/freebies/human019/Schoolboy.glb" -o "$ROOT/Schoolboy.glb"
curl --fail --location --retry 3 "https://gobkit.com/freebies/human018/TinToyRobot.glb" -o "$ROOT/TinToyRobot.glb"

# Re-serialize the source GLBs before Godot imports them. The upstream
# Schoolboy file currently triggers repeated sparse-accessor size errors in
# Godot 4.7.2. glTF Transform's copy command performs a minimal GLB rewrite;
# this is not a lossy optimization and keeps the named animation clips.
for model in "$ROOT/Schoolboy.glb" "$ROOT/TinToyRobot.glb"; do
  normalized="${model%.glb}.normalized.glb"
  npx --yes @gltf-transform/cli@4.5.1 copy "$model" "$normalized"
  test -s "$normalized"
  mv "$normalized" "$model"
done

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

# The profile companion is a lightweight CC0 GLB. It is intentionally a static
# mesh; the menu adds a gentle procedural idle motion and a tap reaction.
curl --fail --location --retry 3 "https://grab3d.com/dl/cute-cat/cute-cat.glb" -o "$ROOT/CuteCat.glb"
curl --fail --location --retry 3 "https://grab3d.com/dl/cute-cat/LICENSE.txt" -o "$ROOT/CuteCat-LICENSE.txt"
curl --fail --location --retry 3 "https://grab3d.com/dl/cute-cat/manifest.json" -o "$ROOT/CuteCat-manifest.json"

python3 - <<'PY'
import json, pathlib, struct
root = pathlib.Path("godot/assets/models")
model_path = root / "CuteCat.glb"
data = model_path.read_bytes()
if len(data) < 20 or data[:4] != b"glTF":
    raise SystemExit("CuteCat.glb: invalid GLB header")
version, declared_size, json_size = struct.unpack_from("<III", data, 4)
if version != 2 or declared_size != len(data):
    raise SystemExit("CuteCat.glb: invalid GLB version or declared length")
doc = json.loads(data[20:20 + json_size].decode("utf-8").rstrip(" \\0"))
if not doc.get("meshes") or not any(mesh.get("primitives") for mesh in doc["meshes"]):
    raise SystemExit("CuteCat.glb: no renderable mesh primitives")
manifest = json.loads((root / "CuteCat-manifest.json").read_text())
if manifest.get("extras", {}).get("license") != "CC0-1.0":
    raise SystemExit("CuteCat.glb: manifest does not confirm CC0-1.0")
if manifest.get("files", {}).get("glb", {}).get("bytes") != len(data):
    raise SystemExit("CuteCat.glb: size does not match the published manifest")
license_text = (root / "CuteCat-LICENSE.txt").read_text()
if "CC0 1.0 Universal" not in license_text:
    raise SystemExit("CuteCat.glb: CC0 license text is missing")
print(f"Verified CuteCat.glb: {len(data):,} bytes; meshes={len(doc['meshes'])}; license=CC0-1.0; static mesh with procedural menu idle")
PY

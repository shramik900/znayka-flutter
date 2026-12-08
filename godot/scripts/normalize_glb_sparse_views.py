#!/usr/bin/env python3
"""Normalize GLB sparse-index bufferViews for Godot 4.7.2 compatibility.

Godot 4.7.2 currently requires the loaded sparse-index bufferView byte length
to equal byteOffset + count * component_size. glTF permits a bufferView to
contain trailing data or be shared. This script creates a short view over the
same binary range and redirects only the sparse index reference.
"""
from __future__ import annotations

import json
import os
import pathlib
import struct
import sys
import tempfile

GLB_MAGIC = b"glTF"
JSON_CHUNK = 0x4E4F534A
COMPONENT_SIZES = {5121: 1, 5123: 2, 5125: 4}


def normalize(path: pathlib.Path) -> int:
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError(f"{path}: truncated GLB")
    magic, version, declared_size = struct.unpack_from("<4sII", data, 0)
    if magic != GLB_MAGIC or version != 2 or declared_size != len(data):
        raise ValueError(f"{path}: invalid GLB 2.0 header")

    chunks: list[tuple[int, bytes]] = []
    offset = 12
    json_index = -1
    while offset < len(data):
        if offset + 8 > len(data):
            raise ValueError(f"{path}: truncated GLB chunk header")
        length, chunk_type = struct.unpack_from("<II", data, offset)
        offset += 8
        end = offset + length
        if end > len(data):
            raise ValueError(f"{path}: truncated GLB chunk")
        payload = data[offset:end]
        if chunk_type == JSON_CHUNK:
            if json_index != -1:
                raise ValueError(f"{path}: multiple JSON chunks")
            json_index = len(chunks)
        chunks.append((chunk_type, payload))
        offset = end
    if offset != len(data) or json_index == -1:
        raise ValueError(f"{path}: malformed GLB chunk layout")

    document = json.loads(chunks[json_index][1].decode("utf-8").rstrip(" \t\r\n\0"))
    views = document.get("bufferViews", [])
    accessors = document.get("accessors", [])
    cache: dict[tuple[int, int], int] = {}
    repaired = 0

    for accessor_index, accessor in enumerate(accessors):
        sparse = accessor.get("sparse")
        if not sparse:
            continue
        indices = sparse.get("indices", {})
        view_index = indices.get("bufferView")
        if not isinstance(view_index, int) or not 0 <= view_index < len(views):
            raise ValueError(f"{path}: accessor {accessor_index} has invalid sparse index bufferView")
        component_type = indices.get("componentType")
        component_size = COMPONENT_SIZES.get(component_type)
        if component_size is None:
            raise ValueError(f"{path}: accessor {accessor_index} has unsupported sparse index componentType {component_type}")
        count = sparse.get("count")
        if not isinstance(count, int) or count < 0:
            raise ValueError(f"{path}: accessor {accessor_index} has invalid sparse count")
        byte_offset = indices.get("byteOffset", 0)
        if not isinstance(byte_offset, int) or byte_offset < 0:
            raise ValueError(f"{path}: accessor {accessor_index} has invalid sparse index byteOffset")

        view = views[view_index]
        if view.get("buffer", 0) != 0:
            raise ValueError(f"{path}: accessor {accessor_index} sparse indices are not in the GLB binary buffer")
        required_length = byte_offset + count * component_size
        current_length = view.get("byteLength", 0)
        if current_length < required_length:
            raise ValueError(
                f"{path}: accessor {accessor_index} sparse indices need {required_length} bytes, "
                f"but bufferView {view_index} has {current_length}"
            )
        if current_length == required_length:
            continue

        key = (view_index, required_length)
        if key not in cache:
            short_view = dict(view)
            short_view["byteLength"] = required_length
            cache[key] = len(views)
            views.append(short_view)
        indices["bufferView"] = cache[key]
        repaired += 1

    if repaired == 0:
        print(f"{path.name}: sparse index views already exact (no changes)")
        return 0

    json_bytes = json.dumps(document, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    json_bytes += b" " * ((-len(json_bytes)) % 4)
    chunks[json_index] = (JSON_CHUNK, json_bytes)

    output = bytearray()
    output.extend(struct.pack("<4sII", GLB_MAGIC, 2, 0))
    for chunk_type, payload in chunks:
        output.extend(struct.pack("<II", len(payload), chunk_type))
        output.extend(payload)
    struct.pack_into("<I", output, 8, len(output))

    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=path.name + ".", suffix=".tmp", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as stream:
            stream.write(output)
        os.replace(temp_name, path)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

    print(f"{path.name}: isolated {repaired} sparse-index bufferView reference(s); mesh and animation payloads unchanged")
    return repaired


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("Usage: normalize_glb_sparse_views.py MODEL.glb [MODEL.glb ...]")
    total = 0
    for argument in sys.argv[1:]:
        total += normalize(pathlib.Path(argument))
    print(f"Normalized {total} sparse-index reference(s) across {len(sys.argv) - 1} GLB file(s)")


if __name__ == "__main__":
    main()

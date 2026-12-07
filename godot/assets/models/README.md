# Free animated 3D mascots

The Android build downloads these verified assets into this Godot folder before importing the project:

| File | Role | License | Source |
|---|---|---|---|
| `Corgi.glb` | Main friendly mascot | CC0 1.0 | https://github.com/Ariescar/gobkit-free-assets/blob/main/animal/Corgi.glb |
| `Duck.glb` | Secondary mascot | CC0 1.0 | https://github.com/Ariescar/gobkit-free-assets/blob/main/animal/Duck.glb |

Upstream license: https://github.com/Ariescar/gobkit-free-assets/blob/main/LICENSE

Both are standalone GLB 2.0 models with embedded skins and animations. Gobkit packs actions onto a single 24 FPS timeline:
- Idle: frames 0–29 (loop)
- Attack: frames 30–59 (loop)
- Dead: frames 60–89 (one-shot)
- Walk: frames 90–119 (loop; animal pack)

The menu scrubs idle and walk only; it never loops the death animation. The build script validates the GLB header, version, byte length, skin and animation metadata before Godot imports the models.

CC0 permits commercial use, modification and redistribution without attribution. Sources and license are recorded here for provenance.

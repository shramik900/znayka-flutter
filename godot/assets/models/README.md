# Animated 3D mascots

The Android build downloads two rigged character GLBs from Gobkit's public library before Godot imports the project.

| File | Role | License | Source |
|---|---|---|---|
| `Schoolboy.glb` | Main student mascot | CC0 1.0 | https://gobkit.com/freebies/human019/Schoolboy.glb |
| `TinToyRobot.glb` | Robot companion | CC0 1.0 | https://gobkit.com/freebies/human018/TinToyRobot.glb |

Both assets are rigged GLB 2.0 characters. Each includes separately named `Idle`, `Walk`, `Run`, `Death`, `Hit`, `Attack` and `Special` animation clips at 30 FPS. The menu plays the named `Idle` and `Special` clips; it does not slice legacy frame ranges from a single timeline.

Gobkit's public manifest: https://gobkit.com/api/free
Gobkit source and licence information: https://github.com/Ariescar/gobkit-free-assets
Licence: CC0 1.0 Universal — public domain dedication, commercial and personal use permitted, no attribution required.

The download script validates GLB magic, version, declared byte length, skin data and required named clips before the Godot import step. The binary files are downloaded during CI and are not committed to Git.

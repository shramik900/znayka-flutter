# 3D mascots and profile companion

The Android build downloads the mascot assets before Godot imports the project.

| File | Role | License | Source |
|---|---|---|---|
| `Schoolboy.glb` | Main student mascot | CC0 1.0 | https://gobkit.com/freebies/human019/Schoolboy.glb |
| `TinToyRobot.glb` | Robot companion | CC0 1.0 | https://gobkit.com/freebies/human018/TinToyRobot.glb |
| `CuteCat.glb` | Cat companion in the right profile panel | CC0 1.0 | https://grab3d.com/models/animals/cute-cat/ |

The student and robot are rigged GLB 2.0 characters with named animation clips. The menu plays their idle and greeting animations.

The cat is a lightweight stylized grey tabby: 10,812 triangles, 2K PBR textures and a sitting pose. It is a static mesh without a skeleton or animation clips. The menu adds a gentle floating/swaying idle motion and an interactive tap bounce; these are procedural scene animations, not skeletal cat animations.

Grab3D publishes the model under CC0 1.0. The download script also saves the model's original `LICENSE.txt` and `manifest.json`, then verifies the GLB 2.0 header, mesh primitives, published file size and CC0 license before Godot import.

The binary GLBs are downloaded during CI and are not committed to Git. To prepare assets locally, run `bash godot/scripts/download_cc0_models.sh`.

#!/usr/bin/env bash
set -euo pipefail

GODOT_BIN="${1:-./Godot_v4.7.2-stable_linux.x86_64}"
PROJECT_DIR="${2:-godot}"
PROJECT_FILE="$PROJECT_DIR/project.godot"
BACKUP="$(mktemp)"

cp "$PROJECT_FILE" "$BACKUP"
restore_project() {
  cp "$BACKUP" "$PROJECT_FILE"
  rm -f "$BACKUP"
}
trap restore_project EXIT

# On a clean checkout Godot loads project.godot before its first filesystem
# scan. A custom Theme referencing a not-yet-imported TTF therefore logs a
# false missing-resource error. Bootstrap the import cache without the custom
# theme, restore the setting, then run a second import with the real theme.
python3 - "$PROJECT_FILE" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
text = p.read_text()
text = text.replace('\n[gui]\ntheme/custom="res://resources/default_theme.tres"\n', '\n')
p.write_text(text)
PY

"$GODOT_BIN" --headless --path "$PROJECT_DIR" --import --quit
restore_project
trap - EXIT

# This second pass must load the restored theme and imported font cleanly.
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --import --quit

#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
FONT_DIR="$PROJECT_ROOT/assets/fonts"
mkdir -p "$FONT_DIR"

# Use a static TrueType build: Godot's FontFile importer can load it reliably
# in headless CI and on Android. Noto Sans includes Cyrillic and extended
# Cyrillic glyphs used by Tatar.
FONT_URL="https://raw.githubusercontent.com/notofonts/noto-fonts/main/hinted/ttf/NotoSans/NotoSans-Regular.ttf"
FONT_FILE="$FONT_DIR/NotoSans-Regular.ttf"
FONT_BASE="https://raw.githubusercontent.com/google/fonts/2984c575fdce412ee02b2baaba67672b9a9434d8/ofl/notosans"

curl --fail --location --retry 3 "$FONT_URL" --output "$FONT_FILE"
python3 - "$FONT_FILE" <<'PY'
import pathlib, sys
font = pathlib.Path(sys.argv[1]).read_bytes()
if len(font) < 100_000 or font[:4] not in (b"\x00\x01\x00\x00", b"OTTO"):
    raise SystemExit("Downloaded Noto Sans file is not a valid static TrueType/OpenType font")
print(f"Verified static Noto Sans font: {len(font):,} bytes")
PY

curl --fail --location --retry 3 "${FONT_BASE}/OFL.txt" --output "$FONT_DIR/OFL.txt"
echo "Verified Noto Sans static font and SIL Open Font License."

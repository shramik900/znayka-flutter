#!/usr/bin/env bash
set -euo pipefail

FONT_DIR="godot/assets/fonts"
mkdir -p "$FONT_DIR"

FONT_REVISION="2984c575fdce412ee02b2baaba67672b9a9434d8"
FONT_BASE="https://raw.githubusercontent.com/google/fonts/${FONT_REVISION}/ofl/notosans"
FONT_FILE="$FONT_DIR/NotoSans-VF.ttf"
EXPECTED_SHA256="bfb7bb691513f12e734dc346c03a03f784912432d7e3fa8e56efcf906fe86b3d"

curl --fail --location --retry 3 "${FONT_BASE}/NotoSans%5Bwdth%2Cwght%5D.ttf" --output "$FONT_FILE"
echo "${EXPECTED_SHA256}  ${FONT_FILE}" | sha256sum --check --status

curl --fail --location --retry 3 "${FONT_BASE}/OFL.txt" --output "$FONT_DIR/OFL.txt"
echo "Verified Noto Sans variable font and SIL Open Font License."

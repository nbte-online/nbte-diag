#!/usr/bin/env bash
# Build Diag: no binary, only the files App Installer uses (nbtapp.ini headless=yes, audience=admin), staged as-is.
set -euo pipefail
cd "$(dirname "$0")"
OUT=${1:-../../packages/Diag}
mkdir -p "$OUT"
cp res/nbtapp.ini res/diag.conf res/diag.sh "$OUT/"
chmod 755 "$OUT/diag.sh"
cat VERSION > "$OUT/version.txt"
echo "staged in $OUT"

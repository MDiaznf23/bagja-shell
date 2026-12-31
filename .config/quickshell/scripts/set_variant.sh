#!/bin/bash
# Simpan varian m3wal, lalu jalankan engine-nya pada wallpaper yang sedang dipakai.
VARIANT=$(echo "$1" | tr '[:upper:]' '[:lower:]')
CONFIG="$HOME/.config/m3-colors/m3-colors.conf"

if [ ! -f "$CONFIG" ]; then
  echo "[set_variant] config not found: $CONFIG" >&2
  exit 1
fi
sed -i "s/^variant *=.*/variant = $VARIANT/" "$CONFIG"

# set_engine.sh yang mencari wallpapernya, supaya caranya selalu sama
exec bash "$(dirname "$(readlink -f "$0")")/set_engine.sh" m3wal

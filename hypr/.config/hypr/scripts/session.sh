#!/usr/bin/env bash
# Arranque del escritorio: fondo + colores, y después la barra y las notificaciones
# (así ya encuentran sus archivos de colores generados).
#
# Fondos en $WALLPAPER_DIR (por defecto ~/Pictures/Wallpapers).
# Wallpaper animado (linux-wallpaperengine): en local.lua pon
#   hl.env("WALLPAPER_ENGINE", "1")
set -u
scripts="$(dirname "$(realpath "$0")")"
dir="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
current="$HOME/.cache/wallpaper/current"

pgrep -x awww-daemon >/dev/null || { awww-daemon >/dev/null 2>&1 & }
for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done

img=""
if [[ -e "$current" ]]; then
    img="$current"
else
    img="$(find "$dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | shuf -n1)"
fi

if [[ -n "$img" ]]; then
    "$scripts/theme.sh" "$img"
fi

if [[ "${WALLPAPER_ENGINE:-0}" == "1" ]]; then
    "$scripts/wallpaper.sh" &
fi

pgrep -x waybar >/dev/null || waybar >/dev/null 2>&1 &
pgrep -x mako   >/dev/null || mako   >/dev/null 2>&1 &

#!/usr/bin/env bash
# Lanza el wallpaper animado limitando FPS (menos GPU/temperatura).
# Se puede ajustar con variables en local.conf, p. ej.:
#   env = WALLPAPER_ID,3725142524
#   env = WALLPAPER_FPS,24
#   env = WALLPAPER_SCREEN,eDP-1
set -u

WALLPAPER_ID="${WALLPAPER_ID:-3725142524}"
WALLPAPER_SCREEN="${WALLPAPER_SCREEN:-eDP-1}"
WALLPAPER_FPS="${WALLPAPER_FPS:-30}"

if ! command -v linux-wallpaperengine >/dev/null 2>&1; then
    echo "wallpaper.sh: linux-wallpaperengine no está instalado, se omite." >&2
    exit 0
fi

pkill -x linux-wallpaperengine 2>/dev/null || true
exec linux-wallpaperengine --silent --fps "$WALLPAPER_FPS" \
    --screen-root "$WALLPAPER_SCREEN" "$WALLPAPER_ID"

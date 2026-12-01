#!/usr/bin/env bash
# Lanza el wallpaper animado limitando FPS (menos GPU/temperatura).
# Opcional: requiere linux-wallpaperengine y que el wallpaper esté descargado
# (Steam Workshop). Si algo falta, no hace nada y Hyprland sigue normal.
# Ajustes en local.lua, p. ej.:
#   hl.env("WALLPAPER_ID", "3725142524")
#   hl.env("WALLPAPER_FPS", "24")
#   hl.env("WALLPAPER_SCREEN", "eDP-1")   (si no se define, usa todos los monitores)
set -u

WALLPAPER_ID="${WALLPAPER_ID:-3725142524}"
WALLPAPER_FPS="${WALLPAPER_FPS:-30}"

command -v linux-wallpaperengine >/dev/null 2>&1 || exit 0

if [[ -n "${WALLPAPER_SCREEN:-}" ]]; then
    screens=("$WALLPAPER_SCREEN")
else
    mapfile -t screens < <(hyprctl monitors 2>/dev/null | awk '/^Monitor /{print $2}')
fi
[[ ${#screens[@]} -gt 0 ]] || exit 0

args=(--silent --fps "$WALLPAPER_FPS")
for s in "${screens[@]}"; do args+=(--screen-root "$s"); done

pkill -x linux-wallpaperengine 2>/dev/null || true
exec linux-wallpaperengine "${args[@]}" "$WALLPAPER_ID"

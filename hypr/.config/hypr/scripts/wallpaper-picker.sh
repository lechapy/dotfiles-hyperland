#!/usr/bin/env bash
# Selector de fondos en carrusel (rofi). Atajo: SUPER + W
# Agrega más imágenes a ~/Pictures/Wallpapers y aparecen solas.
set -u
scripts="$(dirname "$(realpath "$0")")"
dir="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
thumbs="$HOME/.cache/wallpaper/thumbs"
mkdir -p "$thumbs"

pkill -x rofi && exit 0

mapfile -t files < <(find "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
[[ ${#files[@]} -gt 0 ]] || { notify-send "Fondos" "No hay imágenes en $dir"; exit 1; }

# Miniaturas verticales (solo las que faltan o cambiaron), en paralelo
make_thumb() {
    local f="$1" t="$2/$(basename "${1%.*}").jpg"
    [[ -f "$t" && "$t" -nt "$f" ]] && return
    magick "$f[0]" -resize 360x640^ -gravity center -extent 360x640 -quality 85 "$t" 2>/dev/null
}
export -f make_thumb
printf '%s\0' "${files[@]}" | xargs -0 -P "$(nproc)" -I{} bash -c 'make_thumb "$1" "$2"' _ {} "$thumbs"

# Fila del fondo actual para empezar ahí
current="$(realpath "$HOME/.cache/wallpaper/current" 2>/dev/null)"
row=0
for i in "${!files[@]}"; do [[ "${files[$i]}" == "$current" ]] && row=$i; done

pick="$(for f in "${files[@]}"; do
    printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$thumbs/$(basename "${f%.*}").jpg"
done | rofi -dmenu -i -show-icons -theme wallpaper -selected-row "$row" -p "")"

[[ -n "$pick" ]] && exec "$scripts/theme.sh" "$dir/$pick"

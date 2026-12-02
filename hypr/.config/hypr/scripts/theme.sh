#!/usr/bin/env bash
# Pone un fondo y recolorea todo el escritorio con sus colores (matugen).
# Uso: theme.sh <imagen>
set -u

img="$(realpath -e "${1:?Uso: theme.sh <imagen>}")" || exit 1
cache="$HOME/.cache/wallpaper"
mkdir -p "$cache"

# 1. Fondo con transición
awww img "$img" \
    --transition-type grow --transition-pos center \
    --transition-duration 1.2 --transition-fps 144 >/dev/null 2>&1 &

ln -sfn "$img" "$cache/current"

# 2. Paleta de colores -> hyprland, hyprlock, waybar, rofi, kitty, mako, wlogout,
#    GTK, Qt/Dolphin, btop, cava, swayosd y nvim
matugen image "$img" --source-color-index 0 --mode dark --type scheme-tonal-spot -q

# 3. Imagen circular para fastfetch
magick "$img[0]" -resize 512x512^ -gravity center -extent 512x512 \
    \( -size 512x512 xc:black -fill white -draw "circle 256,256 256,2" \) \
    -alpha off -compose CopyOpacity -composite "$cache/fastfetch.png" 2>/dev/null &

# 4. Íconos del menú de energía teñidos con el color del texto
fg="$(sed -n 's/^@define-color on_surface \(#[0-9a-fA-F]*\);/\1/p' "$HOME/.config/wlogout/colors.css")"
if [[ -n "$fg" ]]; then
    mkdir -p "$HOME/.config/wlogout/icons"
    for i in lock logout suspend reboot shutdown; do
        magick "/usr/share/wlogout/icons/$i.png" -fill "$fg" -colorize 100 \
            "$HOME/.config/wlogout/icons/$i.png" 2>/dev/null &
    done
fi

# 5. Recargar lo que esté corriendo
pkill -SIGUSR2 -x waybar 2>/dev/null
pgrep -x mako >/dev/null && makoctl reload 2>/dev/null
pkill -SIGUSR1 -x kitty 2>/dev/null
pkill -SIGUSR1 -x nvim 2>/dev/null
pkill -SIGUSR1 -x cava 2>/dev/null
if pgrep -x swayosd-server >/dev/null; then
    pkill -x swayosd-server; (setsid swayosd-server >/dev/null 2>&1 &)
fi
hyprctl reload >/dev/null 2>&1
wait

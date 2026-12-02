#!/usr/bin/env bash
# Menú de energía con botones circulares centrados (wlogout).
# Calcula los márgenes según la pantalla para que los botones queden redondos.
pkill -x wlogout && exit 0

read -r w h scale < <(hyprctl monitors -j | jq -r '.[] | select(.focused) | "\(.width) \(.height) \(.scale)"')
w=$(awk -v a="$w" -v s="$scale" 'BEGIN{printf "%d", a/s}')
h=$(awk -v a="$h" -v s="$scale" 'BEGIN{printf "%d", a/s}')

n=5 size=150 gap=40
side=$(( (w - n*size - (n-1)*gap) / 2 ))
top=$(( (h - size) / 2 ))

exec wlogout --protocol layer-shell -b "$n" -c "$gap" -r 0 \
    -L "$side" -R "$side" -T "$top" -B "$top"

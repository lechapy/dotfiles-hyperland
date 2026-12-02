#!/usr/bin/env bash
# Actualizaciones pendientes (repos oficiales + AUR), en JSON para Waybar.
# Si no hay ninguna, devuelve texto vacío y Waybar oculta el módulo.
# Requiere pacman-contrib (checkupdates) y, opcionalmente, yay.
official=0
aur=0
command -v checkupdates >/dev/null 2>&1 && official=$(checkupdates 2>/dev/null | wc -l)
command -v yay >/dev/null 2>&1 && aur=$(yay -Qum 2>/dev/null | wc -l)
total=$((official + aur))
if [[ $total -gt 0 ]]; then
    printf '{"text":"󰚰 %d","tooltip":"%d oficiales, %d AUR"}\n' "$total" "$official" "$aur"
else
    echo '{"text":""}'
fi

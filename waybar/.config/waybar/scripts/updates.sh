#!/usr/bin/env bash
# Cantidad de actualizaciones pendientes (repos oficiales + AUR).
# Requiere pacman-contrib (checkupdates) y, opcionalmente, yay.
official=0
aur=0
command -v checkupdates >/dev/null 2>&1 && official=$(checkupdates 2>/dev/null | wc -l)
command -v yay >/dev/null 2>&1 && aur=$(yay -Qum 2>/dev/null | wc -l)
echo $((official + aur))

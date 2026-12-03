#!/bin/bash
# Selector de redes wifi: lista TODAS las redes visibles (no solo las guardadas) y conecta.
notify-send -t 1500 "Wifi" "Buscando redes…" 2>/dev/null
nmcli dev wifi rescan 2>/dev/null; sleep 1.5
lista=$(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list \
  | awk -F: '$2!="" && !v[$2]++ {printf "%s %s  (%s%%) %s\n", ($1=="*"?"●":" "), $2, $3, ($4==""?"abierta":"")}')
sel=$(printf '%s\n' "$lista" | rofi -dmenu -i -p "󰖩 Wifi" -no-custom) || exit 0
ssid=$(sed -E 's/^(●| ) //; s/  \([0-9]+%\).*$//' <<<"$sel")
if nmcli -t -f NAME con show | grep -Fxq "$ssid"; then
  nmcli con up id "$ssid"
else
  pass=$(rofi -dmenu -password -p "Clave de $ssid" -lines 0) || exit 0
  nmcli dev wifi connect "$ssid" password "$pass"
fi && notify-send "Wifi" "Conectado a $ssid" || notify-send "Wifi" "No se pudo conectar a $ssid"

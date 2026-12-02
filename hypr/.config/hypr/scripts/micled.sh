#!/usr/bin/env bash
# LED de la tecla del micrófono (F4): prendido solo si el micrófono que usas está silenciado.
# Requiere la regla udev /etc/udev/rules.d/90-micmute-led.rules (da permiso de escritura al LED).
led=/sys/class/leds/hda::micmute/brightness
[[ -w $led ]] || exit 0
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/micled.lock"
flock -n 9 || exit 0   # ya corre otro
update() {
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q MUTED; then
        echo 1 > "$led"
    else
        echo 0 > "$led"
    fi
}
update
pactl subscribe 2>/dev/null | grep --line-buffered -E "on (source|server)" | while read -r _; do update; done

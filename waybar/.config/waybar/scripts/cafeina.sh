#!/usr/bin/env bash
# Modo cafeína: mientras está activo, el PC no baja el brillo, no se bloquea, no apaga la pantalla,
# no se suspende y tampoco se suspende al cerrar la tapa.
# Usa systemd-inhibit, que respetan hypridle y logind.
#   cafeina.sh          -> estado en JSON para Waybar
#   cafeina.sh toggle   -> activar / desactivar
PIDF="${XDG_RUNTIME_DIR:-/tmp}/cafeina.pid"

activo() { [[ -f $PIDF ]] && kill -0 "$(<"$PIDF")" 2>/dev/null; }

if [[ ${1:-} == toggle ]]; then
    if activo; then
        kill "$(<"$PIDF")" 2>/dev/null
        rm -f "$PIDF"
        notify-send -a "Cafeína" -i weather-clear-night "󰾪  Cafeína desactivada" "El PC vuelve a bloquearse y suspenderse solo."
    else
        setsid -f systemd-inhibit --what=idle:sleep:handle-lid-switch --who="Cafeína" \
            --why="Modo cafeína activado desde Waybar" --mode=block sleep infinity >/dev/null 2>&1
        sleep 0.3
        pgrep -nf "systemd-inhibit --what=idle:sleep:handle-lid-switch --who=Cafeína" >"$PIDF"
        notify-send -a "Cafeína" -i weather-clear "󰅶  Cafeína activada" "La pantalla no se apaga y el PC no se suspende, ni al cerrar la tapa."
    fi
    pkill -RTMIN+9 waybar
    exit 0
fi

if activo; then
    echo '{"text":"󰅶","class":"on","tooltip":"Cafeína ACTIVADA\nNo se bloquea, no apaga la pantalla ni se suspende (ni con la tapa cerrada)\nClic para desactivar"}'
else
    echo '{"text":"󰾪","class":"off","tooltip":"Cafeína desactivada\nClic para que el PC no se apague ni se suspenda"}'
fi

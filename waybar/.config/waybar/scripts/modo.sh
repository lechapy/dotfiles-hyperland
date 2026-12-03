#!/usr/bin/env bash
# Modo de energía para Waybar: ahorro (1) · equilibrado (2) · turbo (3).
# Sin argumento: muestra el modo con una barrita de 3 pasos.
#   ciclo  → ahorro → equilibrado → turbo → ahorro (clic)
#   subir  → un paso hacia turbo   (rueda arriba)
#   bajar  → un paso hacia ahorro  (rueda abajo)
# Cambia el modo con /usr/local/bin/modo-energia (sudo sin contraseña), que
# escribe el perfil del firmware y la preferencia de la CPU.
# El firmware Acer rechaza "performance" (EIO); Turbo usa entonces
# "balanced-performance". Con batería, Turbo no se permite.
P=/sys/firmware/acpi/platform_profile
cargador() { cat /sys/class/power_supply/A*/online 2>/dev/null | grep -q 1; }

modos=(ahorro equilibrado turbo)
nombres=("Modo ahorro" "Modo equilibrado" "Modo Turbo")
iconos=(power-profile-power-saver-symbolic power-profile-balanced-symbolic power-profile-performance-symbolic)

AYUDANTE=/usr/local/bin/modo-energia  # sistema/acer-nitro/instalar.sh
perfiles=(power-saver balanced performance)  # sin ayudante: power-profiles-daemon

nivel() {  # 0, 1 o 2: estado real del firmware si hay ayudante
    if [[ -x $AYUDANTE ]]; then
        case "$(cat $P)" in
            low-power|quiet) echo 0 ;; performance|balanced-performance) echo 2 ;; *) echo 1 ;;
        esac
    else
        case "$(powerprofilesctl get)" in
            power-saver) echo 0 ;; performance) echo 2 ;; *) echo 1 ;;
        esac
    fi
}

osd() {  # $1 = nivel, $2 = mensaje opcional
    swayosd-client --custom-segmented-progress "$(( $1 + 1 )):3" \
        --custom-progress-text "${2:-${nombres[$1]}}" \
        --custom-icon "${iconos[$1]}"
}

if [[ $1 =~ ^(ciclo|subir|bajar)$ ]]; then
    actual=$(nivel)
    case "$1" in
        ciclo) nuevo=$(( (actual + 1) % 3 )) ;;
        subir) nuevo=$(( actual < 2 ? actual + 1 : 2 )) ;;
        bajar) nuevo=$(( actual > 0 ? actual - 1 : 0 )) ;;
    esac
    if (( nuevo == 2 )) && ! cargador; then
        osd 2 "Turbo necesita el cargador"
        sleep 1.2
        [[ $1 == ciclo ]] && nuevo=0 || nuevo=$actual
    fi
    if (( nuevo != actual )); then
        if [[ -x $AYUDANTE ]]; then
            sudo -n "$AYUDANTE" "${modos[$nuevo]}" >/dev/null 2>&1
        else
            powerprofilesctl set "${perfiles[$nuevo]}" 2>/dev/null
        fi
    fi
    real=$(nivel)
    if (( real != nuevo )); then
        osd "$real" "${nombres[$nuevo]} no se pudo activar"
    else
        osd "$real"
    fi
    pkill -RTMIN+10 -x waybar
    exit 0
fi

n=$(nivel)
barra=""
for i in 0 1 2; do (( i <= n )) && barra+="▰" || barra+="▱"; done
case $n in
    2) icono="󰓅"; clase=turbo;       t="Modo: Turbo ($(cat $P 2>/dev/null || powerprofilesctl get))" ;;
    0) icono="󰾆"; clase=ahorro;      t="Modo: ahorro" ;;
    *) icono="󰾅"; clase=equilibrado; t="Modo: equilibrado" ;;
esac
t+="\\nClic: siguiente modo · Rueda: subir/bajar"
cargador || t+="\\n(Turbo solo con cargador)"
echo "{\"text\":\"$icono $barra\",\"tooltip\":\"$t\",\"class\":\"$clase\"}"

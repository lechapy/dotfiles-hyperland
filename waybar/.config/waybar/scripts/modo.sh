#!/usr/bin/env bash
# Modo de energía para Waybar: ahorro (1) · equilibrado (2) · turbo (3).
# Sin argumento: muestra el modo con una barrita de 3 pasos.
#   ciclo  → ahorro → equilibrado → turbo → ahorro (clic)
#   subir  → un paso hacia turbo   (rueda arriba)
#   bajar  → un paso hacia ahorro  (rueda abajo)
# El firmware Acer solo permite Turbo (performance) con el cargador conectado.
cargador() { cat /sys/class/power_supply/A*/online 2>/dev/null | grep -q 1; }

perfiles=(power-saver balanced performance)
nombres=("Modo ahorro" "Modo equilibrado" "Modo Turbo")
iconos=(power-profile-power-saver-symbolic power-profile-balanced-symbolic power-profile-performance-symbolic)

nivel() {  # 0, 1 o 2
    case "$(powerprofilesctl get)" in
        power-saver) echo 0 ;; performance) echo 2 ;; *) echo 1 ;;
    esac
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
        # Muestra la barra llena un instante para que se vea, y avisa.
        osd 2 "Turbo necesita el cargador"
        sleep 1.2
        [[ $1 == ciclo ]] && nuevo=0 || nuevo=$actual
    fi
    (( nuevo != actual )) && powerprofilesctl set "${perfiles[$nuevo]}"
    osd "$nuevo"
    pkill -RTMIN+10 -x waybar
    exit 0
fi

n=$(nivel)
barra=""
for i in 0 1 2; do (( i <= n )) && barra+="▰" || barra+="▱"; done
case $n in
    2) icono="󰓅"; clase=turbo;       t="Modo: Turbo (máximo rendimiento)" ;;
    0) icono="󰾆"; clase=ahorro;      t="Modo: ahorro" ;;
    *) icono="󰾅"; clase=equilibrado; t="Modo: equilibrado" ;;
esac
t+="\\nClic: siguiente modo · Rueda: subir/bajar"
cargador || t+="\\n(Turbo solo con cargador)"
echo "{\"text\":\"$icono $barra\",\"tooltip\":\"$t\",\"class\":\"$clase\"}"

#!/usr/bin/env bash
# Temperatura del CPU para Waybar (JSON). Funciona en AMD (k10temp/zenpower)
# e Intel (coretemp) sin importar el número de hwmon. Si no encuentra sensor,
# devuelve texto vacío y Waybar oculta el módulo.
root="${HWMON_ROOT:-/sys/class/hwmon}"
for h in "$root"/hwmon*; do
    name="$(cat "$h/name" 2>/dev/null)" || continue
    case "$name" in
        k10temp|coretemp|zenpower|cpu_thermal)
            [[ -r "$h/temp1_input" ]] || continue
            t=$(( $(cat "$h/temp1_input") / 1000 ))
            cls=""
            [[ $t -ge 80 ]] && cls="critical"
            printf '{"text":"(%d°C)","class":"%s","tooltip":false}\n' "$t" "$cls"
            exit 0
            ;;
    esac
done
echo '{"text":""}'

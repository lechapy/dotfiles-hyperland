#!/usr/bin/env bash
# RPM de los ventiladores Acer (acer_wmi predator_v4). Sin sensor: texto vacío y Waybar lo oculta.
for h in /sys/class/hwmon/hwmon*; do
    [[ $(<"$h/name") == acer ]] || continue
    f1=$(cat "$h/fan1_input" 2>/dev/null); f2=$(cat "$h/fan2_input" 2>/dev/null); f1=${f1:-0}; f2=${f2:-0}
    prof=$(</sys/firmware/acpi/platform_profile)
    cls=""; [[ $prof == performance ]] && cls="turbo"
    printf '{"text":"%d","tooltip":"CPU %d rpm · GPU %d rpm\\nModo: %s","class":"%s"}\n' \
        "$(( f1 > f2 ? f1 : f2 ))" "$f1" "$f2" "$prof" "$cls"
    exit 0
done
echo '{"text":""}'

#!/usr/bin/env bash
# Modo avión: si hay algo prendido lo apaga todo (wifi + bluetooth); si no, lo prende todo.
sleep 0.2   # por si el firmware ya cambió algo solo
if rfkill -rn -o SOFT | grep -q '^unblocked'; then
    rfkill block all
    swayosd-client --custom-message "Modo avión activado" --custom-icon airplane-mode-symbolic
else
    rfkill unblock all
    swayosd-client --custom-message "Modo avión desactivado" --custom-icon network-wireless-symbolic
fi

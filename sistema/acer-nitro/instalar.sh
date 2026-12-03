#!/usr/bin/env bash
# Modo Turbo de verdad y Turbo automático con cargador para Acer Nitro (acer_wmi predator_v4).
#   modo-energia           cambia platform_profile + preferencia de la CPU (lo usa waybar/scripts/modo.sh)
#   turbo-auto             Turbo con cargador, equilibrado con batería
#   99-turbo-cargador.rules  lo llama al enchufar/desenchufar
#   turbo-auto.service     lo aplica al arrancar (después de power-profiles-daemon)
#   turbo-auto-sleep       lo aplica al despertar de la suspensión
set -e
cd "$(dirname "$0")"
[[ -e /sys/firmware/acpi/platform_profile ]] || { echo "Este equipo no tiene platform_profile; no se instala." >&2; exit 1; }
sudo install -m 755 modo-energia turbo-auto /usr/local/bin/
sudo install -m 644 99-turbo-cargador.rules /etc/udev/rules.d/
sudo install -m 644 turbo-auto.service /etc/systemd/system/
sudo install -m 755 turbo-auto-sleep /usr/lib/systemd/system-sleep/turbo-auto
echo "$USER ALL=(root) NOPASSWD: /usr/local/bin/modo-energia" | sudo tee /etc/sudoers.d/modo-energia >/dev/null
sudo chmod 440 /etc/sudoers.d/modo-energia
sudo visudo -c -f /etc/sudoers.d/modo-energia
sudo udevadm control --reload
sudo systemctl daemon-reload
sudo systemctl enable --now turbo-auto.service
echo "Listo."

#!/usr/bin/env bash
# Uso de la GPU que dibuja el escritorio (amdgpu/i915 exponen gpu_busy_percent).
# No consulta la NVIDIA a propósito: hacerlo la despertaría y gastaría batería.
for f in /sys/class/drm/card*/device/gpu_busy_percent; do
    [[ -r "$f" ]] || continue
    printf '{"text":"GPU %d%%","tooltip":false}\n' "$(<"$f")"
    exit 0
done
echo '{"text":""}'

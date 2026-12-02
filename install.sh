#!/usr/bin/env bash
# Instalador de dotfiles (Arch Linux + Hyprland).
# Uso: ./install.sh [opciones]   (ver --help)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(hypr waybar matugen rofi kitty wlogout fastfetch bash starship tmux nvim yazi)
HYPR_DIR="$REPO_DIR/hypr/.config/hypr"
BACKUP_DIR="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
DO_PACKAGES=1
DO_SERVICES=1
DO_OPTIONAL=0
FAILED=()
HAS_NVIDIA=0
HAS_OTHER_GPU=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<USAGE
Uso: ./install.sh [opciones]
  --no-packages    no instalar paquetes (solo enlazar configuración)
  --no-services    no habilitar servicios ni tocar grupos de usuario
  --with-optional  instalar también packages-optional.txt (wallpaper animado)
  -h, --help       mostrar esta ayuda
USAGE
}

for arg in "$@"; do
    case "$arg" in
        --no-packages)   DO_PACKAGES=0 ;;
        --no-services)   DO_SERVICES=0 ;;
        --with-optional) DO_OPTIONAL=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage; die "Opción desconocida: $arg" ;;
    esac
done

# --------------------------------------------------------------- chequeos ---
preflight() {
    [[ $EUID -ne 0 ]] || die "No ejecutes este script como root (usa tu usuario normal con sudo)."
    if [[ $DO_PACKAGES -eq 1 ]]; then
        command -v pacman &>/dev/null \
            || die "No se encontró pacman: este instalador de paquetes es solo para Arch. En otra distro usa --no-packages."
    fi
    if [[ $DO_PACKAGES -eq 1 || $DO_SERVICES -eq 1 ]]; then
        command -v sudo &>/dev/null \
            || die "sudo no está instalado. Instálalo como root (pacman -S sudo) y agrega tu usuario al grupo wheel."
    fi
}

# Detecta GPUs leyendo sysfs (sin depender de lspci). DRM_ROOT existe para poder probarlo.
detect_gpus() {
    local f vendor
    for f in "${DRM_ROOT:-/sys/class/drm}"/card?/device/vendor; do
        [[ -r "$f" ]] || continue
        vendor="$(<"$f")"
        case "$vendor" in
            0x10de) HAS_NVIDIA=1 ;;
            *)      HAS_OTHER_GPU=1 ;;
        esac
    done
    if [[ $HAS_NVIDIA -eq 1 && $HAS_OTHER_GPU -eq 1 ]]; then
        log "GPU detectada: híbrida (NVIDIA + otra). El escritorio usará la iGPU."
    elif [[ $HAS_NVIDIA -eq 1 ]]; then
        log "GPU detectada: solo NVIDIA."
    else
        log "GPU detectada: sin NVIDIA."
    fi
}

# ---------------------------------------------------------------- paquetes ---
install_one() {
    local p="$1"
    pacman -Qq "$p" &>/dev/null && return 0
    if pacman -Si "$p" &>/dev/null; then
        sudo pacman -S --needed --noconfirm "$p" && return 0
    elif command -v yay &>/dev/null; then
        yay -S --needed --noconfirm "$p" && return 0
    fi
    return 1
}

bootstrap_yay() {
    command -v yay &>/dev/null && return 0
    local reply=""
    read -r -p "yay (AUR helper) no está instalado. ¿Instalarlo ahora? [s/N] " reply || true
    [[ "$reply" =~ ^[sSyY]$ ]] || { warn "Sin yay se omitirán los paquetes del AUR."; return 0; }
    local tmp; tmp="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
}

install_list() {
    local file="$1" line alt ok
    local -a alts
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%%#*}"; line="${line//[[:space:]]/}"
        [[ -z "$line" ]] && continue
        ok=0
        IFS='|' read -ra alts <<< "$line"
        for alt in "${alts[@]}"; do
            if install_one "$alt"; then ok=1; break; fi
        done
        [[ $ok -eq 1 ]] || FAILED+=("$line")
    done < "$file"
}

install_packages() {
    log "Actualizando el sistema (pacman -Syu) para evitar actualizaciones parciales..."
    sudo pacman -Syu --noconfirm
    log "Instalando paquetes base (git, stow, base-devel)..."
    sudo pacman -S --needed --noconfirm git stow base-devel
    bootstrap_yay

    log "Instalando paquetes de packages.txt..."
    install_list "$REPO_DIR/packages.txt"

    if [[ $HAS_NVIDIA -eq 1 ]]; then
        log "Instalando utilidades para NVIDIA..."
        install_list <(printf 'nvtop\n')
        # Aceleración de video por hardware en solo-NVIDIA (la usa LIBVA_DRIVER_NAME).
        [[ $HAS_OTHER_GPU -eq 0 ]] && install_list <(printf 'libva-nvidia-driver\n')
        # prime-run solo tiene sentido en laptops híbridas.
        [[ $HAS_OTHER_GPU -eq 1 ]] && install_list <(printf 'nvidia-prime\n')
        pacman -Qq nvidia-utils &>/dev/null || warn \
"No se detectó el driver NVIDIA. Instálalo antes de iniciar Hyprland:
    sudo pacman -S nvidia-open nvidia-utils     (GPUs RTX 20xx en adelante; con otro kernel: nvidia-open-dkms)
  Más info: wiki.archlinux.org/title/NVIDIA y wiki.hypr.land (sección NVIDIA)."
    fi

    if [[ $DO_OPTIONAL -eq 1 ]]; then
        log "Instalando paquetes opcionales..."
        install_list "$REPO_DIR/packages-optional.txt"
    fi
}

# ------------------------------------------------------------ enlazar conf ---
backup_existing() {
    local target="$1"
    if [[ -L "$target" ]]; then
        # Si ya apunta a este repo no hay nada que respaldar.
        if [[ "$(readlink -f "$target")" == "$REPO_DIR"/* ]]; then return 0; fi
    elif [[ ! -e "$target" ]]; then
        return 0
    fi
    local dest="$BACKUP_DIR/${target#"$HOME"/}"
    mkdir -p "$(dirname "$dest")"
    log "Respaldando $target -> $dest"
    mv "$target" "$dest"
}

# local.lua: ajustes propios de este PC (no versionado). Se crea una vez.
setup_local_conf() {
    local f="$HYPR_DIR/local.lua"
    [[ -e "$f" ]] || cat > "$f" <<'LOCAL'
-- Ajustes de ESTE PC (no se sube a git). Se carga al final de hyprland.lua. Ejemplos:
--   hl.config({ input = { kb_layout = "us" } })
--   hl.env("WALLPAPER_ID", "3725142524")
--   hl.env("WALLPAPER_FPS", "24")
LOCAL
    # PC solo con NVIDIA (sin iGPU): Hyprland necesita estas variables.
    if [[ $HAS_NVIDIA -eq 1 && $HAS_OTHER_GPU -eq 0 ]] && ! grep -q "NVIDIA-only" "$f"; then
        log "PC solo-NVIDIA: agregando variables de entorno a local.lua"
        cat >> "$f" <<'NV'

-- --- NVIDIA-only (generado por install.sh: este PC no tiene iGPU) ---
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
NV
    fi
}

link_configs() {
    command -v stow &>/dev/null || die "stow no está instalado (ejecuta sin --no-packages o instálalo)."
    mkdir -p "$HOME/.config"
    setup_local_conf

    # Scripts ejecutables.
    find "$REPO_DIR" -path "$REPO_DIR/.git" -prune -o -type f -name '*.sh' -exec chmod +x {} +

    local pkg
    for pkg in "${STOW_PACKAGES[@]}"; do
        # Respalda cada archivo propio que chocaría con el del repo
        # (~/.bashrc, ~/.config/starship.toml, ~/.config/kitty/kitty.conf, ...).
        local f rel
        while IFS= read -r -d '' f; do
            rel="${f#"$REPO_DIR/$pkg/"}"
            [[ -L "$HOME/$rel" ]] && continue
            [[ -f "$HOME/$rel" ]] && backup_existing "$HOME/$rel"
        done < <(find "$REPO_DIR/$pkg" -type f -print0)
        log "Enlazando $pkg..."
        stow -d "$REPO_DIR" -t "$HOME" -R "$pkg"
    done
}

system_setup() {
    local svc
    for svc in power-profiles-daemon bluetooth; do
        log "Habilitando servicio $svc..."
        sudo systemctl enable --now "$svc.service" || warn "No se pudo habilitar $svc."
    done
    # brightnessctl necesita el grupo video en algunos equipos.
    if ! id -nG "$USER" | tr ' ' '\n' | grep -qx video; then
        log "Agregando $USER al grupo video (requiere cerrar sesión para aplicarse)..."
        sudo usermod -aG video "$USER" || warn "No se pudo agregar al grupo video."
    fi
}

verify_config() {
    local bin=""
    bin="$(command -v Hyprland || command -v hyprland || true)"
    [[ -n "$bin" ]] || return 0
    log "Verificando la configuración de Hyprland..."
    "$bin" --verify-config -c "$HOME/.config/hypr/hyprland.lua" \
        || warn "Hyprland reportó problemas en la configuración (revisa el mensaje de arriba)."
}

# -------------------------------------------------------------------- main ---
log "Instalando dotfiles desde $REPO_DIR"
preflight
detect_gpus
[[ $DO_PACKAGES -eq 1 ]] && install_packages
link_configs
[[ $DO_SERVICES -eq 1 ]] && system_setup
verify_config

echo
if [[ ${#FAILED[@]} -gt 0 ]]; then
    warn "Paquetes que no se pudieron instalar (revísalos a mano):"
    printf '    - %s\n' "${FAILED[@]}" >&2
fi
[[ -d "$BACKUP_DIR" ]] && log "Tus configuraciones anteriores quedaron en $BACKUP_DIR"
log "Listo. Inicia Hyprland desde una TTY con el comando: start-hyprland"

#!/usr/bin/env bash
# Instalador de dotfiles (Arch Linux + Hyprland).
# Uso: ./install.sh [--no-packages] [--no-services] [-h]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(hypr waybar)
BACKUP_DIR="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
DO_PACKAGES=1
DO_SERVICES=1
FAILED=()

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<USAGE
Uso: ./install.sh [opciones]
  --no-packages   no instalar paquetes (solo enlazar configuración)
  --no-services   no habilitar servicios de systemd
  -h, --help      mostrar esta ayuda
USAGE
}

for arg in "$@"; do
    case "$arg" in
        --no-packages) DO_PACKAGES=0 ;;
        --no-services) DO_SERVICES=0 ;;
        -h|--help) usage; exit 0 ;;
        *) usage; die "Opción desconocida: $arg" ;;
    esac
done

[[ $EUID -ne 0 ]] || die "No ejecutes este script como root (usa tu usuario normal)."
[[ -f /etc/arch-release ]] || warn "No parece Arch Linux; la instalación de paquetes puede fallar."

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

install_packages() {
    log "Instalando paquetes base (git, stow, base-devel)..."
    sudo pacman -S --needed --noconfirm git stow base-devel
    bootstrap_yay

    log "Instalando paquetes de packages.txt..."
    local line alt ok
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%%#*}"; line="${line//[[:space:]]/}"
        [[ -z "$line" ]] && continue
        ok=0
        IFS='|' read -ra alts <<< "$line"
        for alt in "${alts[@]}"; do
            if install_one "$alt"; then ok=1; break; fi
        done
        [[ $ok -eq 1 ]] || FAILED+=("$line")
    done < "$REPO_DIR/packages.txt"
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
    mkdir -p "$BACKUP_DIR"
    log "Respaldando $target -> $BACKUP_DIR/"
    mv "$target" "$BACKUP_DIR/"
}

link_configs() {
    command -v stow &>/dev/null || die "stow no está instalado (ejecuta sin --no-packages o instálalo)."
    mkdir -p "$HOME/.config"

    # Archivo local (no versionado) para ajustes propios de cada máquina.
    touch "$REPO_DIR/hypr/.config/hypr/local.conf"

    # Scripts ejecutables.
    find "$REPO_DIR" -path "$REPO_DIR/.git" -prune -o -type f -name '*.sh' -exec chmod +x {} +

    local pkg
    for pkg in "${STOW_PACKAGES[@]}"; do
        backup_existing "$HOME/.config/$pkg"
        log "Enlazando $pkg..."
        stow -d "$REPO_DIR" -t "$HOME" -R "$pkg"
    done
}

enable_services() {
    log "Habilitando servicios (power-profiles-daemon)..."
    sudo systemctl enable --now power-profiles-daemon.service \
        || warn "No se pudo habilitar power-profiles-daemon."
}

# -------------------------------------------------------------------- main ---
log "Instalando dotfiles desde $REPO_DIR"
[[ $DO_PACKAGES -eq 1 ]] && install_packages
link_configs
[[ $DO_SERVICES -eq 1 ]] && enable_services

echo
if [[ ${#FAILED[@]} -gt 0 ]]; then
    warn "Paquetes que no se pudieron instalar (revísalos a mano):"
    printf '    - %s\n' "${FAILED[@]}" >&2
fi
[[ -d "$BACKUP_DIR" ]] && log "Tus configuraciones anteriores quedaron en $BACKUP_DIR"
log "Listo. Reinicia sesión o ejecuta 'hyprctl reload'."

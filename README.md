# Dotfiles: Hyprland + Waybar (Arch Linux)

Configuración de mi entorno de escritorio en Arch: **Hyprland**, **Waybar**, **hypridle/hyprlock**, **rofi** y **swayosd**.
Pensada para una laptop híbrida (iGPU AMD + dGPU NVIDIA), priorizando estabilidad, temperatura baja y que sea fácil de clonar.

## Instalación rápida

En un Arch recién instalado (con el driver NVIDIA ya puesto y el sistema actualizado con `sudo pacman -Syu`):

```bash
sudo pacman -S --needed git
git clone https://github.com/lechapy/dotfiles-hyperland.git ~/dotfiles-hyperland
cd ~/dotfiles-hyperland
./install.sh
```

El script:

1. Instala los paquetes de [`packages.txt`](packages.txt) (pacman y, si hace falta, AUR con `yay`).
2. Respalda tu configuración previa en `~/.config-backup/<fecha>/`.
3. Enlaza la configuración con **GNU Stow** (symlinks, así lo que editas en `~/.config` ya es el repo).
4. Habilita `power-profiles-daemon`.

Opciones: `./install.sh --no-packages` (solo enlazar) y `./install.sh --no-services`.

> El repo debe quedarse donde lo clonaste: `~/.config/hypr` y `~/.config/waybar` son enlaces hacia él.

## Estructura

```
.
├── install.sh            # instalador (paquetes + stow + respaldo)
├── dotsync.sh            # commit + push rápido
├── packages.txt          # lista de paquetes (pacman/AUR)
├── hypr/.config/hypr/
│   ├── hyprland.conf     # configuración principal
│   ├── monitors.conf     # monitores (nwg-displays)
│   ├── workspaces.conf   # workspaces (nwg-displays)
│   ├── hypridle.conf     # brillo, bloqueo, apagar pantalla, suspender
│   ├── hyprlock.conf     # pantalla de bloqueo
│   ├── local.conf        # overrides de esta máquina (NO versionado)
│   └── scripts/wallpaper.sh
└── waybar/.config/waybar/
    ├── config.jsonc
    ├── style.css
    └── scripts/updates.sh
```

Cada carpeta de primer nivel (`hypr`, `waybar`) es un *paquete de Stow*: su contenido replica la ruta dentro de `$HOME`.
Para agregar otra app, crea `app/.config/app/...` y añade `app` a `STOW_PACKAGES` en `install.sh`.

## Atajos principales (`SUPER` = Mod)

| Atajo | Acción |
|---|---|
| `SUPER + Q` | Terminal (kitty) |
| `SUPER + C` | Cerrar ventana |
| `SUPER + E` | Archivos (dolphin) |
| `SUPER + R` | Lanzador (rofi) |
| `SUPER + V` / `SUPER + F` | Flotante / pantalla completa |
| `SUPER + SHIFT + V` | Historial del portapapeles |
| `SUPER + Esc` | Bloquear pantalla |
| `SUPER + SHIFT + O` | Menú de energía (wlogout) |
| `SUPER + M` | Salir de Hyprland |
| `SUPER + h/j/k/l` | Workspaces 1-4 (`SHIFT` para mover la ventana) |
| `SUPER + 1..9` | Workspaces 1-9 (`SHIFT` para mover la ventana) |
| `SUPER + flechas` | Mover foco (`SHIFT` mueve la ventana) |
| `SUPER + click izq/der` | Mover / redimensionar ventana |
| `Print` / `SHIFT + Print` | Captura de pantalla / región |

## Ajustes por máquina

Todo lo que sea específico de un equipo va en `~/.config/hypr/local.conf` (está en `.gitignore`), por ejemplo:

```ini
env = WALLPAPER_ID,3725142524
env = WALLPAPER_FPS,24
env = WALLPAPER_SCREEN,eDP-1
```

## GPU híbrida (NVIDIA + AMD)

El escritorio corre en la iGPU para que la NVIDIA pueda dormirse (menos calor y más batería).
No se fuerzan variables `nvidia` globales. Para usar la dGPU en un programa concreto:

```bash
prime-run <programa>          # Steam: prime-run %command%
nvtop                         # ver uso de la GPU (no hay módulo de GPU en Waybar a propósito)
```

## Solución de problemas

**Hyprland o Waybar no cargan / aparece una barra roja de error**
`hyprctl reload` y revisa el mensaje; los logs están en `$XDG_RUNTIME_DIR/hypr/` (o `hyprctl rollinglog`).
Waybar a mano: `waybar` en una terminal muestra el error del módulo.

**Waybar no muestra la temperatura correcta**
Busca el sensor del CPU y apúntalo en `config.jsonc`:

```bash
for d in /sys/class/hwmon/hwmon*; do echo "$d $(cat $d/name)"; done
```
y agrega `"hwmon-path": "/sys/class/hwmon/hwmonN/tempM_input"` al módulo `temperature`.

**Stow reporta conflictos**
`install.sh` ya respalda lo existente. Si lo haces a mano: mueve o borra el archivo en conflicto y ejecuta
`stow -d ~/dotfiles-hyperland -t ~ -R hypr waybar`.

**Falta un paquete**
`install.sh` lista al final los que no pudo instalar. Instálalos a mano (`yay -S paquete`) y agrégalos a `packages.txt`.

**El wallpaper animado no aparece**
`linux-wallpaperengine` necesita Steam Workshop con el wallpaper descargado. Revisa `WALLPAPER_ID` en `local.conf`.

## Guardar cambios (backup)

```bash
~/dotfiles-hyperland/dotsync.sh "mensaje opcional"
```
Hace `git add -A`, commit (con fecha si no das mensaje) y `push`. Alias sugerido:

```bash
alias syncbackup='~/dotfiles-hyperland/dotsync.sh'
```

### Autenticación con GitHub

No guardes tokens dentro de la URL del remote (quedan en texto plano en `.git/config`). Usa SSH:

```bash
ssh-keygen -t ed25519 -C "tu@correo"
# agrega ~/.ssh/id_ed25519.pub en GitHub > Settings > SSH keys
git remote set-url origin git@github.com:lechapy/dotfiles-hyperland.git
```
o `gh auth login`.

## Créditos

Hecho por [@lechapy](https://github.com/lechapy), Universidad de Valparaíso.

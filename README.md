# Dotfiles: Hyprland + Waybar (Arch Linux)

Configuración de mi entorno en Arch: **Hyprland**, **Waybar**, **hypridle/hyprlock**, **rofi**, **mako** y **swayosd**.
Pensada para clonar y usar en cualquier PC (laptop híbrida, solo AMD/Intel o solo NVIDIA): el instalador detecta la GPU y ajusta lo necesario.

> **Hyprland ≥ 0.55:** la configuración está en **Lua** (`hyprland.lua`). Desde la 0.57 Hyprland ya no lee `hyprland.conf`, así que un Arch nuevo necesita este formato. `hypridle` y `hyprlock` siguen usando su propio formato `.conf`.

## Instalación en un Arch nuevo

Requisitos: Arch con red, un usuario normal con `sudo` y `git`
(con `archinstall` basta el perfil mínimo; marca "NetworkManager" y tu usuario como sudo).

```bash
sudo pacman -S --needed git
git clone https://github.com/lechapy/dotfiles-hyperland.git ~/dotfiles-hyperland
cd ~/dotfiles-hyperland
./install.sh
```

El script:

1. Actualiza el sistema (`pacman -Syu`) e instala los paquetes de [`packages.txt`](packages.txt) (pacman y, si hace falta, AUR con `yay`).
2. Detecta tu GPU: en laptops híbridas instala `nvidia-prime`; en PCs solo-NVIDIA agrega a `local.lua` las variables de entorno que Hyprland necesita (e instala `libva-nvidia-driver`).
3. Respalda tu configuración previa en `~/.config-backup/<fecha>/` y enlaza la nueva con **GNU Stow**.
4. Habilita `power-profiles-daemon` y `bluetooth`, y te agrega al grupo `video` (para el brillo).
5. Verifica la configuración con `Hyprland --verify-config` si está instalado.

Opciones:

| Opción | Qué hace |
|---|---|
| `--no-packages` | Solo enlaza la configuración (sirve en cualquier distro; necesitas `stow`) |
| `--no-services` | No habilita servicios ni toca grupos |
| `--with-optional` | Instala también [`packages-optional.txt`](packages-optional.txt) (wallpaper animado, AUR) |

> **Driver NVIDIA:** el script no lo instala por ti (depende de tu GPU y kernel). Si detecta NVIDIA sin driver, te avisa.
> En RTX 20xx en adelante: `sudo pacman -S nvidia-open nvidia-utils` (con kernel no estándar: `nvidia-open-dkms`). Las RTX 50 solo funcionan con `nvidia-open`.

> El repo debe quedarse donde lo clonaste: `~/.config/hypr` y `~/.config/waybar` son enlaces hacia él.

## Primer inicio

Arch no trae gestor de sesión. Reinicia, entra en la TTY1 con tu usuario y ejecuta:

```bash
start-hyprland
```

(Desde la 0.53 se lanza con `start-hyprland`, que añade recuperación ante fallos, y no con `Hyprland` directamente.)

Para que arranque solo al iniciar sesión en la TTY1, agrega esto a `~/.bash_profile` (o `~/.zprofile`):

```bash
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec start-hyprland
fi
```

Si aparece una barra roja con un error, ejecuta `hyprctl reload` y revisa el mensaje; si no puedes arrancar, mira `hyprctl rollinglog`. Para revisar la config sin abrir la sesión: `Hyprland --verify-config`.

## Estructura

```
.
├── install.sh              # instalador (paquetes + GPU + stow + respaldo)
├── dotsync.sh              # commit + push rápido
├── packages.txt            # paquetes (pacman/AUR)
├── packages-optional.txt   # paquetes opcionales
├── hypr/.config/hypr/
│   ├── hyprland.lua        # configuración principal (Lua)
│   ├── monitors.lua        # monitores (nwg-displays puede reescribirlo)
│   ├── hypridle.conf       # brillo, bloqueo, apagar pantalla, suspender
│   ├── hyprlock.conf       # pantalla de bloqueo
│   ├── local.lua           # ajustes de ESTE PC (lo crea install.sh; NO versionado)
│   └── scripts/wallpaper.sh
└── waybar/.config/waybar/
    ├── config.jsonc
    ├── style.css
    └── scripts/{updates,cpu-temp}.sh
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

## Ajustes por PC (`local.lua`)

Lo específico de cada equipo va en `~/.config/hypr/local.lua` (en `.gitignore`). Se carga al final de `hyprland.lua`, así que puede sobrescribir cualquier valor. Ejemplos:

```lua
hl.config({ input = { kb_layout = "us" } })   -- el layout por defecto es latam
hl.env("WALLPAPER_ID", "3725142524")
hl.env("WALLPAPER_FPS", "24")
```

Si usas la configuración sin `install.sh`, no hace falta crearlo: si no existe, se ignora. Si existe y tiene un error, Hyprland lo muestra en la barra roja.

## GPU

- **Híbrida (iGPU + NVIDIA):** el escritorio corre en la iGPU para que la NVIDIA pueda dormirse (menos calor y batería). Para usar la dGPU: `prime-run <programa>` (Steam: `prime-run %command%`).
- **Solo AMD/Intel:** no se instala nada de NVIDIA.
- **Solo NVIDIA:** `install.sh` agrega `LIBVA_DRIVER_NAME` y `__GLX_VENDOR_LIBRARY_NAME` a `local.lua` e instala `libva-nvidia-driver`.
- Para ver el uso de la GPU: `nvtop` (no hay módulo de GPU en Waybar a propósito: `nvidia-smi` despertaría la dGPU).

## Solución de problemas

**Hyprland abre sin mis atajos:** comprueba que existe `~/.config/hypr/hyprland.lua` (el enlace de stow) y tu versión con `Hyprland --version`; esta config necesita 0.55 o superior.

**Un paquete falla al instalar:** `install.sh` lista al final los que no pudo instalar. Instálalos a mano (`yay -S paquete`) y agrégalos a `packages.txt`.

**Stow reporta conflictos:** `install.sh` ya respalda lo existente. A mano: mueve o borra el archivo en conflicto y ejecuta
`stow -d ~/dotfiles-hyperland -t ~ -R hypr waybar`.

**Waybar no muestra la temperatura:** el módulo `custom/cpu-temp` lee `k10temp` (AMD) o `coretemp` (Intel); si tu CPU usa otro sensor, agrégalo en `waybar/.config/waybar/scripts/cpu-temp.sh`.

**Sin notificaciones:** debe estar corriendo `mako` (se inicia con Hyprland).

**El wallpaper animado no aparece:** es opcional. Instala con `./install.sh --with-optional`, descarga el wallpaper por Steam Workshop y revisa `WALLPAPER_ID` en `local.lua`. Mientras tanto se ve un fondo sólido.

**No tengo red tras instalar Arch:** `sudo systemctl enable --now NetworkManager`, luego `nmtui`.

## Guardar cambios (backup)

```bash
~/dotfiles-hyperland/dotsync.sh "mensaje opcional"
```

Hace `git add -A`, commit (con fecha si no das mensaje) y `push`. Alias sugerido:

```bash
alias syncbackup='~/dotfiles-hyperland/dotsync.sh'
```

### Autenticación con GitHub

No guardes tokens en la URL del remote (quedan en texto plano en `.git/config`). Usa SSH:

```bash
ssh-keygen -t ed25519 -C "tu@correo"
# agrega ~/.ssh/id_ed25519.pub en GitHub > Settings > SSH keys
git remote set-url origin git@github.com:lechapy/dotfiles-hyperland.git
```
o `gh auth login` (`sudo pacman -S github-cli`).

## Acer Nitro: Turbo real y Turbo automático con cargador

En la Acer Nitro ANV15-41 el firmware rechaza el perfil `performance` (error de E/S, aun con cargador), así que el Turbo de `power-profiles-daemon` nunca se activaba. [`sistema/acer-nitro/`](sistema/acer-nitro/) lo resuelve:

- `modo-energia`: Turbo = `balanced-performance` (o `performance` si el firmware lo acepta) + CPU en modo rendimiento. El botón de energía de Waybar lo usa si está instalado; si no, usa `powerprofilesctl`.
- `turbo-auto`: Turbo al enchufar el cargador, equilibrado al desenchufarlo; también al arrancar y al despertar.

```bash
./sistema/acer-nitro/instalar.sh   # pide sudo; solo para equipos con platform_profile
```

## Créditos

Hecho por [@lechapy](https://github.com/lechapy), Universidad de Valparaíso.

## Tema: colores dinámicos desde el fondo

Los fondos van en `~/Pictures/Wallpapers`. Al elegir uno, **matugen** saca su paleta y recolorea
Hyprland (bordes), Waybar, rofi, kitty, mako, wlogout, hyprlock y la imagen de fastfetch.

| Atajo | Qué hace |
|---|---|
| `SUPER + W` | Carrusel de fondos (flechas o mouse, Enter para aplicar) |
| `SUPER + R` | Lanzador de aplicaciones |
| `SUPER + SHIFT + O` | Menú de energía (también el botón ⏻ de la barra) |
| `SUPER + SHIFT + B` | Reiniciar Waybar |

Para aplicar un fondo desde la terminal: `~/.config/hypr/scripts/theme.sh <imagen>`.
Los archivos de colores generados (`colors.*`) no se versionan.

## Terminal y desarrollo

Paquetes stow: `bash` (`~/.bashrc`), `starship` (prompt), `tmux`, `nvim` (LazyVim).

| Comando | Qué es |
|---|---|
| `z carpeta` / `zi` | Saltar a carpetas frecuentes (zoxide) |
| `Ctrl+R` / `Ctrl+T` / `Alt+C` | Buscar en historial / archivos / carpetas (fzf) |
| `ll`, `lt` | Listado con íconos y estado git / árbol (eza) |
| `v` | Neovim (LazyVim: `<espacio>` muestra el menú) |
| `lg` | lazygit |
| `update` / `cleanup` | Actualizar todo / limpiar huérfanos y caché |
| `del archivo` | Mandar a la papelera en vez de borrar |
| tmux | Prefijo `Ctrl+a`, divisiones con `|` y `-`, paneles con `Alt+flechas` |

`mise` maneja versiones por proyecto (`mise use node@22`), y `direnv` carga `.envrc` al entrar a una carpeta.

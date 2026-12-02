-- =============================================================================
--  Hyprland - configuración principal (Lua, Hyprland >= 0.55; obligatoria desde 0.57)
--  Laptop híbrida (iGPU AMD + dGPU NVIDIA): el escritorio corre en la iGPU y la
--  NVIDIA se usa solo bajo demanda (prime-run) para ahorrar batería y temperatura.
--  Los ajustes propios de cada PC van en local.lua (no versionado, lo crea install.sh).
-- =============================================================================

-- Carga un módulo opcional: si no existe se ignora; si existe pero tiene errores,
-- Hyprland los muestra en la barra roja (require propio de Hyprland).
local function optional(name)
    pcall(require, name)
end

-- Monitores (nwg-displays puede sobrescribir monitors.lua) y workspaces.
require("monitors")
optional("workspaces")

---------------------
---- PROGRAMAS ------
---------------------

local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi -show drun"
local scripts     = "$HOME/.config/hypr/scripts"

---------------------
---- AUTOSTART ------
---------------------

hl.on("hyprland.start", function()
    -- Login: SDDM entra solo (autologin) y lo primero es hyprlock, igual que SUPER+Escape
    hl.exec_cmd("hyprlock")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    -- Fondo + colores (matugen) y luego waybar y mako, ya con sus colores
    hl.exec_cmd(scripts .. "/session.sh")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd(scripts .. "/micled.sh")
    hl.exec_cmd("batsignal -w 30 -c 10")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

---------------------------------
---- VARIABLES DE ENTORNO -------
---------------------------------

-- En laptops híbridas NO se fuerzan variables nvidia (mantendrían la dGPU despierta).
-- Para correr algo en la NVIDIA:  prime-run <programa>   (Steam: prime-run %command%)
-- En un PC solo-NVIDIA, install.sh agrega las variables necesarias en local.lua.
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- El tema GTK (adw-gtk3-dark), íconos y fuente se aplican con gsettings, no con GTK_THEME
-- (GTK_THEME rompe las apps GTK4/libadwaita).
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XDG_MENU_PREFIX", "arch-")  -- Dolphin: menú "Abrir con" fuera de KDE
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
-- Video por hardware en la iGPU AMD (si no, Firefox despierta la NVIDIA para decodificar)
hl.env("LIBVA_DRIVER_NAME", "radeonsi")

---------------------
---- ENTRADA --------
---------------------

hl.config({
    input = {
        kb_layout    = "latam",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = false,
        },
    },
})

---------------------
---- COLORES --------
---------------------

-- colors.lua lo genera matugen a partir del fondo (scripts/theme.sh).
-- Si todavía no existe, se usa esta paleta gris-azulada.
local C = {
    primary = "9ecafc", secondary = "bac8db", tertiary = "d5bee5",
    surface = "101418", surface_container = "1d2024",
    outline_variant = "42474e", shadow = "000000",
}
if package and package.loaded then package.loaded["colors"] = nil end
do
    local ok, generated = pcall(require, "colors")
    if ok and type(generated) == "table" then
        for k, v in pairs(generated) do C[k] = v end
    end
end
local function rgba(hex, alpha) return "rgba(" .. hex .. (alpha or "ff") .. ")" end

---------------------
---- ASPECTO --------
---------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 14,
        border_size = 2,

        col = {
            active_border   = { colors = { rgba(C.primary, "ee"), rgba(C.tertiary, "ee") }, angle = 45 },
            inactive_border = rgba(C.outline_variant, "66"),
        },

        layout           = "dwindle",
        resize_on_border = true,
        allow_tearing    = false,
    },

    decoration = {
        rounding         = 16,
        rounding_power   = 2.5,
        active_opacity   = 1.0,
        inactive_opacity = 0.90,

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 3,
            noise             = 0.02,
            vibrancy          = 0.17,
            popups            = true,
            new_optimizations = true,
        },

        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = rgba(C.shadow, "88"),
        },
    },

    dwindle = {
        preserve_split = true,
    },

    animations = {
        enabled = true,
    },

    misc = {
        disable_hyprland_logo   = true,
        force_default_wallpaper = 0,
        background_color        = rgba(C.surface), -- se ve solo si no hay fondo
    },

    ecosystem = {
        no_update_news = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})

-- Animaciones suaves (curvas y resortes)
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } })
hl.curve("linear",       { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 } } })
hl.curve("quick",        { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 } } })
hl.curve("smooth",       { type = "bezier", points = { { 0.22, 1 },    { 0.36, 1 } } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "popin 92%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4,    bezier = "smooth",       style = "slidefade 15%" })

---------------------
---- ATAJOS ---------
---------------------

-- Aplicaciones y ventanas
hl.bind(mainMod .. " + Q",      hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",      hl.dsp.window.close())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + M",      hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))

-- Menú de energía (botones circulares)
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd(scripts .. "/power-menu.sh"))

-- Selector de fondos (los colores de todo cambian con el fondo)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(scripts .. "/wallpaper-picker.sh"))

-- Recargar la barra
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("pkill -x waybar; waybar"))

-- Historial del portapapeles
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(
    [[cliphist list | rofi -dmenu -theme-str 'configuration {drun-display-format: "{name}";} window {width: 500px;}' | cliphist decode | wl-copy]]
))

-- Foco
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Mover ventanas
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Workspaces estilo vim (h/j/k/l -> 1..4)
for i, key in ipairs({ "h", "j", "k", "l" }) do
    hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

-- Workspaces numéricos (1..9)
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Rueda del mouse sobre el escritorio, y arrastrar/redimensionar con SUPER
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- Capturas de pantalla
hl.bind("Print",         hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/Screenshots"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))

-- Multimedia
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Brillo
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"), { locked = true, repeating = true })

-- Volumen con OSD (swayosd)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"),       { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  { locked = true })  -- F4
hl.bind("XF86Launch6",          hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  { locked = true })  -- Fn+F4 en este Acer

-- Modo avión (tecla con el avión): apaga/prende wifi y bluetooth y lo muestra en pantalla
hl.bind("XF86RFKill", hl.dsp.exec_cmd(scripts .. "/avion.sh"), { locked = true })

-- Tecla Copilot (manda SUPER+SHIFT+F23, keycode 201): abre Claude Code en kitty
hl.bind(mainMod .. " + SHIFT + code:201", hl.dsp.exec_cmd("kitty --title 'Claude Code' -d ~ bash -ic 'claude; exec bash'"))

---------------------------------
---- REGLAS DE VENTANAS ---------
---------------------------------

-- Ventanas que deben abrirse flotando
hl.window_rule({ name = "float-blueman",   match = { class = "blueman-manager" },      float = true })
hl.window_rule({ name = "float-nm-editor", match = { class = "nm-connection-editor" }, float = true })
hl.window_rule({ name = "float-pavucontrol", match = { class = "pavucontrol" },        float = true })
hl.window_rule({ name = "float-volume-title", match = { title = "Volume Control" },    float = true })
hl.window_rule({ name = "float-polkit",    match = { class = ".*polkit-kde-authentication-agent-1" }, float = true })

-- Ignorar peticiones de maximizar de las apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Arregla problemas al arrastrar ventanas de XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

---------------------------------
---- REGLAS DE CAPAS (blur) -----
---------------------------------

-- Desenfoque detrás de la barra, el lanzador, las notificaciones y el menú de energía.
-- ignore_alpha: no desenfoca las zonas totalmente transparentes (entre píldoras).
hl.layer_rule({ name = "blur-waybar",  match = { namespace = "^waybar$" },        blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ name = "blur-rofi",    match = { namespace = "^rofi$" },          blur = true, ignore_alpha = 0, dim_around = true })
hl.layer_rule({ name = "blur-notify",  match = { namespace = "^notifications$" }, blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ name = "blur-wlogout", match = { namespace = "^logout_dialog$" }, blur = true })
hl.layer_rule({ name = "anim-wlogout", match = { namespace = "^logout_dialog$" }, animation = "fade" })
hl.layer_rule({ name = "anim-osd",     match = { namespace = "^swayosd$" },       animation = "fade" })

---------------------
---- LOCAL ----------
---------------------

-- Ajustes de ESTE PC (al final para poder sobrescribir lo anterior).
optional("local")

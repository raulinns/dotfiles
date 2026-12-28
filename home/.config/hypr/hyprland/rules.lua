local vars = require("variables")

----------------------
---- Window rules ----
----------------------

hl.window_rule({ match = { fullscreen = false }, opacity = vars.windowOpacity .. " override" })
hl.window_rule({ match = { float = true, xwayland = false }, center = true })

-- Floating applications
hl.window_rule({
    match = {
        class =
        "yad|zenity|wev|org.gnome.FileRoller|file-roller|blueman-manager|feh|imv|system-config-printer|org.pulseaudio.pavucontrol|nm-connection-editor|org.gnome.Settings",
    },
    tag   = "+float",
})
hl.window_rule({
    match = {
        title =
        "(Select|Open)( a)? (File|Folder)(s)?|File (Operation|Upload)( Progress)?|.* Properties|Save As|Library",
    },
    tag   = "+float",
})
hl.window_rule({ match = { tag = "float" }, float = true })

-- Apps that handle their own transparency / need exact colours
hl.window_rule({
    match = {
        class =
        "equibop|imv|swappy|krita|gimp|inkscape|darktable|kdenlive|blender|godot|(steam_app_(default|[0-9]+))|gamescope",
    },
    tag   = "+opaque_app",
})
hl.window_rule({ match = { tag = "opaque_app" }, opaque = true })

-- Sized & centred floaters
hl.window_rule({ match = { class = "org.pulseaudio.pavucontrol|nm-connection-editor" }, tag = "+float_60_70" })
hl.window_rule({ match = { class = "com.mitchellh.ghostty", title = "nmtui" }, tag = "+float_60_70" })
hl.window_rule({ match = { class = "blueman-manager" }, tag = "+float_60_70" })
hl.window_rule({
    match  = { tag = "float_60_70" },
    float  = true,
    size   = "(monitor_w*0.6) (monitor_h*0.7)",
    center = true,
})

-- Games
hl.window_rule({
    match        = { class = "(steam_app_(default|[0-9]+))|gamescope" },
    immediate    = true,
    idle_inhibit = "always",
})

-- Picture in picture (resize and move done via script)
hl.window_rule({
    match             = { title = "Picture(-| )in(-| )[Pp]icture" },
    move              = "(monitor_w*0.98-window_w) (monitor_h*0.97-window_h)",
    pin               = true,
    float             = true,
    keep_aspect_ratio = true,
})

-- Xwayland popups
hl.window_rule({ match = { xwayland = true, title = "win[0-9]+" }, no_dim = true, no_shadow = true, rounding = 10 })

-------------------------
---- Workspace rules ----
-------------------------

hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = vars.singleWindowGapsOut })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = vars.singleWindowGapsOut })

---------------------
---- Layer rules ----
---------------------

hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })    -- slurp
hl.layer_rule({ match = { namespace = "wofi" }, animation = "popin 80%", blur = true }) -- wofi
hl.layer_rule({ match = { namespace = "waybar" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "swaync-(control-center|notification-window)" }, blur = true, ignore_alpha = 0.3 })

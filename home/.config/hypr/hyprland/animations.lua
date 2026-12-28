hl.config({
    animations = {
        enabled = true,
    },
})

-- Curves
hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1 },   { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0, 0 },      { 1, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0 },   { 0.1, 1 } } })

-- Springs: "bouncy" overshoots slightly (new windows), "snappy" settles fast (moves)
hl.curve("bouncy", { type = "spring", mass = 1, stiffness = 170, dampening = 15 })
hl.curve("snappy", { type = "spring", mass = 1, stiffness = 230, dampening = 24 })

-- Windows
hl.animation({ leaf = "windows",     enabled = true, speed = 5,   spring = "snappy" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 5,   spring = "bouncy", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,   bezier = "easeInOutCubic", style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5,   spring = "snappy" })

-- Fades
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "quick" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "fadeDim",    enabled = true, speed = 5, bezier = "quick" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 4, bezier = "quick" })

-- Layers (Waybar, wofi, notifications)
hl.animation({ leaf = "layers",    enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",  enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3, bezier = "easeInOutCubic", style = "slide" })

-- Workspaces: horizontal slide, special workspace drops in vertically
hl.animation({ leaf = "workspaces",       enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slidefadevert 20%" })

-- Border: smooth colour change, plus a slowly rotating gradient on the active window
hl.animation({ leaf = "border",      enabled = true, speed = 8,   bezier = "easeOutQuint" })
hl.animation({ leaf = "borderangle", enabled = false, speed = 60,  bezier = "linear", style = "loop" })

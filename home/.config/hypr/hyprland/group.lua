local theme = require("theme")
local vars  = require("variables")

hl.config({
    group = {
        col = {
            border_active          = vars.activeWindowBorderColour,
            border_inactive        = vars.inactiveWindowBorderColour,
            border_locked_active   = vars.activeWindowBorderColour,
            border_locked_inactive = vars.inactiveWindowBorderColour,
        },
        groupbar = {
            font_family               = "JetBrainsMono Nerd Font",
            font_size                 = 13,
            gradients                 = true,
            gradient_round_only_edges = false,
            gradient_rounding         = 5,
            height                    = 22,
            indicator_height          = 0,
            gaps_in                   = 3,
            gaps_out                  = 3,
            text_color                = "rgb(" .. theme.bg .. ")",
            col                       = {
                active          = "rgba(" .. theme.accent .. "d4)",
                inactive        = "rgba(" .. theme.comment .. "d4)",
                locked_active   = "rgba(" .. theme.accent .. "d4)",
                locked_inactive = "rgba(" .. theme.accent2 .. "d4)",
            },
        },
    },
})

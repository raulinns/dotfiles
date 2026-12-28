local theme = require("theme")

return {
    -- Apps
    terminal                   = "ghostty",
    browser                    = "zen-browser",
    editor                     = "ghostty -e nvim",
    fileExplorer               = "thunar",
    audioSettings              = "pavucontrol",
    launcher                   = "wofi --show drun",

    -- Touchpad
    touchpadDisableTyping      = true,
    touchpadScrollFactor       = 0.2,
    gestureFingers             = 3,
    workspaceSwipeFingers      = 4,
    gestureFingersMore         = 4,

    -- Blur (kept cheap)
    blurEnabled                = true,
    blurSpecialWs              = false,
    blurPopups                 = true,
    blurInputMethods           = true,
    blurSize                   = 5,
    blurPasses                 = 2,
    blurXray                   = true,

    -- Shadow (off for performance)
    shadowEnabled              = false,
    shadowRange                = 12,
    shadowRenderPower          = 3,
    shadowColour               = "rgba(" .. theme.bg_dark .. "99)",

    -- Glow around the active window
    glowEnabled                = true,
    glowRange                  = 14,
    glowRenderPower            = 3,
    glowColour                 = "rgba(" .. theme.accent .. "55)",

    -- Gaps
    workspaceGaps              = 0,
    windowGapsIn               = 4,
    windowGapsOut              = 8,
    singleWindowGapsOut        = 8,

    -- Window styling
    windowOpacity              = 0.95,
    windowRounding             = 10,
    windowBorderSize           = 2,
    activeWindowBorderColour   = {
        colors = { "rgba(" .. theme.accent .. "ff)", "rgba(" .. theme.accent2 .. "ff)", "rgba(" .. theme.accent_dim .. "ff)" },
        angle  = 45,
    },
    inactiveWindowBorderColour = "rgba(" .. theme.border .. "aa)",

    -- Misc
    cursorTheme                = nil,
    cursorSize                 = 11,
    sleepGestureCmd            = "systemctl suspend",
}

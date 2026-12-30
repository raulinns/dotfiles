local home   = os.getenv("HOME")
package.path = package.path .. ";" .. home .. "/.config/hypr/?.lua"

-- Monitors (laptop panel + any HDMI display at its highest resolution)
hl.monitor({ output = "eDP-1",    mode = "1920x1080@144.00", position = "auto-right", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "highres",         position = "0x0", scale = 1 })
-- This display supports 4K only at 30 Hz, so use 1080p at 60 Hz
hl.monitor({ output = "desc:Lenovo ThinkSmart", mode = "1920x1080@60", position = "0x0", scale = 1 })

require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.animations")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.gestures")
require("hyprland.keybinds")

-- Machine-specific overrides (optional, not tracked)
local ok, _ = pcall(require, "user")

hl.bind("CTRL + SHIFT + 2", hl.dsp.global("com.t3tools.T3Code:capture-window"))

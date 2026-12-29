local home   = os.getenv("HOME")
package.path = package.path .. ";" .. home .. "/.config/hypr/?.lua"

-- Monitors (laptop panel + external ultrawide)
hl.monitor({ output = "eDP-1",    mode = "1920x1080@144.00", position = "3440x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "3440x1440@99.98",  position = "0x0",    scale = 1 })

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

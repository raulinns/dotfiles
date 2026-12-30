-- Keybinds. The layout follows the author's own Serpantinum-era keymap;
-- only the actions moved from Serpantinum to Waybar / wofi / swaync.
local vars    = require("variables")
local fn      = require("hyprland.functions")
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

local MOD = "SUPER"
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
local function bind(keys, action, opts) hl.bind(MOD .. " + " .. keys, action, opts) end

-- Apps
bind("Return", exec(vars.terminal))
bind("E", exec(vars.fileExplorer))
bind("O", exec("/usr/bin/obsidian"))
bind("B", exec(vars.browser))
bind("SHIFT + P", exec(vars.audioSettings))

-- Launcher, menus, notifications
bind("space", exec(scripts .. "/launcher.sh"))
bind("V", exec("pkill wofi || " .. scripts .. "/clipboard.sh"))
bind("X", exec("pkill wofi || " .. scripts .. "/powermenu.sh"))
hl.bind("CTRL + ALT + Delete", exec("pkill wofi || " .. scripts .. "/powermenu.sh"))
bind("G", exec("swaync-client -t -sw"))
bind("SHIFT + A", exec("swaync-client -t -sw"))
bind("I", exec(scripts .. "/netmenu.sh"))
bind("P", exec(scripts .. "/volmenu.sh"))
bind("SHIFT + B", exec(scripts .. "/btmenu.sh"))
bind("SHIFT + W", exec("pkill wofi || " .. scripts .. "/wallpaper.sh pick"))
bind("ALT + W", exec(scripts .. "/wallpaper.sh random"))
hl.bind("CTRL + ALT + C", exec("swaync-client -C -sw"), { locked = true })
bind("SHIFT + R", exec(scripts .. "/reload.sh"))

-- Session
bind("SHIFT + M", exec("hyprlock"))
-- bind("SHIFT + L", exec(vars.sleepGestureCmd), { locked = true })

-- Windows
bind("W", hl.dsp.window.close())
bind("T", hl.dsp.window.float({ action = "toggle" }))
bind("F", hl.dsp.window.fullscreen())
bind("D", hl.dsp.window.pseudo())
-- Toggle the focused scrolling column: 50% <-> 100%.
bind("A", hl.dsp.layout("colresize +conf"))

for key, direction in pairs({ left = "left", right = "right", up = "up", down = "down", h = "left", l = "right", k = "up", j = "down" }) do
    bind(key, hl.dsp.focus({ direction = direction }))
end
for key, direction in pairs({ LEFT = "left", RIGHT = "right", UP = "up", DOWN = "down", H = "left", L = "right", K = "up", J = "down" }) do
    bind("SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

bind("ALT + left", hl.dsp.window.resize(fn.resize_active_window(-10, 0)), { repeating = true })
bind("ALT + right", hl.dsp.window.resize(fn.resize_active_window(10, 0)), { repeating = true })
bind("ALT + up", hl.dsp.window.resize(fn.resize_active_window(0, -10)), { repeating = true })
bind("ALT + down", hl.dsp.window.resize(fn.resize_active_window(0, 10)), { repeating = true })

bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    bind(tostring(key), hl.dsp.focus({ workspace = i }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move the workspace between monitors
bind("N", exec("hyprctl dispatch movecurrentworkspacetomonitor 0"))
bind("SHIFT + N", exec("hyprctl dispatch movecurrentworkspacetomonitor 1"))

-- Duplicate / extend the external display
bind("SHIFT + D", exec(scripts .. "/mirror-toggle.sh"))

-- Scratchpad
bind("M + P", hl.dsp.workspace.toggle_special("magic"))
bind("SHIFT + M + P", hl.dsp.window.move({ workspace = "special:magic" }))

-- Screenshots / picker
bind("Print", exec(scripts .. "/screenshot.sh full"))
hl.bind("Print", exec(scripts .. "/screenshot.sh area"), { locked = true })
bind("SHIFT + S", exec(scripts .. "/screenshot.sh area"))
bind("SHIFT + C", exec("hyprpicker -a -f hex"))

-- Volume, brightness (OSD via swayosd)
hl.bind("XF86AudioRaiseVolume", exec("swayosd-client --output-volume raise"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec("swayosd-client --output-volume lower"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", exec("swayosd-client --output-volume mute-toggle"), { locked = true })
hl.bind("XF86AudioMicMute", exec("swayosd-client --input-volume mute-toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", exec("swayosd-client --brightness raise"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec("swayosd-client --brightness lower"), { locked = true, repeating = true })

-- Media
hl.bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", exec("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", exec("playerctl previous"), { locked = true })
hl.bind("XF86AudioStop", exec("playerctl stop"), { locked = true })

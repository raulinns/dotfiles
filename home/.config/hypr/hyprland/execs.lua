local vars = require("variables")
local fn   = require("hyprland.functions")

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

hl.on("hyprland.start", function()
    -- Keyring and auth
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Cursor
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. vars.cursorSize)

    -- Desktop shell pieces
    hl.exec_cmd(scripts .. "/wallpaper.sh")
    hl.exec_cmd(scripts .. "/waybar-run.sh")
    hl.exec_cmd("swaync")
    hl.exec_cmd(scripts .. "/battery-notify.sh")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprsunset")

    -- Forward bluetooth media commands to MPRIS
    hl.exec_cmd("mpris-proxy")
end)

-- Float and size a few utility windows
local function on_window(win)
    local d = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip = fn.move_actions(win) or {}

    fn.resizer(win, "Bitwarden", 20, 54, d, true)
    fn.resizer(win, "Picture[- ]in[- ][Pp]icture", 0, 0, pip, false)
end

hl.on("window.title", on_window)
hl.on("window.open", on_window)

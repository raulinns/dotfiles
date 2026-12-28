#!/usr/bin/env bash
# Shared helper: a small wofi panel under the bar (top right). Source it, then call `panel <prompt> <height>`.
panel() {
    wofi --dmenu --prompt "$1" --location 3 --xoffset -16 --yoffset 48 \
         --width 380 --height "${2:-320}" --cache-file /dev/null
}
refresh_bar() { pkill -RTMIN+8 -x waybar 2>/dev/null; }

# Toggle behaviour for the keybinds: if a wofi panel is already open, close it and tell the caller to stop.
panel_toggle() {
    if pgrep -x wofi >/dev/null; then pkill -x wofi; return 1; fi
}

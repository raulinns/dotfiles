#!/usr/bin/env bash
# Super+Shift+D: switch the external display between duplicate and extend.
# "extend" reloads the config, which restores the rules in hyprland.lua.
laptop="eDP-1"
monitors=$(hyprctl monitors all -j)
external=$(jq -r --arg l "$laptop" '[.[] | select(.name != $l)][0].name // empty' <<< "$monitors")
if [ -z "$external" ]; then
    notify-send -a display -i video-display "No external display" "Connect HDMI first"
    exit 1
fi

mirror=$(jq -r --arg e "$external" '.[] | select(.name == $e) | .mirrorOf' <<< "$monitors")
if [ "$mirror" = none ]; then
    hyprctl eval "hl.monitor({ output = \"$external\", mode = \"1920x1080@60\", position = \"0x0\", scale = 1, mirror = \"$laptop\" })"
    notify-send -a display -i video-display "Duplicate" "$external shows the laptop screen"
else
    hyprctl reload
    notify-send -a display -i video-display "Extend" "$external is a separate screen"
fi

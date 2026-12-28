#!/usr/bin/env bash
# Super+Shift+R: reload Hyprland, Waybar and swaync configs.
hyprctl reload
pkill -x waybar   # waybar-run.sh restarts it with the new config
setsid -f "$HOME/.config/hypr/scripts/waybar-run.sh" >/dev/null 2>&1
swaync-client -R -rs >/dev/null 2>&1
notify-send -a reload -i view-refresh "Config reloaded" "Hyprland, Waybar, swaync"

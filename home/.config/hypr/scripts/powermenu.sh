#!/usr/bin/env bash
# Power menu (wofi).
choice=$(printf '  Lock\n  Suspend\n  Logout\n  Reboot\n  Shutdown' | wofi --dmenu --prompt "power" --width 280 --height 280)
case "$choice" in
    *Lock)     hyprlock ;;
    *Suspend)  systemctl suspend ;;
    *Logout)   loginctl terminate-user "$USER" ;;
    *Reboot)   systemctl reboot ;;
    *Shutdown) systemctl poweroff ;;
esac

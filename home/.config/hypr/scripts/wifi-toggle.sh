#!/usr/bin/env bash
# Super+I: turn Wi-Fi on or off. No window.
if [ "$(nmcli radio wifi)" = enabled ]; then
    nmcli radio wifi off && notify-send -a network -i network-wireless-disconnected "Wi-Fi" "Toggled off"
else
    nmcli radio wifi on && notify-send -a network -i network-wireless "Wi-Fi" "Toggled on"
fi

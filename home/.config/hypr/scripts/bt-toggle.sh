#!/usr/bin/env bash
# Super+Shift+B: turn Bluetooth on or off. No window.
if bluetoothctl show | grep -q 'Powered: yes'; then
    bluetoothctl power off >/dev/null && notify-send -a bluetooth -i bluetooth-disabled "Bluetooth" "Toggled off"
else
    rfkill unblock bluetooth 2>/dev/null
    bluetoothctl power on >/dev/null && notify-send -a bluetooth -i bluetooth "Bluetooth" "Toggled on"
fi

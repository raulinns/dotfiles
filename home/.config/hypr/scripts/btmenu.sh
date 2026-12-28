#!/usr/bin/env bash
# Bluetooth panel: power toggle and connect/disconnect known devices. No window.
. "$(dirname "$(realpath "$0")")/_panel.sh"
panel_toggle || exit 0
notify() { notify-send -a bluetooth -i bluetooth "$1" "$2"; }

if bluetoothctl show | grep -q 'Powered: yes'; then
    toggle="󰂲  Toggle off Bluetooth"; on=1
else
    toggle="󰂯  Toggle on Bluetooth"; on=0
fi

devices=""
if [ "$on" = 1 ]; then
    while read -r _ mac name; do
        [ -z "$mac" ] && continue
        if bluetoothctl info "$mac" | grep -q 'Connected: yes'; then m="●"; else m=" "; fi
        devices+="$m  $name  [$mac]"$'\n'
    done < <(bluetoothctl devices)
fi

choice=$(printf '%s\n󰑓  Scan for devices (8 s)\n%s' "$toggle" "$devices" | panel "bluetooth" 320) || exit 0
case "$choice" in
    *"Toggle off Bluetooth") bluetoothctl power off >/dev/null; exit ;;
    *"Toggle on Bluetooth") bluetoothctl power on >/dev/null; exit ;;
    *"Scan for devices"*) timeout 8 bluetoothctl --timeout 8 scan on >/dev/null 2>&1; exec "$0" ;;
    "") exit ;;
esac

mac=$(printf '%s' "$choice" | sed -E 's/.*\[([0-9A-Fa-f:]{17})\]$/\1/')
name=$(printf '%s' "$choice" | sed -E 's/^.  //; s/  \[[0-9A-Fa-f:]{17}\]$//')
if [ "${choice:0:1}" = "●" ]; then
    bluetoothctl disconnect "$mac" >/dev/null && notify "Disconnected" "$name"
else
    bluetoothctl connect "$mac" >/dev/null 2>&1 && notify "Connected" "$name" || notify "Failed to connect" "$name"
fi

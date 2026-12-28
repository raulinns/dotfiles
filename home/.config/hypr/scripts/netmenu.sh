#!/usr/bin/env bash
# Wi-Fi panel: toggle radio, rescan, connect or disconnect. No terminal window.
. "$(dirname "$(realpath "$0")")/_panel.sh"
panel_toggle || exit 0
notify() { notify-send -a network -i network-wireless "$1" "$2"; }

radio=$(nmcli radio wifi)
if [ "$radio" = enabled ]; then toggle="󰖪  Toggle off Wi-Fi"; else toggle="󰖩  Toggle on Wi-Fi"; fi

list=""
if [ "$radio" = enabled ]; then
    list=$(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan no 2>/dev/null | awk -F: '$2 != "" && !seen[$2]++ {
        mark = ($1 == "*") ? "●" : " "; lock = ($4 != "") ? " 󰌾" : ""
        printf "%s  %s  (%s%%%s)\n", mark, $2, $3, lock }')
fi

choice=$(printf '%s\n󰑓  Rescan\n%s\n' "$toggle" "$list" | panel "wifi" 380) || exit 0
case "$choice" in
    *"Toggle off Wi-Fi") nmcli radio wifi off; exit ;;
    *"Toggle on Wi-Fi") nmcli radio wifi on; exit ;;
    *"Rescan") nmcli dev wifi rescan >/dev/null 2>&1; sleep 2; exec "$0" ;;
    "") exit ;;
esac

active=0; [ "${choice:0:1}" = "●" ] && active=1
ssid=$(printf '%s' "$choice" | sed -E 's/^.  //; s/  \([0-9]+%( 󰌾)?\)$//')

# One attempt at a time: hammering connect makes wpa_supplicant temporarily disable the network.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/netmenu-connect.lock"
flock -n 9 || { notify "Already connecting" "Wait for the current attempt to finish"; exit 0; }

# Run an nmcli command, wait for it, and put the real error text in the notification.
attempt() {
    local out
    if out=$("$@" 2>&1); then notify "Connected" "$ssid"; return 0; fi
    notify "Failed to connect: $ssid" "$(printf '%s' "$out" | head -n1 | cut -c1-120)"
    LAST_ERR="$out"; return 1
}
ask_password() {
    wofi --dmenu --password --prompt "password for $ssid" --location 3 --xoffset -16 --yoffset 48 \
         --width 380 --height 90 --cache-file /dev/null </dev/null
}

if [ "$active" = 1 ]; then
    nmcli connection down id "$ssid" >/dev/null 2>&1 && notify "Disconnected" "$ssid"
    exit 0
fi

notify "Connecting…" "$ssid"
# A stale scan list is the usual cause of "SSID not found": refresh it first.
nmcli dev wifi rescan >/dev/null 2>&1; sleep 3

if nmcli -g NAME connection show | grep -qxF "$ssid"; then
    attempt nmcli --wait 30 connection up id "$ssid" && exit 0
    # Saved password rejected or missing: ask again and retry once.
    if printf '%s' "$LAST_ERR" | grep -qiE 'secrets|password|802-1x'; then
        pass=$(ask_password) || exit 0
        [ -n "$pass" ] && nmcli connection modify id "$ssid" wifi-sec.psk "$pass" && attempt nmcli --wait 30 connection up id "$ssid"
    fi
else
    pass=""
    [[ "$choice" == *"󰌾)" ]] && { pass=$(ask_password) || exit 0; }
    if [ -n "$pass" ]; then attempt nmcli --wait 30 dev wifi connect "$ssid" password "$pass"
    else attempt nmcli --wait 30 dev wifi connect "$ssid"; fi
fi

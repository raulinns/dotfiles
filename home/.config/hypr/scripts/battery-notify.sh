#!/usr/bin/env bash
# Battery notifications via notify-send (shown by swaync).
#   <=20% discharging  : normal notification
#   <=10% discharging  : critical notification (stays until dismissed)
#   charger (un)plugged: short notification
#   100% on charger    : "fully charged"
# Runs forever; started once from hypr/hyprland/execs.lua.
pgrep -fx "bash $0" | grep -vx "$$" >/dev/null && exit 0   # already running

bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
[ -z "$bat" ] && exit 0   # desktop: nothing to watch

LOW=${BATTERY_LOW:-20}
CRIT=${BATTERY_CRITICAL:-10}
last_status=""; warned_low=0; warned_crit=0; warned_full=0

while :; do
    cap=$(cat "$bat/capacity" 2>/dev/null)
    status=$(cat "$bat/status" 2>/dev/null)

    if [ -n "$last_status" ] && [ "$status" != "$last_status" ]; then
        case "$status" in
            Charging)    notify-send -a battery -i battery-good-charging "Charger connected" "Battery at ${cap}%" ;;
            Discharging) notify-send -a battery -i battery-good "Charger disconnected" "Battery at ${cap}%" ;;
        esac
    fi
    last_status=$status

    if [ "$status" = "Discharging" ]; then
        warned_full=0
        if [ "$cap" -le "$CRIT" ]; then
            [ "$warned_crit" = 0 ] && notify-send -a battery -u critical -i battery-caution \
                "Battery critical: ${cap}%" "Plug in the charger now."
            warned_crit=1; warned_low=1
        elif [ "$cap" -le "$LOW" ]; then
            [ "$warned_low" = 0 ] && notify-send -a battery -u normal -i battery-low \
                "Battery low: ${cap}%" "Plug in the charger soon."
            warned_low=1; warned_crit=0
        else
            warned_low=0; warned_crit=0
        fi
    else
        warned_low=0; warned_crit=0
        if [ "$cap" -ge 100 ] && [ "$warned_full" = 0 ]; then
            notify-send -a battery -i battery-full-charged "Battery full" "You can unplug the charger."
            warned_full=1
        fi
    fi
    sleep 30
done

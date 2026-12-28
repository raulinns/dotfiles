#!/usr/bin/env bash
# Volume panel: presets up to 150%, mute, and output device picker. No window.
. "$(dirname "$(realpath "$0")")/_panel.sh"
panel_toggle || exit 0
sink=@DEFAULT_AUDIO_SINK@
cur=$(wpctl get-volume $sink | awk '{printf "%d", $2*100}')
wpctl get-volume $sink | grep -q MUTED && mute_label="󰕾  Unmute" || mute_label="󰝟  Mute"

devs=$(pactl -f json list sinks 2>/dev/null | python3 -c '
import json,sys
try:
    for s in json.load(sys.stdin): print("󰓃  " + s["description"] + "\t" + s["name"])
except Exception: pass')

choice=$(printf '󰕾  Current volume: %s%%\n%s\n󰝝  +10%%\n󰝞  -10%%\n󰕿  25%%\n󰖀  50%%\n󰕾  75%%\n󰕾  100%%\n󱄡  125%% (boost)\n󱄡  150%% (boost)\n%s\n' \
    "$cur" "$mute_label" "$(printf '%s' "$devs" | cut -f1)" | panel "volume" 400) || exit 0

case "$choice" in
    *"Mute"|*"Unmute") wpctl set-mute $sink toggle ;;
    *"+10%") wpctl set-volume -l 1.5 $sink 10%+ ;;
    *"-10%") wpctl set-volume $sink 10%- ;;
    *"25%") wpctl set-volume $sink 0.25 ;;
    *"50%") wpctl set-volume $sink 0.50 ;;
    *"75%") wpctl set-volume $sink 0.75 ;;
    *"100%") wpctl set-volume $sink 1.0 ;;
    *"125%"*) wpctl set-volume -l 1.5 $sink 1.25 ;;
    *"150%"*) wpctl set-volume -l 1.5 $sink 1.5 ;;
    "󰓃  "*) name=$(printf '%s\n' "$devs" | grep -F "$choice" | head -n1 | cut -f2); [ -n "$name" ] && pactl set-default-sink "$name" ;;
esac
refresh_bar

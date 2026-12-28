#!/usr/bin/env bash
# nightlight.sh toggle|status|off — manual night light via hyprsunset
# hyprsunset only reports the last temperature it was given, not whether the
# filter is active, so the on/off state is tracked in a small file.
TEMP=${NIGHTLIGHT_TEMP:-3800}
state="${XDG_RUNTIME_DIR:-/tmp}/nightlight.state"
is_on() { [ "$(cat "$state" 2>/dev/null)" = on ]; }
case "$1" in
    toggle) if is_on; then hyprctl hyprsunset identity >/dev/null; echo off > "$state"
            else hyprctl hyprsunset temperature "$TEMP" >/dev/null; echo on > "$state"; fi ;;
    off)    hyprctl hyprsunset identity >/dev/null; echo off > "$state" ;;
    status) if is_on; then printf '{"text":"󰖔","class":"on","tooltip":"Night light on (%sK) — click to turn off"}\n' "$TEMP"
            else printf '{"text":"󰖨","class":"off","tooltip":"Night light off — click to turn on"}\n'; fi ;;
esac

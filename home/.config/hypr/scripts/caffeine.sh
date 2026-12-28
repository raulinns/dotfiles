#!/usr/bin/env bash
# caffeine.sh toggle|on|off|status — keep the screen awake by pausing hypridle.
# "on" = hypridle stopped (no dimming, screen-off, auto-lock or auto-suspend).
active() { ! pgrep -x hypridle >/dev/null; }
on()  { pkill -x hypridle; }
off() { pgrep -x hypridle >/dev/null || setsid -f hypridle >/dev/null 2>&1; }
case "$1" in
    on)     on ;;
    off)    off ;;
    toggle) if active; then off; else on; fi ;;
    status) if active; then printf '{"text":"󰅶","class":"on","tooltip":"Screen stays on — click to allow sleep"}\n'
            else printf '{"text":"󰾪","class":"off","tooltip":"Screen may sleep — click to keep it on"}\n'; fi ;;
    *) echo "usage: caffeine.sh toggle|on|off|status" >&2; exit 1 ;;
esac

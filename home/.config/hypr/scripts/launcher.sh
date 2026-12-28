#!/usr/bin/env bash
# Toggle the wofi app launcher (Super+Space). Logs each call to ~/.cache/launcher.log for debugging.
log="$HOME/.cache/launcher.log"
echo "$(date +%T) called (wofi running: $(pgrep -x wofi >/dev/null && echo yes || echo no))" >> "$log"
if pgrep -x wofi >/dev/null; then
    pkill -x wofi
else
    exec wofi --show drun
fi

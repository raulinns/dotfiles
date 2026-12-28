#!/usr/bin/env bash
# Keep Waybar alive: restart it a second after it exits or crashes.
# Reloading = `pkill -x waybar`; this loop starts it again with the new config.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/waybar-run.lock"
flock -n 9 || exit 0          # already supervised
while :; do
    waybar
    sleep 1
done

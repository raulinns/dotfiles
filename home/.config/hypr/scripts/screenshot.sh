#!/usr/bin/env bash
# usage: screenshot.sh area|full  -> saves to ~/Pictures/Screenshots and copies to clipboard
. "$HOME/.config/theme/current/palette.sh"
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
case "$1" in
    area) geom=$(slurp -b "${BG}99" -c "${ACCENT}ff" -w 2) || exit 0
          grim -g "$geom" "$file" ;;
    *)    grim "$file" ;;
esac
wl-copy < "$file"
notify-send -i "$file" "Screenshot saved" "$file"

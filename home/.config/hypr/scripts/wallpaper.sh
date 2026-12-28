#!/usr/bin/env bash
# wallpaper.sh [restore|random|next|set <file>|pick]
#   restore (default)  re-apply the last wallpaper (or a random one on first run)
#   random|next        pick a random wallpaper from ~/Pictures/Wallpapers
#   set <file>         use a specific image
#   pick               choose from a wofi menu
# Every change also regenerates the colour theme from the image (matugen).
dir="$HOME/Pictures/Wallpapers"
state="$HOME/.cache/wallpaper/current"
mkdir -p "$(dirname "$state")"

images() { find "$dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \) 2>/dev/null | sort; }

ensure_daemon() { pgrep -x awww-daemon >/dev/null || { setsid -f awww-daemon >/dev/null 2>&1; sleep 0.6; }; }

apply() {
    ensure_daemon
    echo "$1" > "$state"
    # hyprlock reads the active wallpaper path from here (see hyprlock.conf `source`)
    printf '$LOCK_WALLPAPER = %s\n' "$1" > "$(dirname "$state")/lock.conf"
    awww img "$1" --resize crop --transition-type grow --transition-pos center \
        --transition-duration 1.2 --transition-fps 60
    theme-switch wallpaper "$1" >/dev/null 2>&1 &
}

solid() {
    . "$HOME/.config/theme/current/palette.sh"
    ensure_daemon
    awww clear "$BG"
}

case "${1:-restore}" in
    restore)
        last=$(cat "$state" 2>/dev/null)
        if [ -f "$last" ]; then apply "$last"
        else img=$(images | shuf -n1); [ -n "$img" ] && apply "$img" || solid; fi ;;
    random|next)
        cur=$(cat "$state" 2>/dev/null)
        img=$(images | grep -vxF "$cur" | shuf -n1); [ -z "$img" ] && img=$(images | shuf -n1)
        [ -n "$img" ] && apply "$img" || solid ;;
    set)
        [ -f "$2" ] && apply "$(realpath "$2")" || { echo "no such file: $2" >&2; exit 1; } ;;
    pick)
        choice=$(images | xargs -d '\n' -n1 basename | wofi --dmenu --prompt "wallpaper" --width 560 --height 420)
        [ -n "$choice" ] && apply "$dir/$choice" ;;
    *) echo "usage: wallpaper.sh [restore|random|next|set <file>|pick]" >&2; exit 1 ;;
esac

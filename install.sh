#!/usr/bin/env bash
# Hyprland + Waybar + wofi + swaync + Neovim + zsh + tmux dotfiles installer (Arch).
# Colours come from the current wallpaper (matugen); keybinds are the author's own.
#
#   ./install.sh                  packages + remove old apps + symlinks + theme
#   ./install.sh --no-packages    skip pacman/AUR installs
#   ./install.sh --no-remove      keep nautilus / dolphin / old Serpantinum
#   ./install.sh --no-link        skip symlinking
#   ./install.sh --dry-run        print what would change, change nothing
#
# Nothing is deleted: configs in the way are moved to ~/dotfiles-backup/<timestamp>/.
# Only two packages are ever uninstalled (nautilus, dolphin), and pacman asks first.
set -euo pipefail

REPO="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")" && pwd)"
SRC="$REPO/home"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/dotfiles-backup/$STAMP"

DO_PKG=1 DO_REMOVE=1 DO_LINK=1 DRY=0
for a in "$@"; do
    case "$a" in
        --no-packages) DO_PKG=0 ;;
        --no-remove)   DO_REMOVE=0 ;;
        --no-link)     DO_LINK=0 ;;
        --dry-run)     DRY=1; DO_PKG=0; DO_REMOVE=0 ;;
        -h|--help)     sed -n '2,12p' "${BASH_SOURCE[0]}"; exit 0 ;;
        *) echo "unknown option: $a" >&2; exit 1 ;;
    esac
done

say()  { printf '\033[1;35m::\033[0m %s\n' "$*"; }
run()  { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }

# Move something out of the way instead of deleting it.
backup() {
    local path="$1" rel="${1#"$HOME"/}"
    [ -e "$path" ] || [ -L "$path" ] || return 0
    run mkdir -p "$BACKUP/$(dirname "$rel")"
    run mv "$path" "$BACKUP/$rel"
    echo "  backed up $rel"
}

# ---------------------------------------------------------------- packages
PACKAGES=(
    hyprland hyprlock hypridle hyprsunset hyprpicker xdg-desktop-portal-hyprland
    waybar wofi swaync libnotify swayosd awww matugen
    grim slurp wl-clipboard cliphist brightnessctl playerctl upower
    ghostty zsh starship fzf eza bat zoxide tmux fastfetch btop cava
    pipewire wireplumber pipewire-pulse pavucontrol
    networkmanager network-manager-applet bluez bluez-utils blueman
    polkit-gnome gnome-keyring thunar power-profiles-daemon
    adw-gtk-theme papirus-icon-theme qt6ct ttf-jetbrains-mono-nerd
    python jq curl git base-devel unzip atuin lazygit superfile
    # Neovim: search, parsers, language servers, and image/PDF previews
    neovim ripgrep fd tree-sitter-cli nodejs npm imagemagick ghostscript poppler
)

install_packages() {
    say "Installing packages (pacman)"
    sudo pacman -S --needed "${PACKAGES[@]}"
}

# ---------------------------------------------------------------- old stuff
remove_old() {
    say "Removing Nautilus and Dolphin (pacman asks for confirmation)"
    local pkgs=() p
    for p in nautilus dolphin; do pacman -Qq "$p" >/dev/null 2>&1 && pkgs+=("$p"); done
    if [ "${#pkgs[@]}" -gt 0 ]; then
        # Fails when another package (e.g. serpantinum) still needs nautilus; that must not stop the install.
        sudo pacman -Rns "${pkgs[@]}" || echo "  skipped: ${pkgs[*]} could not be removed (a dependency needs it). Remove it later by hand."
    else
        echo "  not installed"
    fi

    say "Archiving old desktop configs"
    local c
    for c in .config/serpantinum .config/quickshell .config/kitty .config/nautilus \
             .config/dolphinrc .config/kate .config/katerc .config/kate-externaltoolspluginrc \
             .config/hypr/conf .config/hypr/hyprland.conf .config/hypr/scheme .config/hypr/hyprlock.conf \
             .config/hypr/hyprpaper.conf .config/waybar .config/wofi; do
        backup "$HOME/$c"
    done
    # Serpantinum is no longer started by Hyprland; stop the running instance.
    run pkill -x serpantinumd 2>/dev/null || true
}

# ---------------------------------------------------------------- symlinks
link_one() {
    local src="$1" rel="$2" dst="$HOME/$2"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        return 0                                       # already linked
    fi
    backup "$dst"
    run mkdir -p "$(dirname "$dst")"
    run ln -s "$src" "$dst"
    echo "  linked    $rel"
}

link_all() {
    say "Linking dotfiles into $HOME (backups: $BACKUP)"
    local f
    while IFS= read -r -d '' f; do
        link_one "$f" "${f#"$SRC"/}"
    done < <(find "$SRC" -type f -not -path '*/__pycache__/*' -not -name '*.t3-capture-backup-*' -print0 | sort -z)
    link_one "$REPO/nvim" .config/nvim                 # whole folder, so new files are tracked too
}

# ---------------------------------------------------------------- shell + tmux plugins
clone_once() {
    [ -d "$2" ] && { echo "  present   ${2#"$HOME"/}"; return 0; }
    run git clone --depth 1 "$1" "$2" || echo "  skipped: could not clone $1. Run install.sh again when online."
}

setup_plugins() {
    say "Plugin managers: Zinit (zsh) and TPM (tmux)"
    clone_once https://github.com/zdharma-continuum/zinit.git "${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
    clone_once https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    if command -v tmux >/dev/null && { [ "$DRY" = 1 ] || [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; }; then
        run "$HOME/.tmux/plugins/tpm/bin/install_plugins" || echo "  skipped: open tmux and press prefix + I to install its plugins."
    fi
}

# ---------------------------------------------------------------- Thunar
# Double-click an archive -> extract into a new folder (extract-here); "Open Terminal Here" uses ghostty.
setup_thunar() {
    say "Thunar: extract archives on double-click"
    run mkdir -p "$HOME/.local/share/applications"
    if [ "$DRY" = 1 ]; then echo "  [dry-run] render extract-here.desktop"; else
        sed "s|@HOME@|$HOME|" "$REPO/templates/extract-here.desktop.in" > "$HOME/.local/share/applications/extract-here.desktop"
    fi
    run chmod +x "$SRC/.local/bin/extract-here"
    local mt
    for mt in application/zip application/x-tar application/gzip application/x-bzip2 application/x-xz \
              application/x-7z-compressed application/vnd.rar application/x-rar application/x-compressed-tar \
              application/x-bzip-compressed-tar application/x-xz-compressed-tar application/zstd application/x-zstd-compressed-tar; do
        run xdg-mime default extract-here.desktop "$mt"
    done
    run update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    run thunar -q 2>/dev/null || true   # restart so Thunar picks up the new actions
}

# ---------------------------------------------------------------- theme + extras
post_install() {
    say "Folders, helper scripts, local bin"
    run mkdir -p "$HOME/.local/bin" "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" \
                 "$HOME/.cache/wallpaper" "$HOME/.config/theme/palettes" "$HOME/.config/theme/current"
    run chmod +x "$SRC/.config/theme/theme-switch" "$SRC"/.config/hypr/scripts/*.sh
    run ln -sf "$HOME/.config/theme/theme-switch" "$HOME/.local/bin/theme-switch"

    say "Picking the starting wallpaper"
    local wp="" state="$HOME/.cache/wallpaper/current"
    if [ -f "$state" ]; then wp="$(cat "$state")"; fi
    # Reuse the wallpaper Serpantinum was showing, if any.
    if [ ! -f "$wp" ]; then
        for c in "$HOME"/.cache/serpantinum/wallpaper/current_*; do
            [ -f "$c" ] && [ -f "$(cat "$c")" ] && { wp="$(cat "$c")"; break; }
        done
    fi
    if [ ! -f "$wp" ]; then wp="$(find "$HOME/Pictures/Wallpapers" -maxdepth 1 -type f 2>/dev/null | head -n1 || true)"; fi

    # First install only: keep the user's own generated GTK/btop/cava theme files.
    if [ ! -f "$HOME/.config/theme/current/name" ]; then
        local t
        for t in gtk-3.0/gtk.css gtk-3.0/thunar.css gtk-4.0/gtk.css gtk-4.0/thunar.css btop/themes/current.theme cava/config; do
            [ -L "$HOME/.config/$t" ] || backup "$HOME/.config/$t"
        done
    fi

    if [ -f "$wp" ]; then
        echo "  wallpaper: $wp"
        run bash -c "echo '$wp' > '$state'; printf '\$LOCK_WALLPAPER = %s\n' '$wp' > '$HOME/.cache/wallpaper/lock.conf'"
        say "Generating colours from the wallpaper"
        THEME_NO_RELOAD=1 run "$HOME/.config/theme/theme-switch" wallpaper "$wp"
    else
        echo "  no wallpaper found. Put images in ~/Pictures/Wallpapers, then run:"
        echo "    ~/.config/hypr/scripts/wallpaper.sh random"
        THEME_NO_RELOAD=1 run "$HOME/.config/theme/theme-switch" fallback
    fi

    setup_thunar

    if [ "$(basename "${SHELL:-}")" != zsh ] && command -v zsh >/dev/null; then
        say "Default shell is not zsh — run:  chsh -s \"$(command -v zsh)\""
    fi

    cat <<MSG

Done. Steps that need root or a re-login:
  sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
  Log out and back in (or run: hyprctl reload) so Hyprland starts Waybar, swaync and wofi.

Keybinds: Super+Space launcher, Super+V clipboard, Super+G notification centre,
Super+Shift+W wallpaper picker (re-colours everything), Super+Shift+C colour picker.

Neovim installs its plugins, parsers and language servers the first time you open it.
MSG
}

[ "$DO_PKG" = 1 ] && install_packages
[ "$DO_REMOVE" = 1 ] && remove_old
if [ "$DO_LINK" = 1 ]; then link_all; setup_plugins; fi
post_install

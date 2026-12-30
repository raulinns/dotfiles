# dotfiles

Arch Linux + Hyprland (Lua config, 0.56+). Colours are generated from the
current wallpaper with [matugen](https://github.com/InioX/matugen); keybinds
are the author's own.

| Part | Tool |
|---|---|
| Compositor | Hyprland (`hyprland.lua` + `hyprland/*.lua`), scrolling layout |
| Bar | Waybar, pill style: workspaces, media, focus, clock, prayer times, wifi, speed, bluetooth, volume (up to 150%), CPU/RAM/temp/disk, battery. CPU/RAM/temp/disk are rings that fill with the percentage with an icon inside (hover for details); volume and battery are icon + percentage |
| Launcher / menus | wofi (apps, clipboard, power menu, wallpaper picker) |
| Notifications | swaync (incl. battery low/critical/full via `battery-notify.sh`) |
| Lock / idle | hyprlock + hypridle |
| Terminal | ghostty (tabs at the bottom) + zsh + starship + tmux |
| Wallpaper | awww; changing it re-colours Waybar, wofi, swaync, ghostty, GTK, hyprlock, Hyprland borders |

Not themed on purpose: Discord, VS Code, Spotify, Firefox, Neovim.

## Install

```sh
git clone https://github.com/raulinns/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # look first
./install.sh
```

Options: `--no-packages`, `--no-remove`, `--no-link`, `--dry-run`.
Nothing is deleted: files in the way go to `~/dotfiles-backup/<timestamp>/`.
The installer also uninstalls Nautilus and Dolphin (pacman asks first; skip with `--no-remove`)
and moves the old Serpantinum config to the backup folder.

Layout: `home/` mirrors `$HOME`; `install.sh` symlinks every file in it, `.zshrc` and `.tmux.conf` included.
`nvim/` is linked as a whole folder to `~/.config/nvim`. The installer also fetches Zinit (zsh) and TPM (tmux)
when they are missing. `archive/legacy-2026-11/` keeps the previous flat configs.

## Keybinds (`SUPER` = Super)

| Keys | Action |
|---|---|
| `Return` / `E` / `B` / `O` | Terminal / files / browser / Obsidian |
| `Space` | Launcher (wofi) |
| `V` | Clipboard history |
| `G` / `Shift+A` | Notification centre |
| `I` / `Shift+B` / `P` | Open or close the Wi-Fi / Bluetooth / Volume panel (small wofi popup, press again to close) |

Clicking the Wi-Fi, Bluetooth or volume icon in the bar opens the same small panel; right-click turns Wi-Fi / Bluetooth on or off.
| `X` / `Ctrl+Alt+Delete` | Power menu |
| `Shift+M` | Lock |
| `Shift+W` / `Alt+W` | Wallpaper picker / random wallpaper (re-colours the desktop) |
| `W` | Close window |
| `T` / `F` / `D` / `A` | Float / fullscreen / pseudo / column width 50%↔100% |
| `←↑↓→` or `hjkl` | Focus (`Shift` move, `Alt` resize) |
| `1…0` | Workspace (`Shift` send window) |
| `N` / `Shift+N` | Move workspace to monitor 0 / 1 |
| `Shift+D` | Duplicate / extend the external display |
| `Print` / `Shift+S` | Screenshot (area); `Super+Print` full screen |
| `Shift+C` | Colour picker |
| `Shift+R` | Reload Hyprland, Waybar and swaync |

## Prayer times

`hypr/scripts/prayer.sh` uses the Aladhan API (Kemenag RI, method 20) for Bandung and caches one file per day.
Change the city in `~/.config/prayer.conf`:

```
LAT=-6.9203
LON=107.6233
METHOD=20
SCHOOL=0
```

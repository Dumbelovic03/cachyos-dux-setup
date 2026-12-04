#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ROOT=$PWD
[[ $EUID -ne 0 ]] || { echo 'Pokreni bez sudo.'; exit 1; }
source scripts/select-wallpapers.sh
source scripts/login-shell.sh
python3 scripts/terminal-configs.py status
select_wallpapers || { echo 'Otkazano.'; exit 0; }
show_wallpaper_plan
read -r -p 'Vratiti dostupne Kitty/Fastfetch konfiguracije i postaviti Bash? [y/N] ' answer
[[ $answer == [yY] ]] || exit 0
umask 077
backup="$HOME/.local/state/cachyos-dux-setup/personal-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
python3 scripts/terminal-configs.py restore --backup "$backup"
if (( restore_wallpapers )); then
    copy_wallpapers "$wallpaper_source" "$HOME/Documents/Pozadine"
fi
set_login_bash
printf '\nGotovo. Dux i Niri nisu menjani.\nBackup: %s\nOdjavi se i prijavi za novi login shell.\n' "$backup"

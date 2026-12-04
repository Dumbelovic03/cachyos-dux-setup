#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $EUID -ne 0 ]] || { echo 'Pokreni bez sudo.'; exit 1; }
source scripts/login-shell.sh
source scripts/terminal-startup.sh
umask 077
backup="$HOME/.local/state/cachyos-dux-setup/personal-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
python3 scripts/terminal-configs.py restore --backup "$backup"
set_login_bash
enable_fastfetch_startup "$backup"
printf '\nGotovo. Dux i Niri nisu menjani.\nBackup: %s\nOtvori nov terminal.\n' "$backup"

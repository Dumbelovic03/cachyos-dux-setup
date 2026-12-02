#!/usr/bin/env bash
set -euo pipefail
if ! command -v dms-greeter >/dev/null; then
    if pacman -Si dux-greeter >/dev/null 2>&1; then
        sudo pacman -S --needed dux-greeter
    else
        echo 'Greeter nije u repozitorijumu. Zvanični prebuilt: https://github.com/duxlabs-dev/dux-greeter/releases'
        echo 'Preuzmi kompatibilno izdanje, proveri checksum ako je objavljen, instaliraj prema https://duxlabs.dev/docs/dms-greeter/installation i ponovi ovu skriptu.'
        exit 1
    fi
fi
printf '%s\n' 'Greeter enable može odmah prekinuti grafičku sesiju. Pokreni iz TTY (Ctrl+Alt+F3), ne iz grafičkog terminala.'
[[ -z ${WAYLAND_DISPLAY:-}${DISPLAY:-} && -t 0 ]] || exit 1
read -r -p 'Aktivirati greetd umesto sadašnjeg display managera? [y/N] ' ans
[[ $ans == [yY] ]] || exit 0
if [[ -d /etc/greetd ]]; then sudo cp -a /etc/greetd "/etc/greetd.backup-$(date +%s)"; fi
dms-greeter enable
dms-greeter sync
dms-greeter status

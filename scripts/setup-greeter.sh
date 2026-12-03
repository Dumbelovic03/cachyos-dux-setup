#!/usr/bin/env bash
set -Eeuo pipefail
terminal=$(tty 2>/dev/null || true)
[[ $terminal =~ ^/dev/tty[0-9]+$ && -z ${WAYLAND_DISPLAY:-}${DISPLAY:-} && $EUID -ne 0 ]] || { echo 'Pokreni greeter iz lokalnog TTY kao obican korisnik.' >&2; exit 1; }
if ! command -v dms-greeter >/dev/null; then
    found=0
    for pkg in dux-greeter dux-greeter-bin greetd-dms-greeter-bin; do
        if pacman -Si "$pkg" >/dev/null 2>&1; then sudo pacman -S --needed "$pkg"; found=1; break; fi
    done
    if (( !found )); then
        [[ $(uname -m) == x86_64 ]] || { echo 'Manual greeter download requires x86_64.' >&2; exit 1; }
        # Official prebuilt release documented by Dux. No AUR required.
        tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
        curl -fL --proto '=https' --retry 3 https://github.com/duxlabs-dev/dux-greeter/releases/latest/download/dms-greeter-linux-amd64.tar.gz -o "$tmp/greeter.tar.gz"
        tar -xOzf "$tmp/greeter.tar.gz" dms-greeter-linux-amd64 > "$tmp/dms-greeter"
        [[ -s $tmp/dms-greeter ]] || exit 1
        chmod 755 "$tmp/dms-greeter"
        "$tmp/dms-greeter" --help >/dev/null
        sudo install -Dm755 "$tmp/dms-greeter" /usr/local/bin/dms-greeter
    fi
fi
if [[ -d /etc/greetd ]]; then sudo cp -a /etc/greetd "/etc/greetd.backup-$(date +%s)-$$"; fi
# Official manual setup for a prebuilt binary or distro package.
dms-greeter enable
dms-greeter sync
dms-greeter status || echo 'Proveri dms-greeter status posle restarta.'
sudo systemctl is-enabled --quiet greetd.service

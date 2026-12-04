#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -ne 0 ]] || { echo 'Pokreni kao obican korisnik.' >&2; exit 1; }
if ! command -v dms-greeter >/dev/null; then
    found=0
    for pkg in dux-greeter dux-greeter-bin greetd-dms-greeter-bin; do
        if pacman -Si "$pkg" >/dev/null 2>&1; then sudo pacman -S --needed --noconfirm "$pkg"; found=1; break; fi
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
# Official manual setup, but never start or stop a display manager during installation.
command -v dms-greeter >/dev/null
getent passwd greeter >/dev/null || { echo 'greetd greeter nalog nije pronadjen.' >&2; exit 1; }
getent group greeter >/dev/null || { echo 'greetd greeter grupa nije pronadjena.' >&2; exit 1; }
sudo install -d -m755 /etc/greetd
sudo install -d -m755 -o greeter -g greeter /var/cache/dms-greeter
binary=$(command -v dms-greeter)
printf '[terminal]\nvt = 1\n[default_session]\nuser = "greeter"\ncommand = "%s --command niri"\n' "$binary" | sudo tee /etc/greetd/config.toml >/dev/null
# Replacing the boot-time symlink does not stop the current display manager.
# Disable future startup of known alternate managers without --now.
for manager in sddm.service gdm.service lightdm.service ly.service; do
    if systemctl is-enabled --quiet "$manager"; then sudo systemctl disable "$manager"; fi
done
sudo systemctl enable --force greetd.service
sudo systemctl is-enabled --quiet greetd.service
# Sync theme only; never run dms-greeter enable (it starts greetd immediately).
sudo usermod -aG greeter "$(id -un)"
DMS_PRIVESC=sudo dms-greeter sync </dev/null || echo 'Upozorenje: tema greeter-a nije sinhronizovana; ponovi dms-greeter sync nakon restarta.'

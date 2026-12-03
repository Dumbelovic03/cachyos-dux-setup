#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -eq 0 ]] || exit 1
# Keep the compositor and all dependencies; require the real replacement first.
pacman -Q niri dux-shell quickshell greetd >/dev/null
packages=()
for pkg in cachyos-niri-noctalia noctalia noctalia-shell noctalia-shell-git noctalia-git noctalia-greeter noctalia-greeter-bin noctalia-greeter-git noctalia-qs noctalia-qs-git; do
    if pacman -Q "$pkg" >/dev/null 2>&1; then packages+=("$pkg"); fi
done
if ((${#packages[@]})); then pacman -R --noconfirm "${packages[@]}"; fi
systemctl disable cachyos-dux-finalize.service
echo 'Dux migration complete.'

#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -ne 0 ]] || { echo 'Config deployment must run as normal user.' >&2; exit 1; }
# HOME belongs to the service User=. Use the normal CachyOS config location.
config="$HOME/.config"
pending="$config/.cachyos-dux-pending-niri"
old="$config/.cachyos-dux-old-niri-$(date +%Y%m%d-%H%M%S)-$$"
if [[ -d $pending && ! -L $pending ]]; then
    niri validate --config "$pending/config.kdl"
    if [[ -e $config/niri || -L $config/niri ]]; then mv -- "$config/niri" "$old"; fi
    if ! mv -- "$pending" "$config/niri"; then
        if [[ -e $old || -L $old ]]; then mv -- "$old" "$config/niri"; fi
        exit 1
    fi
    echo "Previous Niri config: $old"
fi
# A successful previous deployment can be retried if package cleanup failed.
[[ -f $config/niri/config.kdl ]] || exit 1
niri validate --config "$config/niri/config.kdl"
# Move only known Noctalia paths to private backup; no destructive deletion.
backup="$HOME/.local/state/cachyos-dux-setup/noctalia-$(date +%Y%m%d-%H%M%S)-$$"
for rel in .config/noctalia .config/noctalia-shell .config/quickshell/noctalia-shell .local/state/noctalia .local/share/noctalia .config/autostart/noctalia.desktop .config/autostart/noctalia-shell.desktop; do
    if [[ -e $HOME/$rel || -L $HOME/$rel ]]; then
        mkdir -p -- "$backup/$(dirname "$rel")"
        mv -- "$HOME/$rel" "$backup/$rel"
    fi
done

#!/usr/bin/env bash
# Sourced by the installer. Never kill the compositor or stop the display manager.
prepare_quickshell_migration() {
    local pkg answer
    if pacman -Q quickshell >/dev/null 2>&1; then return 0; fi
    if ! pacman -Q noctalia-qs >/dev/null 2>&1 && ! pacman -Q noctalia-qs-git >/dev/null 2>&1; then return 0; fi
    echo 'Pronasao sam Noctalia Quickshell fork, koji moze biti u konfliktu sa standardnim Quickshell-om.'
    echo 'Ako nastavis, Noctalia panel moze nestati tokom instalacije. Niri i terminal se ne zaustavljaju.'
    read -r -p 'Zameniti Noctalia Quickshell fork? [y/N] ' answer
    [[ $answer == [yY] ]] || { echo 'Migracija otkazana; paketi su prethodno mogli biti azurirani.'; exit 1; }
    # Removing the fork and its exact known dependants is necessary before installing
    # the real quickshell. Pacman still checks dependencies; never use -Rdd/-Rc.
    local -a old=()
    for pkg in cachyos-niri-noctalia noctalia noctalia-shell noctalia-shell-git noctalia-git noctalia-greeter noctalia-greeter-bin noctalia-greeter-git noctalia-qs noctalia-qs-git; do
        if pacman -Q "$pkg" >/dev/null 2>&1; then old+=("$pkg"); fi
    done
    if ((${#old[@]})); then sudo pacman -R "${old[@]}"; fi
}
queue_dux_migration() {
    local config=$1 user pending unit
    user=$(id -un)
    [[ $user =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]] || { echo 'Nepodrzano korisnicko ime za systemd migraciju.' >&2; return 1; }
    pending="$HOME/.config/.cachyos-dux-pending-niri"
    if [[ -e $pending || -L $pending ]]; then
        mv -- "$pending" "$pending.previous-$(date +%s)-$$"
    fi
    cp -a -- "$config" "$pending"
    # Unit and executed scripts are root-owned. User config deployment is unprivileged.
    sudo install -Dm755 scripts/apply-niri-on-boot.sh /usr/local/libexec/cachyos-dux-apply-niri
    sudo install -Dm755 scripts/remove-noctalia-on-boot.sh /usr/local/libexec/cachyos-dux-remove-noctalia
    unit=$(mktemp)
    cat > "$unit" <<UNIT
[Unit]
Description=Finalize CachyOS Dux migration before graphical login
After=local-fs.target
Before=display-manager.service greetd.service
RequiresMountsFor=%h

[Service]
Type=oneshot
User=$user
ExecStart=/usr/local/libexec/cachyos-dux-apply-niri
ExecStartPost=+/usr/local/libexec/cachyos-dux-remove-noctalia
TimeoutStartSec=5min

[Install]
WantedBy=multi-user.target
UNIT
    # %h in a system unit is root's home, not User's home; use the actual path.
    # CachyOS home paths normally have no spaces; reject unusual unit syntax.
    if [[ $HOME != /home/"$user" ]]; then
        rm -f -- "$unit"
        echo 'Nestandardni home direktorijum; migracija nije zakazana.' >&2
        return 1
    fi
    sed -i "s|RequiresMountsFor=%h|RequiresMountsFor=/home/$user|" "$unit"
    sudo install -Dm644 "$unit" /etc/systemd/system/cachyos-dux-finalize.service
    rm -f -- "$unit"
    sudo systemctl daemon-reload
    sudo systemctl enable cachyos-dux-finalize.service
}

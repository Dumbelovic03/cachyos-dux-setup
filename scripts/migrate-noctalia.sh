#!/usr/bin/env bash
require_local_tty() {
    local terminal
    terminal=$(tty 2>/dev/null || true)
    if [[ ! $terminal =~ ^/dev/tty[0-9]+$ || -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
        printf '\nInstalacija migracije zahteva lokalni TTY. Sacuvaj otvorene fajlove.\n'
        printf 'Ctrl+Alt+F3 (u GNOME Boxes koristi Send Key), prijavi se i pokreni:\n'
        printf 'cd %q\nbash install.sh\n' "$ROOT"
        printf 'U TTY instalater sam moze zaustaviti staru graficku sesiju. Sistem nije menjan.\n'
        exit 1
    fi
}
prepare_migration_session() {
    local answer
    require_local_tty
    if pgrep -u "$UID" -x niri >/dev/null || pgrep -u "$UID" -x dms >/dev/null || systemctl is-active --quiet display-manager.service || systemctl is-active --quiet greetd.service; then
        echo 'Stara graficka sesija ili display manager jos radi.'
        echo 'Zaustavljanje zatvara otvorene graficke programe. Sacuvaj rad pre nastavka.'
        read -r -p 'Zaustaviti graficku sesiju i nastaviti u ovom TTY? [y/N] ' answer
        [[ $answer == [yY] ]] || { echo 'Otkazano.'; exit 0; }
        if systemctl is-active --quiet display-manager.service; then sudo systemctl stop display-manager.service; fi
        if systemctl is-active --quiet greetd.service; then sudo systemctl stop greetd.service; fi
        if systemctl --user is-active --quiet niri.service; then systemctl --user stop niri.service; fi
        if systemctl --user is-active --quiet dms.service; then systemctl --user stop dms.service; fi
        if pgrep -u "$UID" -x niri >/dev/null || pgrep -u "$UID" -x dms >/dev/null; then
            echo 'Niri/Dux jos radi. Odjavi staru sesiju (ne ovaj TTY) i ponovi instalaciju.' >&2
            exit 1
        fi
    fi
}
remove_noctalia() {
    local backup=$1 pkg unit rel
    local -a remove=()
    # Exact names only. No recursive removal, no cascade, no dependency bypass.
    for pkg in cachyos-niri-noctalia noctalia noctalia-shell noctalia-shell-git noctalia-git noctalia-greeter noctalia-greeter-bin noctalia-greeter-git; do
        if pacman -Q "$pkg" >/dev/null 2>&1; then remove+=("$pkg"); fi
    done
    for unit in noctalia.service noctalia-shell.service; do
        if systemctl --user cat "$unit" >/dev/null 2>&1; then systemctl --user disable --now "$unit"; fi
    done
    if ((${#remove[@]})); then
        printf 'Uklanjanje stare Noctalie: %s\n' "${remove[*]}"
        sudo pacman -R "${remove[@]}"
    fi
    # Keep old settings for recovery; never delete personal data.
    for rel in .config/noctalia .config/noctalia-shell .config/quickshell/noctalia-shell .local/state/noctalia .local/share/noctalia .config/autostart/noctalia.desktop .config/autostart/noctalia-shell.desktop; do
        if [[ -e $HOME/$rel || -L $HOME/$rel ]]; then
            mkdir -p "$backup/noctalia/$(dirname "$rel")"
            mv -- "$HOME/$rel" "$backup/noctalia/$rel"
        fi
    done
}

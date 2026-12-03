#!/usr/bin/env bash
# Sourced by install.sh; Bash only, no packages needed before the menu.
app_label() {
    case "$1" in
        zen-browser-bin) echo 'Zen Browser';;
        nautilus) echo 'Nautilus';;
        kitty) echo 'Kitty';;
        fastfetch) echo 'Fastfetch';;
        btop) echo 'Btop';;
        baobab) echo 'GNOME Disk Usage';;
        gnome-calculator) echo 'GNOME Calculator';;
        okular) echo 'Okular';;
        freecad) echo 'FreeCAD';;
        obsidian) echo 'Obsidian';;
        zed) echo 'Zed';;
        steam) echo 'Steam';;
        bitwarden) echo 'Bitwarden';;
        calibre) echo 'Calibre';;
        qbittorrent) echo 'qBittorrent';;
        obs-studio) echo 'OBS Studio';;
        gnome-boxes) echo 'GNOME Boxes';;
        mpv) echo 'MPV';;
        torbrowser-launcher) echo 'Tor Browser Launcher';;
        com.bambulab.BambuStudio) echo 'Bambu Studio';;
        com.orcaslicer.OrcaSlicer) echo 'Orca Slicer';;
        com.discordapp.Discord) echo 'Discord';;
        com.super_productivity.SuperProductivity) echo 'Super Productivity';;
        com.viber.Viber) echo 'Viber';;
        org.localsend.localsend_app) echo 'LocalSend';;
        org.onlyoffice.desktopeditors) echo 'OnlyOffice';;
        *) printf '%s\n' "$1";;
    esac
}

# Input arrays: apps, flat. Output: selected_apps, selected_flat.
select_apps() {
    local mode=${1:-menu} i n mark answer item valid count
    local -a all=("${apps[@]}" "${flat[@]}") enabled=() tokens=() indices=()
    local total=${#all[@]} pac_count=${#apps[@]}
    selected_apps=(); selected_flat=()
    for ((i=0; i<total; i++)); do
        if [[ $mode == none ]]; then enabled[i]=0; else enabled[i]=1; fi
    done
    if [[ $mode == menu ]]; then
        while :; do
            count=0
            printf '\n=== IZBOR APLIKACIJA ===\n'
            for ((i=0; i<total; i++)); do
                if ((i==0)); then printf '\nPacman:\n'; fi
                if ((i==pac_count)); then printf '\nFlatpak:\n'; fi
                if [[ ${enabled[i]} == 1 ]]; then mark=x; count=$((count+1)); else mark=' '; fi
                printf ' [%s] %2d. %s\n' "$mark" "$((i+1))" "$(app_label "${all[i]}")"
            done
            printf '\nIzabrano: %d/%d. Brojevi menjaju izbor (npr. 4 9 12).\n' "$count" "$total"
            printf 'all = sve | none = nijedna | Enter/done = potvrdi | q = izlaz\n'
            if ! read -r -p 'Izbor: ' answer; then return 1; fi
            case "$answer" in
                ''|done) break;;
                q|quit) return 1;;
                all) for ((i=0; i<total; i++)); do enabled[i]=1; done;;
                none) for ((i=0; i<total; i++)); do enabled[i]=0; done;;
                *)
                    read -r -a tokens <<< "$answer"
                    valid=1; indices=()
                    for item in "${tokens[@]}"; do
                        if [[ ! $item =~ ^[0-9]{1,4}$ ]]; then valid=0; break; fi
                        n=$((10#$item))
                        if ((n<1 || n>total)); then valid=0; break; fi
                        indices+=("$((n-1))")
                    done
                    if (( !valid || ${#indices[@]}==0 )); then
                        printf 'Neispravan izbor; nijedna stavka nije promenjena.\n'
                        continue
                    fi
                    for i in "${indices[@]}"; do enabled[i]=$((1-enabled[i])); done;;
            esac
        done
    fi
    for ((i=0; i<total; i++)); do
        if [[ ${enabled[i]} == 1 ]]; then
            if ((i<pac_count)); then selected_apps+=("${all[i]}"); else selected_flat+=("${all[i]}"); fi
        fi
    done
}

show_app_plan() {
    printf '\n=== PLAN INSTALACIJE ===\n'
    printf 'Obavezni sistemski paketi (Niri/Dux, servisi i alati): %d\n' "${#required[@]}"
    printf '  %s\n' "${required[@]}"
    printf '\nPacman aplikacije (%d):\n' "${#selected_apps[@]}"
    if ((${#selected_apps[@]})); then printf '  %s\n' "${selected_apps[@]}"; else echo '  (nijedna)'; fi
    printf '\nFlatpak aplikacije (%d):\n' "${#selected_flat[@]}"
    if ((${#selected_flat[@]})); then printf '  %s\n' "${selected_flat[@]}"; else echo '  (nijedna)'; fi
    printf '\nPostojece aplikacije se ne deinstaliraju. Preostale Dux/Niri postavke ostaju iste.\n'
    local name
    for name in zen-browser-bin nautilus kitty; do
        if [[ ! " ${selected_apps[*]} " == *" $name "* ]]; then
            printf 'Napomena: precica za %s ostaje, ali aplikacija nece biti instalirana.\n' "$(app_label "$name")"
        fi
    done
}

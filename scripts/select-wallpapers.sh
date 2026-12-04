#!/usr/bin/env bash
wallpaper_files() {
    find "$1" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.avif' -o -iname '*.bmp' -o -iname '*.gif' \) -print0
}
count_wallpapers() {
    local file
    wallpaper_count=0
    if [[ -d $wallpaper_source && ! -L $wallpaper_source ]]; then
        while IFS= read -r -d '' file; do wallpaper_count=$((wallpaper_count+1)); done < <(wallpaper_files "$wallpaper_source")
    fi
}
select_wallpapers() {
    local answer candidate
    restore_wallpapers=0
    wallpaper_source="$ROOT/.private/Pozadine"
    count_wallpapers
    printf '\n=== IZBOR POZADINA ===\n'
    printf 'Lokalni backup: %s slika.\n' "$wallpaper_count"
    while :; do
        printf 'Vratiti sve svoje pozadine? [y/n/q] '
        IFS= read -r answer || return 1
        case "$answer" in
            y|Y|yes|YES|da|DA)
                if (( wallpaper_count > 0 )); then restore_wallpapers=1; return 0; fi
                echo 'Pozadine nisu na GitHub-u. Raspakuj privatni backup ili navedi postojeci direktorijum sa slikama.'
                printf 'Putanja do foldera Pozadine (prazno = nazad): '
                IFS= read -r candidate || return 1
                [[ -n $candidate ]] || continue
                case "$candidate" in '~/'*) candidate="$HOME/${candidate:2}";; esac
                if [[ -d $candidate && ! -L $candidate ]]; then
                    wallpaper_source=$(realpath -- "$candidate") || return 1
                    count_wallpapers
                    if (( wallpaper_count > 0 )); then restore_wallpapers=1; return 0; fi
                fi
                echo 'Nema dostupnih slika na toj putanji; izaberi ponovo.';;
            n|N|no|NO|ne|NE) return 0;;
            q|Q|quit) return 1;;
            *) echo 'Unesi y, n ili q.';;
        esac
    done
}
show_wallpaper_plan() {
    if (( restore_wallpapers )); then
        printf 'Pozadine: DA — %s slika.\n' "$wallpaper_count"
    else
        echo 'Pozadine: NE — bez kopiranja ili vracanja sacuvane aktivne pozadine.'
    fi
}
copy_wallpapers() {
    local src=$1 dst=$2 file rel
    [[ -d $src && ! -L $src ]] || return 0
    mkdir -p -- "$dst"
    if [[ $(realpath -- "$src") == $(realpath -- "$dst") ]]; then return 0; fi
    wallpaper_files "$src" | while IFS= read -r -d '' file; do
        rel=${file#"$src/"}
        printf '%s\0' "$rel"
    done | rsync -rt --from0 --files-from=- --ignore-existing -- "$src/" "$dst/"
}

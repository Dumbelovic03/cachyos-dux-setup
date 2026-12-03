#!/usr/bin/env bash
# Sourced by installer/exporter. No writes during menu/plan.
wallpaper_files() {
    find "$1" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.avif' -o -iname '*.bmp' -o -iname '*.gif' \) -print0
}
select_wallpapers() {
    local src="$ROOT/.private/Pozadine" answer file
    restore_wallpapers=0
    wallpaper_count=0
    if [[ -d $src && ! -L $src && ! -L $ROOT/.private ]]; then
        while IFS= read -r -d '' file; do wallpaper_count=$((wallpaper_count+1)); done < <(wallpaper_files "$src")
    fi
    printf '\n=== IZBOR POZADINA ===\n'
    if (( wallpaper_count == 0 )); then
        echo 'Nema slika u lokalnom .private/Pozadine backupu. Pozadine se preskacu.'
        return 0
    fi
    printf 'Lokalni backup: %s slika (ukljucujuci podfoldere).\n' "$wallpaper_count"
    while :; do
        if ! read -r -p 'Vratiti sve pozadine? [y/N/q] ' answer; then return 1; fi
        case "$answer" in
            y|Y|yes|YES|da|DA) restore_wallpapers=1; return 0;;
            ''|n|N|no|NO|ne|NE) return 0;;
            q|Q|quit) return 1;;
            *) echo 'Unesi y (da), n (ne) ili q (izlaz).';;
        esac
    done
}
show_wallpaper_plan() {
    if (( restore_wallpapers )); then
        printf 'Pozadine: DA — %s slika iz lokalnog backupa.\n' "$wallpaper_count"
    else
        echo 'Pozadine: NE — bez kopiranja ili vracanja sacuvane aktivne pozadine.'
    fi
}
copy_wallpapers() {
    local src=$1 dst=$2 file rel
    [[ -d $src && ! -L $src ]] || return 0
    mkdir -p -- "$dst"
    # rsync uses only regular image files, excludes links, preserves nested paths.
    wallpaper_files "$src" | while IFS= read -r -d '' file; do
        rel=${file#"$src/"}
        printf '%s\0' "$rel"
    done | rsync -rt --from0 --files-from=- --ignore-existing -- "$src/" "$dst/"
}

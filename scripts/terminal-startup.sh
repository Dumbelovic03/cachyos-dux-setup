#!/usr/bin/env bash
# Start Fastfetch only in interactive terminal shells; do not alter noninteractive scripts.
enable_fastfetch_startup() {
    local backup=$1 rc="$HOME/.bashrc" profile name
    command -v fastfetch >/dev/null || return 0
    mkdir -p "$backup"
    for name in .bashrc .bash_profile .bash_login .profile; do
        if [[ -f "$HOME/$name" && ! -e "$backup/$name" ]]; then cp -a "$HOME/$name" "$backup/$name"; fi
    done
    touch "$rc"
    if ! grep -Fq '# BEGIN cachyos-dux-fastfetch' "$rc"; then
        cat >> "$rc" <<'BLOCK'

# BEGIN cachyos-dux-fastfetch
if [[ $- == *i* && -t 1 && -z ${CACHYOS_DUX_FETCH_SHOWN:-} ]] && command -v fastfetch >/dev/null 2>&1; then
    export CACHYOS_DUX_FETCH_SHOWN=1
    fastfetch || true
fi
# END cachyos-dux-fastfetch
BLOCK
    fi
    # Bash login shells read only the first existing login profile. Source .bashrc
    # if there is no existing source line, preserving the original profile.
    profile="$HOME/.bash_profile"
    for name in .bash_profile .bash_login .profile; do
        if [[ -f "$HOME/$name" ]]; then profile="$HOME/$name"; break; fi
    done
    if ! grep -Eq '^[[:space:]]*([^#]*[[:space:]])?((source|\.)[[:space:]]+).*\.bashrc' "$profile" 2>/dev/null; then
        printf '\nif [ -n "${BASH_VERSION:-}" ] && [ -f "$HOME/.bashrc" ]; then . "$HOME/.bashrc"; fi\n' >> "$profile"
    fi
    echo 'Fastfetch: automatski pri otvaranju Bash terminala.'
}

#!/usr/bin/env bash
# Change the account's default shell without closing the graphical session.
set_login_bash() {
    local account current target
    account=$(id -un)
    target=/bin/bash
    [[ -x $target ]] || { echo 'Bash nije instaliran.' >&2; return 1; }
    if ! grep -Fxq "$target" /etc/shells; then
        target=/usr/bin/bash
        grep -Fxq "$target" /etc/shells || { echo 'Bash nije u /etc/shells.' >&2; return 1; }
    fi
    current=$(getent passwd "$account" | cut -d: -f7)
    if [[ $current != "$target" && $current != /bin/bash && $current != /usr/bin/bash ]]; then
        sudo chsh -s "$target" "$account" || return 1
    fi
    echo "Login shell: $(getent passwd "$account" | cut -d: -f7) (vidljivo posle nove prijave)."
}

#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $EUID -ne 0 ]] || exit 1
umask 077
mkdir -p .private/review .private/extras
chmod 700 .private
python3 scripts/export-current.py
python3 scripts/terminal-configs.py export
printf '%s\n' 'Kitty/Fastfetch izvezeni u .private/extras. Pozadine se ne kopiraju.'

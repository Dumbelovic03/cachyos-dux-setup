#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $EUID -ne 0 ]] || exit 1
ROOT=$PWD
source scripts/select-wallpapers.sh
umask 077
mkdir -p .private/Pozadine .private/review .private/extras
chmod 700 .private
# Export only selected current configuration to an ignored local review area.
# Never automatically overwrite public templates or commit/push.
python3 scripts/export-current.py
python3 scripts/terminal-configs.py export
if [[ -d $HOME/Documents/Pozadine ]]; then
  copy_wallpapers "$HOME/Documents/Pozadine" "$ROOT/.private/Pozadine"
fi
printf '%s\n' 'Lokalni izvoz: .private/ (ignorisano u Git-u).' 'Pregledaj .private/review/ pre ručnog prenosa u config/. Slike i extras prenesi zasebno, nikada u javni Git.'

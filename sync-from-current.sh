#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $EUID -ne 0 ]] || exit 1
umask 077
mkdir -p .private/Pozadine .private/review .private/extras
chmod 700 .private
# Export only selected current configuration to an ignored local review area.
# Never automatically overwrite public templates or commit/push.
python3 scripts/export-current.py
if [[ -d $HOME/Documents/Pozadine ]]; then
  find "$HOME/Documents/Pozadine" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.avif' \) -exec cp -p -t .private/Pozadine/ -- {} +
fi
printf '%s\n' 'Lokalni izvoz: .private/ (ignorisano u Git-u).' 'Pregledaj .private/review/ pre ručnog prenosa u config/. Slike i extras prenesi zasebno, nikada u javni Git.'

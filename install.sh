#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ROOT=$PWD
trap 'echo "Instalacija prekinuta na liniji $LINENO. Procitaj gresku iznad; ne restartuj dok se ne resi." >&2' ERR
source scripts/select-apps.sh
source scripts/select-wallpapers.sh
source scripts/migrate-noctalia.sh
source scripts/login-shell.sh
mapfile -t required < packages/system.txt
mapfile -t apps < packages/apps.txt
mapfile -t flat < packages/flatpak.txt
mode=menu; plan_only=0
case "${1:-}" in
    '') ;;
    --plan) mode=all; plan_only=1;;
    --select-plan) plan_only=1;;
    --all-apps) mode=all;;
    --no-apps) mode=none;;
    -h|--help) echo 'Usage: bash install.sh [--plan|--select-plan|--all-apps|--no-apps]'; exit 0;;
    *) echo "Nepoznata opcija: $1"; exit 2;;
esac
[[ $# -le 1 ]] || { echo 'Koristi samo jednu opciju.'; exit 2; }
if (( !plan_only )); then
    [[ $EUID -ne 0 ]] || { echo 'Pokreni kao običan korisnik, ne sudo.'; exit 1; }
    [[ -f /etc/os-release ]] && grep -qi cachyos /etc/os-release || { echo 'Samo CachyOS.'; exit 1; }
fi
select_apps "$mode" || { echo 'Otkazano. Sistem nije menjan.'; exit 0; }
if [[ ${1:-} == --plan ]]; then
    restore_wallpapers=0
    echo 'Pozadine: opcioni lokalni backup (izbor pri instalaciji).'
else
    select_wallpapers || { echo 'Otkazano. Sistem nije menjan.'; exit 0; }
fi
show_app_plan
if [[ ${1:-} != --plan ]]; then show_wallpaper_plan; fi
if command -v python3 >/dev/null; then python3 scripts/terminal-configs.py status; fi
(( !plan_only )) || exit 0
read -r -p 'Instalirati izabrane pakete, zameniti Noctaliu Dux-om i vratiti konfiguraciju? [y/N] ' answer
[[ $answer == [yY] ]] || exit 0
if pgrep -u "$UID" -x dms >/dev/null; then
    echo 'Dux vec radi; ovaj migracioni instalater je namenjen svezem CachyOS-u sa Noctaliom.' >&2
    exit 1
fi
sudo -v
echo "Instalacija iz aktivne sesije: Niri i terminal ostaju pokrenuti."
sudo pacman -Syu
missing=(); available=()
for pkg in "${required[@]}"; do pacman -Si "$pkg" >/dev/null 2>&1 || missing+=("$pkg"); done
if ((${#missing[@]})); then printf 'Nedostaju sistemski paketi: %s\n' "${missing[*]}"; exit 1; fi
prepare_quickshell_migration
sudo pacman -S --needed "${required[@]}"
for pkg in "${selected_apps[@]}"; do if pacman -Si "$pkg" >/dev/null 2>&1; then available+=("$pkg"); else echo "PRESKOČENO (nema repo paketa): $pkg"; fi; done
((${#available[@]}==0)) || sudo pacman -S --needed "${available[@]}"
if ((${#selected_flat[@]})); then
  flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  flatpak install --user --noninteractive -y flathub "${selected_flat[@]}"
fi
umask 077
backup="$HOME/.local/state/cachyos-dux-setup/backup-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
for f in .config/niri .config/dms .config/gtk-3.0 .config/gtk-4.0 .config/paru .bashrc .local/bin/niri-nautilus .local/bin/niri-layout-notify.py .local/bin/cachyos-update .config/cachyos-dux-setup .config/fish/functions/paru.fish; do
 if [[ -e $HOME/$f || -L $HOME/$f ]]; then mkdir -p "$backup/$(dirname "$f")"; cp -a "$HOME/$f" "$backup/$f"; fi
done
stage=$(mktemp -d); trap 'rm -rf -- "$stage"' EXIT
python3 scripts/render.py "$stage"
niri validate --config "$stage/.config/niri/config.kdl"
# Never replace the live Niri config; deploy it at the next boot before login.
# Dux settings can be installed now on the intended stock Noctalia system.
mkdir -p "$HOME/.config"
if [[ -e "$HOME/.config/dms" || -L "$HOME/.config/dms" ]]; then
    mv "$HOME/.config/dms" "$backup/original-dms"
fi
cp -a "$stage/.config/dms" "$HOME/.config/dms"
mkdir -p "$HOME/.local/bin" "$HOME/.config/cachyos-dux-setup" "$HOME/Documents/Pozadine"
install -m755 "$stage/.local/bin/"* "$HOME/.local/bin/"
install -m755 update.sh "$HOME/.local/bin/cachyos-update"
install -m644 scripts/paru-function.sh "$HOME/.config/cachyos-dux-setup/paru-function.sh"
touch "$HOME/.bashrc"
line='source "$HOME/.config/cachyos-dux-setup/paru-function.sh"'
grep -Fxq "$line" "$HOME/.bashrc" || printf '\n%s\n' "$line" >> "$HOME/.bashrc"
install -Dm644 scripts/paru.fish "$HOME/.config/fish/functions/paru.fish"
if (( restore_wallpapers )); then
    copy_wallpapers "$wallpaper_source" "$HOME/Documents/Pozadine"
fi
if [[ -d "$ROOT/.private/extras" ]]; then
  read -r -p 'Vratiti dodatne privatne Dux UI postavke (iz lokalnog backupa)? [y/N] ' extra
  if [[ $extra == [yY] ]]; then
    if [[ -f $HOME/.local/state/dms/session.json ]]; then cp -a "$HOME/.local/state/dms/session.json" "$backup/session.json"; fi
    if (( restore_wallpapers )); then
      python3 scripts/restore-extras.py
    else
      python3 scripts/restore-extras.py --skip-wallpapers
    fi
  fi
fi
# Restore selected terminal configs automatically, even over stock files.
terminal_apps=()
for app in kitty fastfetch; do
    if [[ " ${selected_apps[*]} " == *" $app "* ]]; then terminal_apps+=("$app"); fi
done
if ((${#terminal_apps[@]})); then
    python3 scripts/terminal-configs.py restore --backup "$backup" --apps "${terminal_apps[@]}"
fi
set_login_bash
# No entire browser profiles, only two defaults in the installed browser policy.
if [[ " ${selected_apps[*]} " == *" zen-browser-bin "* ]] && pacman -Q zen-browser-bin >/dev/null 2>&1; then
 appini=$(pacman -Ql zen-browser-bin | awk '$2 ~ /\/application\.ini$/ && !found {print $2; found=1}')
 if [[ -n $appini ]]; then
  policy="$(dirname "$appini")/distribution/policies.json"
  if [[ -f $policy ]]; then sudo cp -a "$policy" "$backup/zen-policies.json"; fi
  python3 scripts/setup-zen.py "$policy" browser/preferences.json > "$stage/policies.json"
  sudo install -Dm644 "$stage/policies.json" "$policy"
 else echo 'Zen policy path not found; set two prefs manually (README).'; fi
fi
# GTK defaults, without copying CSS or profiles.
for v in 3 4; do mkdir -p "$HOME/.config/gtk-$v.0"; printf '[Settings]\ngtk-icon-theme-name=Adwaita\ngtk-application-prefer-dark-theme=1\n' > "$HOME/.config/gtk-$v.0/settings.ini"; done
gsettings set org.gnome.desktop.interface color-scheme prefer-dark || echo 'Set dark theme in Dux after login.'
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark || true
# Locale and timezone, without touching boot or partitions.
sudo sed -i -E 's/^#\s*(en_US.UTF-8 UTF-8)/\1/' /etc/locale.gen
sudo locale-gen
sudo localectl set-locale LANG=en_US.UTF-8
sudo timedatectl set-timezone Europe/Belgrade
sudo systemctl enable --now bluetooth.service tailscaled.service ananicy-cpp.service power-profiles-daemon.service
sudo systemctl enable NetworkManager.service
systemctl --user daemon-reload
systemctl --user enable wireplumber.service pipewire.socket pipewire-pulse.socket
# Bind Dux to the native Niri session, not to every desktop.
systemctl --user enable dms.service
# Disable only future Noctalia autostart; do not stop the active shell.
for unit in noctalia.service noctalia-shell.service; do
    if systemctl --user cat "$unit" >/dev/null 2>&1; then systemctl --user disable "$unit"; fi
done
sudo install -d /etc/systemd/logind.conf.d
lid=/etc/systemd/logind.conf.d/90-cachyos-dux-lid.conf
if [[ -f $lid ]]; then sudo cp -a "$lid" "$backup/logind-lid.conf"; fi
printf '[Login]\nHandleLidSwitch=suspend\nHandleLidSwitchExternalPower=suspend\nHandleLidSwitchDocked=ignore\n' | sudo tee "$lid" >/dev/null
# No changes to TLP/sshd/bootloader. Only explicitly listed Noctalia packages are removed.
echo 'Restoring third-party plugins from pinned revisions; review upstream code before enabling.'
read -r -p 'Vratiti tri Dux plugina? [y/N] ' plug
if [[ $plug == [yY] ]]; then dms plugins restore "$HOME/.config/dms/plugins.lock.json" || echo 'Plugin restore nije uspeo; ponovi posle prijave.'; fi
echo "Backup: $backup"
# Set up replacement login before removing the old shell and greeter.
read -r -p 'Prijaviti se sada na Tailscale? [Y/n] ' ts
if [[ $ts != [nN] ]]; then sudo tailscale up || echo "Tailscale prijavu mozes ponoviti kasnije: sudo tailscale up"; fi
# Schedule the switch only after the interactive installation is complete.
bash scripts/setup-greeter.sh
queue_dux_migration "$stage/.config/niri"
echo 'Gotovo. Niri i terminal nisu zaustavljeni.'
echo 'Pri sledecem restartu, pre prijave, aktivira se nova Niri konfiguracija i uklanja Noctalia.'
echo 'Restartuj: sudo reboot'
echo "Backup: $backup"

# CachyOS + Dux Setup v2

Personal post-install configuration for CachyOS (x86_64), Niri 26.04 and Dux 2.1.2. Uses existing signed Pacman repositories and user Flatpaks; no AUR or Noctalia. Does not modify Limine, disks, or delete existing applications. Newer compositor and Dux releases may change configuration schemas.

## Before reinstalling (on your current laptop)

1. Extract this project and run `bash sync-from-current.sh`. It only reads local files and writes an ignored `.private/` folder. It exports the wallpapers (supported image files, including subdirectories), selected session settings and Kitty/Fastfetch main files. It also prepares current configuration copies in `.private/review/` for manual review; these are NOT automatically installed or published. No browser profile or auth data is exported.
2. Back up `.private/` separately on your own drive. Do not use `git add -f .private`. Wallpapers may have personal metadata or redistribution restrictions; they remain private by default. Review any local extras before transfer. The actual wallpaper images were not supplied with this project.
3. `python3 scripts/privacy-check.py` checks the bundled public templates for a few sensitive patterns; not a guarantee. Review all changed files and `git diff --cached` before publishing. Never upload the original review text.

## On the new system

Install CachyOS with Niri if available (or boot to TTY). Log in as your regular user. Copy the repository and optionally the separately backed up `.private/` directory. Use `bash install.sh --plan` to see package names. Then run `bash install.sh` from a TTY while Niri/Dux are not running. It displays a numbered checklist of all 26 optional applications before asking for confirmation and making changes, installs signed packages and selected user Flatpaks, backs up existing user files, validates the new Niri configuration before replacing the two config trees, sets English/Belgrade, configures Zen and services, and offers plugin restore and interactive Tailscale login. Re-running replaces the Niri/Dux config again after backup; it is not a live merge. A fresh system is the intended use. If existing TLP conflicts with power-profiles-daemon, resolve it manually. If selected Steam is unavailable, enable the distribution's official multilib repository manually; do not disable package signing.

### Application selection

Run `bash install.sh` for the checklist. All applications start selected; enter one or more numbers (e.g. `4 9 12`) to toggle them, `none` to deselect all, `all` to select all, Enter or `done` to review the plan, and `q` to cancel. Confirm the final plan before any system changes. The 39 base system packages remain required; the optional app lists are read from `packages/apps.txt` and `packages/flatpak.txt`. No existing app is removed. If Zen, Kitty or Nautilus is deselected, its existing shortcut remains and will need the app to be installed separately. Zen policy setup runs only when Zen is selected; optional private extras may still restore Kitty/Fastfetch configuration if explicitly approved.

- `bash install.sh --select-plan`: interactive checklist and final plan, no installation; safe even on the running desktop.
- `bash install.sh --plan`: non-interactive full package plan, no changes.
- `bash install.sh --all-apps`: select all without showing the checklist, still requires confirmation.
- `bash install.sh --no-apps`: select no optional apps, still requires confirmation and installs the required system packages.


### Wallpaper selection

After choosing applications, the installer asks whether to restore **all wallpapers from `.private/Pozadine/`** (yes/no), before the final installation confirmation. The default is no. If no supported images are in the local backup, it reports that and skips the copy. `--select-plan` previews the same choice without writing files; `--plan` remains noninteractive. Choosing no also skips restoring the saved wallpaper path/fill mode from private session extras, without deleting existing wallpapers. Other selected session settings can still be restored.

For a complete backup including subdirectories, rerun `bash sync-from-current.sh` on your old system and recreate the private archive: `(umask 077; tar -czf ~/dux-private-backup.tar.gz .private)`. This uses image-only copying (JPG/JPEG/PNG/WebP/AVIF/BMP/GIF), preserves folders and does not overwrite existing backup images. If images were edited, make a fresh backup separately. Copy the archive to the new system and extract it in the cloned repository before running the installer: `tar -xzf /path/to/dux-private-backup.tar.gz`. The images are not on GitHub. Only extract your own trusted archive. Never commit `.private/` or the archive. This option copies the backed-up files, not a remote wallpaper collection. Existing destination images are not overwritten.

Real installs refuse to start while the current user has an active Niri/Dux session or display environment; preview modes remain safe.

The Dux Greeter is a separate component. At the end choose to configure it, or from TTY run `bash scripts/setup-greeter.sh`. Uses the `dux-greeter` repo package when available; otherwise follow the official prebuilt instructions shown by the script (no AUR). The official enable command may start greetd immediately, so use TTY, not a graphical terminal. After reboot check `dms-greeter status` and `dms doctor`. Auto-login is disabled intentionally. The old greeter compositor configuration is not copied; upstream creates it. If necessary use TTY to revert the display manager. Do not reboot if Niri validation or greeter setup fails.

## What is restored

- Active Niri main config and Dux fragments, including animations, Dux bar, dashboard, lock widgets, dynamic theme settings, AMOLED Black theme definition, plugin lockfile and settings; excludes inactive Noctalia `cfg/`, external monitor positions and old backups.
- Mod+W/S workspace up/down, Mod+A/D column left/right; Mod+M maximize, Mod+Shift+F fullscreen, Mod+B Zen, Mod+T Kitty, Mod+E focus or open Nautilus, Mod+Alt+N Night Mode, Mod+Alt+L lock. English + Serbian Cyrillic and Latin, Left Alt+Shift, Dux keyboard notification script. Battery-limit binds removed. Niri's disabled failure notifications are re-enabled.
- GTK dark mode, user DMS service, Bluetooth, PipeWire, Tailscale, power-profiles-daemon (no profile selection), Ananicy. SSH client only; no enabling sshd. Lid suspend on battery or AC, ignore on dock; DMS lock-before-suspend settings enabled. Verify by closing lid and checking the lock on wake before trusting it. No TLP or charging limit automation.
- Zen enterprise policy defaults `browser.backspace_action=0`, `browser.taskbarTabs.enabled=true`, merged into the browser's existing `distribution/policies.json` where detected. No profiles transferred. Check `about:policies` and `about:config`; the web-app button depends on Zen version and site support. Browser package updates may replace policies; rerun setup if necessary or manually set the preferences. A managed-browser notice is normal.
- `paru` (Bash function sourced in `.bashrc`) with no arguments runs Pacman full upgrade then both Flatpak scopes; with arguments uses `paru --repo`. `bash update.sh` works without the function. Other shells are not changed.
- Night Light shortcut is restored; actual night schedule, wallpaper, dark/light runtime state were not supplied. Optional local export tries known session keys; if missing, choose them once in Dux. No monitor-specific layout is copied. Current theme setting in the provided file is `dynamic`, not AMOLED Black active; the AMOLED theme definition is available but the dynamic palette depends on the wallpaper.
- Third-party plugins restored via exact revisions in `plugins.lock.json` if you approve. Review plugin source (plugins execute with your user permissions). Plugin code not bundled. KDE Connect pairing is not copied.

## After installation

1. Reboot, verify Dux/greeter and `niri validate`, `dms doctor`, `dms version`.
2. Test Win+E, Alt+Shift and Mod+M; test lock and suspend while physically present.
3. Select wallpaper and Night Light schedule if not restored. Greeter theme sync: `dms-greeter sync`.
4. Verify Zen with `about:config` and `about:policies`. Sign into apps yourself.
5. Open a new Bash terminal and run `type paru` to check update wrapper.

The installer deliberately does not perform a public GitHub push. The provided configuration was extracted from a text snapshot, not tested in a real CachyOS session. Bash/Python/JSON checks are possible offline; runtime compatibility, package availability and suspend must be tested locally.

Official docs: https://duxlabs.dev/docs/dms/installation · https://duxlabs.dev/docs/dms-greeter/installation · https://duxlabs.dev/docs/dms/plugins-overview · https://niri-wm.github.io/niri/Configuration%3A-Introduction.html

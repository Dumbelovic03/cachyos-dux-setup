#!/usr/bin/env python3
"""Local-only export/restore of selected terminal configuration files."""
from pathlib import Path
import argparse, os, shutil, tempfile, datetime

root = Path(__file__).resolve().parents[1]
home = Path.home()
extra = root / '.private/extras'
apps = ('kitty', 'fastfetch')
templates = root / 'config/terminal'
def restore_source(app):
    return extra/app if list(files(extra/app)) else templates/app
text_types = {'.conf', '.json', '.jsonc', '.theme', '.txt', '.toml', '.ini', '.yaml', '.yml', '.css', '.svg'}
image_types = {'.png', '.jpg', '.jpeg', '.webp', '.gif', '.bmp', '.ico', '.avif', '.webp', '.jpeg'}
excluded = {'cache', 'history', 'logs', 'sessions', 'ssh', 'secrets', 'tokens', 'keys', '__pycache__'}

def accepted(p):
    return (not any(x.startswith('.') or x.lower() in excluded for x in p.parts)
            and not any(w in p.name.lower() for w in ('password', 'secret', 'token', 'private_key', 'history', 'session', 'ssh'))
            and (p.suffix.lower() in text_types | image_types or not p.suffix))

def files(directory, *, export_links=False):
    if not directory.is_dir() or directory.is_symlink(): return
    for p in sorted(directory.rglob('*')):
        rel = p.relative_to(directory)
        if not p.is_file() or not accepted(rel) or any((directory / q).is_symlink() for q in rel.parents): continue
        if p.is_symlink():
            if not export_links or not p.resolve().is_relative_to(directory.resolve()):
                if export_links: print(f'Preskocen spoljasnji symlink: {p}')
                continue
        yield p, rel

def export():
    os.umask(0o077)
    extra.mkdir(parents=True, exist_ok=True)
    for app in apps:
        source = home / '.config' / app
        entries = list(files(source, export_links=True))
        if not entries:
            print(f'{app}: nema odgovarajucih fajlova; prethodni backup nije menjan.')
            continue
        with tempfile.TemporaryDirectory(dir=extra) as tmp:
            stage = Path(tmp) / app
            stage.mkdir()
            for p, rel in entries:
                dest = stage / rel; dest.parent.mkdir(parents=True, exist_ok=True)
                if p.suffix.lower() in text_types or not p.suffix:
                    try: dest.write_text(p.read_text(encoding='utf-8').replace(str(home), '@HOME@'), encoding='utf-8')
                    except UnicodeDecodeError: shutil.copyfile(p, dest)
                else: shutil.copyfile(p, dest)
            dest = extra / app
            if dest.is_symlink(): raise RuntimeError(f'Odbijen symlink: {dest}')
            if dest.exists(): shutil.rmtree(dest)
            stage.rename(dest)
        print(f'{app}: {len(entries)} fajlova izvezeno u privatni backup.')

def restore(backup, chosen):
    os.umask(0o077)
    for app in chosen:
        source = restore_source(app)
        entries = list(files(source))
        if not entries:
            print(f'UPOZORENJE: nema {app} konfiguracije; fabricka ostaje.')
            continue
        dest = home / '.config' / app
        if dest.is_symlink(): raise RuntimeError(f'Odbijen symlink: {dest}')
        if dest.exists():
            old = backup / '.config' / app
            if old.exists(): raise RuntimeError(f'Backup vec postoji: {old}')
            old.parent.mkdir(parents=True, exist_ok=True)
            shutil.copytree(dest, old, symlinks=True)
        for p, rel in entries:
            target = dest / rel
            if target.is_symlink() or any(q.is_symlink() for q in target.parents if q != home.parent):
                raise RuntimeError(f'Odbijen symlink: {target}')
            target.parent.mkdir(parents=True, exist_ok=True)
            if p.suffix.lower() in text_types or not p.suffix:
                try: target.write_text(p.read_text(encoding='utf-8').replace('@HOME@', str(home)), encoding='utf-8')
                except UnicodeDecodeError: shutil.copyfile(p, target)
            else: shutil.copyfile(p, target)
        # Prevent a stock config.jsonc from shadowing a restored config.json.
        if app == 'fastfetch' and (source/'config.json').is_file() and not (source/'config.jsonc').is_file():
            stock = dest/'config.jsonc'
            if stock.is_file(): stock.unlink()
        print(f'{app}: vraceno {len(entries)} fajlova; prethodna konfiguracija: {backup}')

parser=argparse.ArgumentParser()
parser.add_argument('action', choices=['export','restore','status'])
parser.add_argument('--backup', type=Path)
parser.add_argument('--apps', nargs='*', choices=apps, default=list(apps))
a=parser.parse_args()
if a.action=='export': export()
elif a.action=='status':
    for app in a.apps:
        print(f'{app}: {len(list(files(restore_source(app))))} dostupnih fajlova.')
else:
    backup=a.backup or home/'.local/state/cachyos-dux-setup'/('terminal-backup-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S')+'-'+str(os.getpid()))
    restore(backup, a.apps)

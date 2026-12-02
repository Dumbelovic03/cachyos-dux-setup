#!/usr/bin/env python3
from pathlib import Path
import json, shutil
root=Path(__file__).resolve().parents[1]; home=Path.home(); private=root/'.private'
for folder in ('niri','dms','bin'):
 for template in (root/'config'/folder).rglob('*'):
  if not template.is_file(): continue
  rel=template.relative_to(root/'config'/folder)
  source=home/('.local/bin' if folder=='bin' else '.config/'+folder)/rel
  if not source.is_file() or source.is_symlink(): continue
  dest=private/'review'/folder/rel; dest.parent.mkdir(parents=True,exist_ok=True)
  # This is a PRIVATE review copy, not a sanitized public configuration.
  dest.write_text(source.read_text().replace(str(home),'@HOME@'))
# Session runtime is excluded except known UI preferences. No full session or history.
session=home/'.local/state/dms/session.json'
if session.is_file():
 data=json.loads(session.read_text()); keys={'nightModeEnabled','nightModeAutoEnabled','nightModeTemperature','nightModeTargetTemp','nightModeStartTime','nightModeEndTime','isLightMode','wallpaperPath','wallpaperFillMode'}
 selected={k:v for k,v in data.items() if k in keys and isinstance(v,(str,int,float,bool))}
 (private/'extras/session.json').write_text(json.dumps(selected,ensure_ascii=False,indent=2).replace(str(home),'@HOME@')+'\n')
# Only main text configs, not arbitrary include files, SSH or application data.
for name in ('kitty/kitty.conf','fastfetch/config.jsonc','fastfetch/config.json'):
 src=home/'.config'/name
 if src.is_file() and not src.is_symlink():
  dst=private/'extras'/name; dst.parent.mkdir(parents=True,exist_ok=True); shutil.copyfile(src,dst)

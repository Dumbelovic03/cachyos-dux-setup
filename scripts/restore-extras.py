#!/usr/bin/env python3
from pathlib import Path
import argparse,json,shutil
parser=argparse.ArgumentParser()
parser.add_argument("--skip-wallpapers",action="store_true")
args=parser.parse_args()
root=Path(__file__).resolve().parents[1]; home=Path.home(); extras=root/'.private/extras'
for name in ('kitty/kitty.conf','fastfetch/config.jsonc','fastfetch/config.json'):
 src=extras/name
 if src.is_file():
  dst=home/'.config'/name
  if dst.exists(): print(f'Preskacem postojeci {name}'); continue
  dst.parent.mkdir(parents=True,exist_ok=True); shutil.copyfile(src,dst)
src=extras/'session.json'; dst=home/'.local/state/dms/session.json'
if src.is_file():
 data=json.loads(dst.read_text()) if dst.is_file() else {}
 for k,v in json.loads(src.read_text()).items():
  if k not in {'nightModeEnabled','nightModeAutoEnabled','nightModeTemperature','nightModeTargetTemp','nightModeStartTime','nightModeEndTime','isLightMode','wallpaperPath','wallpaperFillMode'}:continue
  if args.skip_wallpapers and k in {"wallpaperPath","wallpaperFillMode"}:continue
  if isinstance(v,str):v=v.replace('@HOME@',str(home))
  if k=='wallpaperPath' and (not isinstance(v,str) or not Path(v).is_file()):continue
  data[k]=v
 dst.parent.mkdir(parents=True,exist_ok=True); dst.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')

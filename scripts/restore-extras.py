#!/usr/bin/env python3
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]; home=Path.home()
src=root/'.private/extras/session.json'; dst=home/'.local/state/dms/session.json'
if src.is_file():
    data=json.loads(dst.read_text()) if dst.is_file() else {}
    keys={'nightModeEnabled','nightModeAutoEnabled','nightModeTemperature','nightModeTargetTemp','nightModeStartTime','nightModeEndTime','isLightMode'}
    for k,v in json.loads(src.read_text()).items():
        if k in keys and isinstance(v,(str,int,float,bool)): data[k]=v
    dst.parent.mkdir(parents=True,exist_ok=True); dst.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')

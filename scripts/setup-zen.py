#!/usr/bin/env python3
import json, pathlib, sys
p=pathlib.Path(sys.argv[1]); prefs=json.loads(pathlib.Path(sys.argv[2]).read_text())
data=json.loads(p.read_text()) if p.exists() else {}
pol=data.setdefault('policies',{}).setdefault('Preferences',{})
pol.update(prefs)
print(json.dumps(data,indent=2))

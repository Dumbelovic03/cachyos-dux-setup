#!/usr/bin/env python3
import sys, pathlib, json, shutil, os
root=pathlib.Path(__file__).resolve().parents[1]
home=pathlib.Path.home()
source=root/'config'
target=pathlib.Path(sys.argv[1])
for part in ('niri','dms','bin'):
 for f in (source/part).rglob('*'):
  if not f.is_file(): continue
  rel=f.relative_to(source/part)
  dest=target/('.local/bin' if part=='bin' else '.config/'+part)/rel
  dest.parent.mkdir(parents=True,exist_ok=True)
  text=f.read_text()
  if f.suffix=='.json':
   def replace(x):
    if isinstance(x,str):return x.replace('@HOME@',str(home))
    if isinstance(x,dict):return {k:replace(v) for k,v in x.items()}
    if isinstance(x,list):return [replace(v) for v in x]
    return x
   text=json.dumps(replace(json.loads(text)),ensure_ascii=False,indent=2)+'\n'
  else: text=text.replace('@HOME@',str(home).replace('\\','\\\\').replace('"','\\"'))
  dest.write_text(text)
  if part=='bin':dest.chmod(0o755)

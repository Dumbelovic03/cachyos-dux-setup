#!/usr/bin/env python3
from pathlib import Path
import re,sys
root=Path(__file__).resolve().parents[1]
patterns=[r'/home/(?!@HOME@)[a-zA-Z0-9_.-]+/',r'-----BEGIN [A-Z ]*PRIVATE KEY-----',r'(?i)(?:api[_-]?key|remote[_-]?token|access[_-]?token|password|secret)\s*[=:]\s*["\']?[A-Za-z0-9_-]{8,}',r'\b(?:192\.168\.\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|100\.(?:6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.\d{1,3}\.\d{1,3})\b',r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b']
errors=[]
for f in (root/'config').rglob('*'):
 if f.is_symlink(): errors.append(f'{f.relative_to(root)}: symlink');continue
 if not f.is_file():continue
 for i,line in enumerate(f.read_text().splitlines(),1):
  if any(re.search(p,line) for p in patterns):errors.append(f'{f.relative_to(root)}:{i}')
if errors: print('Manual privacy review required:\n'+'\n'.join(errors));sys.exit(1)
print('No matches in public config for basic privacy patterns; manual review still required.')

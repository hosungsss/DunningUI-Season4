from pathlib import Path
from zipfile import ZipFile
import compact,maintain,hashlib
p=Path('dist/DunningUI_Season4_4.5.2.zip')
packed=maintain.packed()
compact.shrink=lambda data:data
reference=maintain.packed()
with ZipFile(p) as z:
 assert not z.testzip() and set(z.namelist())=={k.as_posix() for k in packed}
 for k,v in packed.items():
  assert z.read(k.as_posix())==v
  if k.suffix=='.lua':
   def inspect(v):
    metadata=compact.metadata(compact.compile_src(v))
    assert metadata
    return metadata[0]
   assert inspect(v)==inspect(reference[k]),k
   print('PASS',k)
  if k.suffix=='.toc':assert b'## Version: 4.5.2' in v
print('PASS',len(packed),hashlib.sha256(p.read_bytes()).hexdigest())

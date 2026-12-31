import tempfile,json,os,runpy,sys,contextlib,io,hashlib,zipfile
from pathlib import Path
import watch37 as w
from publish37 import publish
def checks():
 for name in w.channels:
  a=json.loads((w.R/(name+'.json')).read_text())
  assert len(a['calls'])>100 and not w.changes(a,a)['changes']
 assert json.loads((w.R/'dependencies.json').read_text())=={k:dict(paths=v,owner=w.owners[k]) for k,v in w.registry.items()}
 with tempfile.TemporaryDirectory() as tmp:
  before=Path.cwd()
  try:
   os.chdir(tmp)
   root=Path('src'); docs=root/w.directory;docs.mkdir(parents=True)
   version=root/'version.txt';version.write_text('12.1.7.71586')
   for f in w.baseline:
    (docs/f).write_text('Namespace = "C_'+f.split('Documentation')[0]+'"\n\t\t{\n\t\t\tName = "GetCVarInfo",\n\t\t\tType = "Function",\n\t\t},\n')
   Path('registry').mkdir();Path('reports').mkdir()
   w.save(w.R/'live.json',w.scan(root))
   assert not w.propose(root,'live')
   version.write_text('13.0.0.90000')
   p=docs/'CVarDocumentation.lua';p.write_text(p.read_text().replace('GetCVarInfo','NewName'))
   toc=Path('DunningMinimalT1/example.toc');toc.parent.mkdir();toc.write_text('## Interface: 120107, 120200\n')
   report=w.propose(root,'live')
   delta=report['changes']['C_CVar.GetCVarInfo']
   assert delta['modules']==['Game'] and delta['candidates']==['C_CVar.NewName']
   assert report['patch'][0]['after'].endswith('130000') and not report['allowWrites']
   assert not w.propose(root,'live')
   w.save(Path('reports/live.json'),report)
   calls=[]
   def fake(*args):
    calls.append(args)
    return 'registry/live.json' if args[:2]==('git','diff') else ''
   publish('live','main',fake)
   assert calls[-1][:3]==('gh','pr','create') and '--draft' in calls[-1]
   assert sum(c[:2]==('git','push') for c in calls)==1
   assert publish('live','main',lambda *args:'existing')=='pending review'
   assert publish('live','main',lambda *args:'')=='unchanged'
   assert publish('beta','main',fake)=='unchanged'
   aux=docs/'ExtraDocumentation.lua'
   aux.write_text('extra')
   assert w.propose(root,'live')['files']==[aux.name]
   aux.unlink()
   assert w.propose(root,'live')['files']==[aux.name]
   p.unlink()
   assert w.propose(root,'live')['changes']['C_CVar.NewName']['status']=='removed'
   p.write_text('broken')
   try:w.propose(root,'live')
   except ValueError:pass
   else:raise AssertionError('accepted invalid input')
  finally:os.chdir(before)
 print('PASS snapshots, ownership, simulated new build, rename, proposal, draft PR, deduplication and parse error')
if __name__=='__main__':
 if "--memory-only" not in sys.argv:checks()
 if "--api-only" in sys.argv:sys.exit(0)
 f=Path('out/DunningUI_Season4_4.4.2.zip')
 with zipfile.ZipFile(f) as z:
  for name in z.namelist():
   if name.endswith('.toc'):assert b'## Interface: 120107, 120200' in z.read(name)
 sys.argv=['bench36.py',str(f)]
 with contextlib.redirect_stdout(io.StringIO()) as sink:runpy.run_path('bench36.py')
 print(sink.getvalue())
 rows=[list(map(float,r.split()[1:])) for r in sink.getvalue().splitlines()[1:]]
 assert len(rows)==3
 for r in rows:
  assert r[0]<=160 and r[7]<=450 and r[8]<=550 and r[9]<=.5 and r[10]==8,r
  if r[0]>145 or r[7]>430:print('::warning::145/430 KiB stretch targets missed')
  if r[7]>400:print('::warning::400 KiB advisory target exceeded')

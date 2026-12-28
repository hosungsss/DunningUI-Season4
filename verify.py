from pathlib import Path
import maintain, zipfile, hashlib, tempfile,os,runpy,traceback,contextlib,io
from lupa.lua51 import LuaRuntime
root=Path.cwd()
p=Path('out/DunningUI_Season4_4.1.0.zip')
p.parent.mkdir(exist_ok=True)
maintain.buildzip(p)
with zipfile.ZipFile(p) as z:
 assert not z.testzip() and len(z.namelist())==len(set(z.namelist()))==19
 folders={f.split('/')[0] for f in z.namelist()}
 assert len(folders)==8
 for folder in folders:
  toc=z.read(folder+'/'+folder+'.toc').decode()
  assert '아즈샤라 호드 더닝' in toc and 'Icon.tga' in toc and '## Version: 4.1.0' in toc
  lua,=[line for line in toc.splitlines() if line.endswith('.lua')]
  LuaRuntime().compile(z.read(folder+'/'+lua))
 print(p.stat().st_size,hashlib.sha256(p.read_bytes()).hexdigest(),flush=True)
 fail=[]
 with tempfile.TemporaryDirectory() as d:
  z.extractall(d)
  for f in root.glob('*.py'):Path(d,f.name).write_bytes(f.read_bytes())
  os.chdir(d)
  try:
   for test in ['test410','test404','test403','test402','test401','locale_test','profile_test','launcher_test','testT1','test_alpha1','audit','game_test']+['test'+str(i) for i in range(24,34)]+['studio_test','test36','test37','test38','test39','test40','test41']:
    try:
     with contextlib.redirect_stdout(io.StringIO()) as s:runpy.run_path(test+'.py')
     if test=='audit':assert 'Failures: 0' in s.getvalue()
     print(test,'PASS',flush=True)
    except BaseException:
     fail.append(test);print(test,traceback.format_exc()[-480:],flush=True)
  finally:os.chdir(root)
 assert not fail,fail



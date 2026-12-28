# Isolated, short checks. No subprocesses, sockets or development tools.
import sys,sysconfig,os,tempfile,zipfile,runpy,hashlib
from pathlib import Path
root=Path.cwd()
sys.path[:0]=[str(root),sysconfig.get_path('platlib')]
for mod in ('socket','_socket','subprocess','debugpy','telemetry'):
 sys.modules[mod]=None
def guard(event,args):
 if event.startswith(('socket.','subprocess.','os.system','os.startfile','os.spawn','ctypes.dlopen')):raise PermissionError(event)
sys.addaudithook(guard)
import maintain
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
files=list(Path('.').glob('Dunning*/*.lua'))
for p in files:lua.compile(p.read_bytes())
print('Lua sources',len(files))
p=Path('out')/maintain.package
p.parent.mkdir(exist_ok=True)
maintain.buildzip(p)
print(hashlib.sha256(p.read_bytes()).hexdigest())
with tempfile.TemporaryDirectory(dir=root) as d:
 with zipfile.ZipFile(p) as z:
  assert not z.testzip() and len(z.namelist())==19
  for f in z.namelist():
   if f.endswith('.lua'):lua.compile(z.read(f))
   if f.endswith('.toc'):assert b'## Version: 4.1.0' in z.read(f)
  z.extractall(d)
 for f in root.glob('*.py'):Path(d,f.name).write_bytes(f.read_bytes())
 os.chdir(d)
 try:
  for f in ['test410','test37','audit','test403','test402','test401','test36','locale_test','test404','test410ui']:
   runpy.run_path(f+'.py')
   print(f,'PASS',flush=True)
 finally:os.chdir(root)

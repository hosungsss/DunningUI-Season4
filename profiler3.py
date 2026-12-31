"""Memory Profiler 3.0. Static Lua 5.1 compiler inventory and live mock object graph, offline only."""
from pathlib import Path
import compact,sys,zipfile,tempfile,os
def walk(node):
 yield node
 for child in node[3]:yield from walk(child)
def scan(source):
 nodes=list(walk(compact.metadata(compact.compile_src(source))[0]))
 return len(nodes),sum(len(n[1])//4 for n in nodes),sum(len(n[2]) for n in nodes),sum(len(n[5]) for n in nodes)
graph="""
function inventory()
 local seen,counts={[_G]=true,[UIParent]=true},{0,0,0,0,0}
 local function visit(x)
  local t=type(x)
  if t~="table" and t~="function" or seen[x] then return end
  seen[x]=true
  if t=="table" then
   counts[1]=counts[1]+1
   for k,v in next,x do counts[2]=counts[2]+1;visit(k);visit(v) end
   visit(getmetatable(x))
  else
   local info=debug.getinfo(x,"Su")
   if info.what=="C" then return end
   counts[3]=counts[3]+1
   counts[4]=counts[4]+info.nups
   for i=1,info.nups do local _,v=debug.getupvalue(x,i);visit(v) end
  end
 end
 visit(ns);counts[5]=#items
 return unpack(counts)
end
"""
def profile(file):
 print(file.name,'source,prototypes,instructions,constants,local_ranges')
 with zipfile.ZipFile(file) as z,tempfile.TemporaryDirectory() as folder:
  for name in sorted(z.namelist()):
   if name.endswith('.lua'):print(name,*scan(z.read(name)))
  z.extractall(folder)
  root=Path.cwd()
  for p in root.glob('*.py'):Path(folder,p.name).write_bytes(p.read_bytes())
  try:
   os.chdir(folder)
   env={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],env)
   l=env['boot'](env['base']);l.execute(graph)
   print('phase tables entries closures upvalue_slots mock_UI')
   for k in 'core shared options game studio utility bags diagnostics screens'.split():
    if k=='screens':l.execute("cmd('');cmd('profiles');cmd('studio');cmd('game');cmd('diag');cmd('export');ns.closeExport()")
    elif k!='core':l.execute("assert(ns.options('"+k+"'))")
    print(k,*l.eval("inventory()"))
  finally:os.chdir(root)
if __name__=='__main__':
 for f in sys.argv[1:]:profile(Path(f).resolve())

from pathlib import Path
import os,sys,tempfile,zipfile,statistics,time
root=Path.cwd()
def check(file):
 with tempfile.TemporaryDirectory() as temp:
  with zipfile.ZipFile(file) as z:z.extractall(temp)
  for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
  os.chdir(temp)
  try:
   ns={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],ns)
   def boot(extra):return ns['boot'](ns['base']+extra)

   vm=boot('''
ram=20
function GetAddOnMemoryUsage() return ram end
function UpdateAddOnMemoryUsage() end
''')
   vm.execute('''
cmd('bench');assert(ns.bench.peak==160 and ns.bench.full==160)
ram=30;cmd('bench');assert(ns.bench.peak==240)
ram=10;cmd('bench');assert(ns.bench.peak==240 and ns.summary():find('240.00 KB',1,true))
ram=0/0;cmd('bench');assert(ns.bench.peak==240)
cmd('bench reset');assert(not ns.bench)
local a=ns.api
local old=GetFramerate
GetFramerate=nil;assert(a.capability("hud")=="MISSING")
GetFramerate=old;assert(a.capability("hud")=="READY")
local guard=issecretvalue
issecretvalue=nil;assert(not a.bootstrap() and a.combat())
issecretvalue=guard;assert(a.bootstrap())
cmd("lang")
local seen={}
for _,b in ipairs(items) do if b.lang and b.lang~="auto" and b.shown then
 assert(b.text and not b.text:find("[^ -~]"),b.text);seen[b.lang]=true
end end
local n=0;for k in pairs(seen) do n=n+1 end;assert(n==12,n)
''')
   print("PASS peak invalid reset API guard restore ASCII language buttons")
  finally:os.chdir(root)
for name in sys.argv[1:]:check(Path(name).resolve())

from pathlib import Path
import os,sys,tempfile,zipfile,statistics,time
root=Path.cwd()
def check(file):
 with tempfile.TemporaryDirectory() as temp:
  with zipfile.ZipFile(file) as z:z.extractall(temp)
  for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
  os.chdir(temp)
  try:
   ns={}
   exec(Path('test_alpha1.py').read_text('utf8').split("for locale in")[0],ns)
   vm=ns['boot']("locale='enUS'")
   vm.execute("""
cmd('');local panel=DunningMinimalT1Menu
local finder;for _,b in ipairs(items) do if b.OnTextChanged then finder=b end end;assert(finder)
local input="";finder.GetText=function() return input end
local old=ns.loadButton;full=0;ns.loadButton=function(...) full=full+1;return old(...) end
writes=0;for _,o in ipairs(items) do local f=o.SetText;if f then o.SetText=function(self,...) writes=writes+1;return f(self,...) end end end
function typeIn(v) input=v;finder:OnTextChanged(true) end
local words={'r','re','rep','repa','repai','repair'}
function burst() for _,v in ipairs(words) do typeIn(v) end;if panel.OnUpdate then panel:OnUpdate(.11) end end
function findKey(k) for _,b in ipairs(items) do if b.duKey==k and b.shown then return b end end end
burst();assert(not panel.OnUpdate and findKey('repair'));full1=full;writes1=writes
function clear() typeIn('') end;clear()
function tab(i) findKey('tab'..i):OnClick() end
for i=1,50 do burst();clear() end
collectgarbage('collect');collectgarbage('stop');local m=collectgarbage('count');for i=1,100 do burst();clear() end;kb=collectgarbage('count')-m;collectgarbage('restart')
""")
   g=vm.globals()
   print(file,g.full1,g.writes1,g.kb)
   for f,args in [(g.burst,[(),()]),(g.tab,[(2,),(3,)])]:
    t=[]
    for i in range(600):
     st=time.perf_counter_ns();f(*args[i%2]);t.append((time.perf_counter_ns()-st)/1e6)
     if not args[0]:g.clear()
    print("p95 ms",sorted(t[100:])[474])
   if '4.5.2' in file:
    assert g.full1==1
    vm.execute("""tab(1);typeIn('r');typeIn('re');local p=DunningMinimalT1Menu;assert(p.OnUpdate);p:OnUpdate(.05);assert(p.OnUpdate);tab(3);assert(not p.OnUpdate);typeIn('r');typeIn('re');cmd('profiles');assert(not p.OnUpdate)""")
  finally:os.chdir(root)
for f in sys.argv[1:]:check(f)

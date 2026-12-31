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
   vm=boot("""
local old=CreateFrame
textures=0
function CreateFrame(kind,...)
 local o=old(kind,...)
 function o:SetTextColor(...) end
 function o:SetWidth(...) end
 function o:CreateTexture(...) textures=textures+1;return CreateFrame() end
 if kind=="Button" then function o:SetFontString(f) self.region=f end end
 return o
end
""")
   vm.execute("""
cmd('');assert(ns.host and ns.host.shown)
n=0
for _,b in ipairs(items) do
 if b.duFace and b.shown then
  n=n+1
  if b.OnEnter then b:OnEnter();b:OnLeave() end
 end
end
assert(n>20)
cmd('game');rows=0
for _,b in ipairs(items) do if b.duTip then b:OnEnter();b:OnLeave();rows=rows+1 end end
assert(rows==7)
cmd('diag');assert(not ns.ui.showTip)
""")
   print(file.name,'UI buttons, hover rows, textures through diagnostics',vm.eval('n,rows,textures'),flush=True)
   vm=boot("""
local old=CreateFrame
function CreateFrame(...) last=old(...);return last end
function kb() collectgarbage('collect');collectgarbage('collect');return collectgarbage('count') end
""")
   vm.execute("""
cmd('combat');f=last;cmd('combat off');before=kb();cmd('combat');armed=kb()-before
combat=true;fire('PLAYER_REGEN_DISABLED')
function run(n) for i=1,n do f:OnUpdate(.016) end end
function ticks(n) for i=1,n do tick() end end
function varying(n) for i=1,n do fps=40+i%50;ms=30+i%150;tick() end end
run(100);ticks(100);assert(timers==1)
""")
   def perf(fn,n):
    run=vm.globals()[fn];samples=[]
    for _ in range(9):
     t=time.perf_counter_ns();run(n);samples.append((time.perf_counter_ns()-t)/n)
    return round(statistics.median(samples),1)
   print('probe KiB',round(vm.eval('armed'),3),'sample ns',perf('run',900),'hud tick ns',perf('ticks',1000),'varying ns',perf('varying',1000))
   vm.execute("""assert(timers==1);combat=false;fire("PLAYER_REGEN_ENABLED");assert(ns.lastCombat:find("frames=8200") and ns.lastCombat:find("p50=16") and ns.lastCombat:find("16/16") and not f.OnUpdate)
cmd('combat');combat=true;fire("PLAYER_REGEN_DISABLED")
for i=1,251 do f:OnUpdate((i-.5)/1000) end
combat=false;fire('PLAYER_REGEN_ENABLED');assert(ns.lastCombat:find('p50=126') and ns.lastCombat:find('239/249'),ns.lastCombat)
""")
   print('histogram and timer PASS')
  finally:os.chdir(root)
for name in sys.argv[1:]:check(Path(name).resolve())

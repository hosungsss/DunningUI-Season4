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
   vm.execute("""
combat=false;fire('PLAYER_REGEN_ENABLED')
function cycle()
 cmd('combat');combat=true;fire('PLAYER_REGEN_DISABLED')
 for i=1,600 do
  f:OnUpdate(i%60==0 and .12 or .016)
  if i%30==0 then fps=50+i%43;tick() end
 end
 combat=false;fire('PLAYER_REGEN_ENABLED')
 assert(not ns.probe and not f.OnUpdate and ns.lastCombat:find("frames=600") and ns.lastCombat:find(">100ms=10"),ns.lastCombat)
end
for i=1,5 do cycle() end
local start=kb()
for i=1,100 do cycle() end
delta=kb()-start
""")
   print(file.name,"100 mock combats / 60000 frames / 1000 slow frames PASS, retained KiB",vm.eval('delta'))
  finally:os.chdir(root)
for name in sys.argv[1:]:check(Path(name).resolve())

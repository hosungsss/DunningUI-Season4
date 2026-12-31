from pathlib import Path
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
l=boot(base+'''
local clock=0;function debugprofilestop() clock=clock+1;return clock end
local old=CreateFrame
function CreateFrame(...) last=old(...);return last end
function C_CVar.GetCVar(k) if k=="scriptProfile" then return profile end end
function UpdateAddOnCPUUsage() end
function GetAddOnCPUUsage() return cost end
''')
l.execute('''
assert(ns.loginMs==1);cmd("github");assert(exportBox.selected=="https://github.com/hosungsss/DunningUI-Season4")
cmd("combat");local f=last
assert(ns.probe and not f.OnUpdate)
local function begin()
 combat=true;fire("PLAYER_REGEN_DISABLED");assert(f.OnUpdate)
end
local function finish()
 combat=false;fire("PLAYER_REGEN_ENABLED");assert(not f.OnUpdate and not ns.probe)
end
profile="1";cost=10;begin()
for i=1,100 do f:OnUpdate(i<=95 and .01 or .06) end
tick();cost=11;finish()
local r=ns.lastCombat
assert(r:find("10/60 ms") and r:find(">50ms=5") and not r:find("N/A"),r)
cmd("combat report");assert(exportBox.selected==r)
cmd("combat");begin();cmd("combat off");finish()
profile=nil;cmd("combat");begin();f:OnUpdate(.01);finish();assert(ns.lastCombat:find("N/A"))
cmd("combat");begin();f:OnUpdate("secret");finish()
cmd("combat");begin();for i=1,1800 do f:OnUpdate(1) end;assert(not f.OnUpdate);finish()
assert(ns.lastCombat:find("limit"))
local function loop(n)
 for i=1,n do
  cmd("combat");begin()
  for j=1,100 do f:OnUpdate(.016) end
  finish()
 end
 for i=1,n*30 do tick() end
 collectgarbage("collect");collectgarbage("collect")
 return collectgarbage("count")
end
loop(50);local n=#items;local start=loop(50);local delta=loop(960)-start
assert(n==#items and timers==1 and delta<=.5,delta)
result=delta
''')
print("PASS 960 encounters, 28800 ticks, retained KiB",l.globals().result)

import re
src=Path("DunningMinimalT1_Studio/Studio.lua").read_text("utf8")
folder=Path("DunningMinimalT1_Shared")
pool="".join(f.read_text("utf8") for f in folder.glob("*.lua"))
assert re.search(r"\w+:SetSize\(636,303\)",pool) and "U.mount(f,true)" in src and "(-14,-41," in src and "y>=37 and 32" in src
boxes=[(14,4,420,28),(14,38,608,23)]+[(12+106*i,69,103,29) for i in range(3)]
for x,y,w in re.findall(r"^(\d+),(\d+),(\d+),",src,re.M):
 x,y,w=map(int,(x,y,w))
 boxes.append((x,y+(32 if y>=37 else 0),w,29))
assert len(boxes)>=27
for i,(x,y,w,h) in enumerate(boxes):
 assert 0<=x<x+w<=636 and 0<=y<y+h<=250
 for a,b,c,d in boxes[:i]:
  assert x+w<=a or a+c<=x or y+h<=b or b+d<=y
print("PASS Studio nominal bounds",len(boxes))

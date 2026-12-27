from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
local m=stats.SetText;stats.SetText=error;fps=52;tick();assert(ns.coreState('Display')=='RETRY')
stats.SetText=m;combat=true;pop(3);assert(ns.coreState('Display')=='COMBAT')
combat=false;fire('PLAYER_REGEN_ENABLED')
assert(ns.coreState('Display')=='VERIFY' and DunningMinimalT1History.RECOVERED==0)
tick();tick();fps='secret';tick();assert(DunningMinimalT1History.RECOVERED==0)
fps=67;tick();tick();assert(ns.coreState('Display')=='VERIFY')
tick();assert(not ns.coreState('Display') and DunningMinimalT1History.RECOVERED==1)
tick();assert(ns.snapshot() and timers==1)
""")
test("""
Minimap=CreateFrame()
function Minimap:CreateFontString() mini=CreateFrame();return mini end
C_Map={GetBestMapForUnit=function()return 1 end,GetPlayerMapPosition=function()return {GetXY=function()return .2,.2 end}end}
cmd('coords')
local show=mini.Show;mini.Show=error;tick();mini.Show=show;pop(3)
assert(ns.coreState("Coordinates")=="VERIFY")
tick();tick();local old=C_Map.GetPlayerMapPosition;C_Map.GetPlayerMapPosition=nil;tick()
C_Map.GetPlayerMapPosition=old;tick();tick();assert(DunningMinimalT1History.RECOVERED==0)
tick();assert(DunningMinimalT1History.RECOVERED==1 and not ns.coreState('Coordinates'))
""")
test("""
for i=1,50 do
 cmd('game');assert(#ns.game.list==45 and #ns.game.profiles==8)
 press('Beginner');ns.game.close()
 assert(not rawget(ns.game,'list') and not rawget(ns.game,'by') and not next(ns.game.draft) and writes==0)
end
cmd('game');press('Beginner');press('Apply (4)');press('Confirm (4)');assert(writes==4)
ns.game.close();cmd('game');press('Review restore');press('Apply (4)');press('Confirm (4)');assert(writes==8)
""")
test("""
cmd('');local n=#items
for i=1,50 do
 for _,k in ipairs({'All','Display','Utilities'}) do press(k) end
 cmd('advanced')
end
assert(#items==n)
cmd('diag');for i=1,45 do mem=i*5;tick() end
local found=false
for _,v in ipairs(items) do if v.text and v.text:find('+|rCo',1,true) then found=true end end
assert(found and ns.memoryAlert);ns.closeDashboard();assert(not ns.memoryAlert)
""","function GetAddOnMemoryUsage(k) return k=='DunningMinimalT1' and (mem or 0) or 1 end;function UpdateAddOnMemoryUsage()end")
print("PASS Alpha 3.3 TEST 1 interrupted three-sample verification HUD/map, combat queue, catalog retirement and restoration, widget reuse, per-module growth marker")


test("""
cmd("game")
local n=#items
local count=0
for _,o in ipairs(items) do
 if o.duTip and o.shown then
  assert(o.OnEnter)
  o:OnEnter()
  count=count+1
  local found=0
  for _,b in ipairs(items) do if b.shown and (b.text=="+" or b.text=="-") then
   assert(b.point[5]==o.point[3] and b.point[2]==DunningGamePanel1)
   found=found+1
  end end
  assert(found==2)
 end
end
assert(count==7 and n==#items and writes==0)
cmd("diag");assert(not ns.host or ns.host==DunningMinimalT1Health)
cmd("game");assert(#items>=n and #ns.game.list==45)
""")
print("PASS seven focus rows share one adjustment pair without writes")

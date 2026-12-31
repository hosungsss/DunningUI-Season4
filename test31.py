from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
local setter=stats.SetText;stats.SetText=error;fps=30;tick();stats.SetText=setter;pop(3)
fps="secret";tick();tick();tick();assert(ns.coreState("Display")=="RETRY" and #calls==1)
fps=70;pop(9);for i=1,20 do tick() end;assert(DunningMinimalT1History.RECOVERED==1 and timers==1)
""")
test("""combat=true;fire('PLAYER_REGEN_DISABLED');for i=1,100 do cmd('restart');cmd('retry') end; combat=false;fire('PLAYER_REGEN_ENABLED');assert(DunningMinimalT1History.RESTART==1 and timers==1)""")
test("""cmd('game')
for i=1,4 do
 for j=1,2 do press(ns.game.profiles[2*i-2+j].label) end
 press(i.." / 4   >")
end
press("Beginner");assert(writes==0)""")
print("PASS unstable verification, combined combat queue, 8 preset previews and wrap")
test("""
for i=1,5 do tick() end
cmd('right');for i=1,5 do tick() end
assert(DunningMinimalT1DB.right and DunningMinimalT1History.older)
DunningMinimalT1History.good.right='broken';cmd('restore');assert(not DunningMinimalT1DB.right)
""")
test("""
cmd('studio')
local count=0
for _,b in ipairs(items) do
 if b.duDual then
  assert(b.duRight and b.OnClick)
  b:OnClick("LeftButton");b:OnClick("RightButton");count=count+1
 end
end
assert(count==2);ns.edit('cancel');cmd('game')
for _,b in ipairs(items) do assert(not b.duDual and not b.duRight) end
""","""
local prev=CreateFrame
function CreateFrame(...)
 local o=prev(...)
 function o:RegisterForClicks(l,r) assert(l=='LeftButtonUp');self.duRight=r end
 return o
end
""")
print("PASS older fallback and Studio click-mode reset")

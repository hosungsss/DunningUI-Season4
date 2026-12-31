from pathlib import Path
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
l=boot(base+'''
local old=CreateFrame
function CreateFrame(...) last=old(...);return last end
''')
l.execute('''
cmd("combat");local f=last
combat=true;fire("PLAYER_REGEN_DISABLED")
for _,dt in ipairs({.016,.034,.051,.101}) do f:OnUpdate(dt) end
fps=21;tick();tick();assert(ns.autoStatus()=="LIGHT")
fps=79;tick();tick();tick();assert(ns.autoStatus()=="AUTO")
combat=false;fire("PLAYER_REGEN_ENABLED")
local r=ns.lastCombat
assert(r:find("p50=34") and r:find(">33ms=3") and r:find(">100ms=1"),r)
cmd("combat");combat=true;fire("PLAYER_REGEN_DISABLED");fire("PLAYER_LOGOUT")
assert(not f.OnUpdate and not ns.probe)
''')
l=boot(base+'''
local old=CreateFrame
function CreateFrame(...) last=old(...);return last end
''')
l.execute('''
cmd("coords")
cmd("combat");local f=last
combat=true;fire("PLAYER_REGEN_DISABLED");other="TomTom"
for i=1,500 do fire("ADDON_LOADED",other) end
combat=false;fire("PLAYER_REGEN_ENABLED")
assert(ns.coreState("Coordinates")=="YIELD")
other=nil;fire("PLAYER_REGEN_ENABLED");assert(ns.coreState("Coordinates")~="YIELD")
cmd("coords")
function heap() collectgarbage("collect");collectgarbage("collect");return collectgarbage("count") end
function fight(n)
 for i=1,n do
  cmd("combat");combat=true;fire("PLAYER_REGEN_DISABLED")
  for j=1,100 do f:OnUpdate(.016) end
  for j=1,28 do tick() end
  combat=false;fire("PLAYER_REGEN_ENABLED")
  assert(not f.OnUpdate and not ns.probe and timers==1)
 end
end
fight(100);for i=1,80 do tick() end;local count=#items
local start=heap()
fight(3000)
for i=1,2400 do tick() end
delta=heap()-start
assert(#items==count and timers==1 and delta<=1,delta)
start=heap();fight(3000)
for i=1,2400 do tick() end
steady=heap()-start
assert(#items==count and timers==1 and steady<=.3,steady)
function screens(n)
 for i=1,n do
  cmd("");cmd("profiles");cmd("studio");cmd("game");cmd("diag")
 end
end
screens(20);count=#items;start=heap();screens(2000);growth=heap()-start
assert(count==#items and timers==1 and growth<=.5,growth)
''')
print("2 x 3000 encounters / 86400 ticks each and 10000 views, initial, steady and views KiB",l.globals().delta,l.globals().steady,l.globals().growth)
if l.globals().delta>.3:print('WARNING initial window exceeds 0.3 KiB target')
l=boot(base)
l.execute('''
for i=1,1000 do
 GetFramerate=nil
 for j=1,25 do tick() end
 GetFramerate=function() return 81 end
 combat=true;fire("PLAYER_REGEN_DISABLED");fire("ADDON_LOADED","test")
 assert(ns.metric("fps",DunningMinimalT1DB):find("OPEN"))
 combat=false;fire("PLAYER_REGEN_ENABLED")
 for j=1,4 do tick() end
 assert(ns.metric("fps",DunningMinimalT1DB)=="OK")
end
assert(DunningMinimalT1History.RECOVERED==1000)
''')
print("PASS 1000 recovery cycles, combat deferral, conflict, login lifecycle and histogram")

l=boot(base)
l.execute('''
cmd("profiles");cmd("github")
assert(exportBox.selected=="https://github.com/hosungsss/DunningUI-Season4")
exportBox:OnEscapePressed()
assert(not exportBox.shown and exportBox.text=="")
cmd("profiles");assert(exportBox.text=="")
local pref=ns.profiles.db
pref.prefer=false
other="TomTom";assert(ns.conflict("coords"))
pref.prefer={vendor=true};other="Leatrix_Plus";assert(ns.conflict("vendor"))
''')
print("PASS export reuse and conflict preference guards")

from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
assert(not (ns.diagnosticsReady or ns.utilityReady or ns.optionsReady or ns.studioReady or ns.gameReady))
assert(not ns.historyInit and not ns.initPrefs and not ns.restore)
local loader=LoadAddOn
local fired=0
LoadAddOn=function(name)
 local c=DunningMinimalT133Bridge
 assert(not c.options('game'))
 c.listen("Test","PLAYER_REGEN_ENABLED",function() fired=fired+1 end)
 c.register("Bad",function() fired=fired+1 end,function()end)
 c.game={};error("partial")
end
cmd("move");fire("PLAYER_REGEN_ENABLED");tick()
assert(not ns.utilityReady and not DunningMinimalT1DB.move and not DunningMinimalT133Bridge and fired==0 and timers==1)
LoadAddOn=loader
combat=true;fire("PLAYER_REGEN_DISABLED");cmd("move");assert(not ns.utilityReady)
combat=false;fire("PLAYER_REGEN_ENABLED")
assert(ns.utilityReady and DunningMinimalT1DB.move and fired==0 and not ns.optionsReady)
cmd("diag");assert(ns.diagnosticsReady and not ns.optionsReady and DunningMinimalT1Health.shown)
ns.liveHealth=error;tick();assert(not ns.liveHealth and timers==1)
for i=1,10000 do ns.trace("HUD","FAULT") end
assert(ns.latest()=="HUD / FAULT x10000")
local n=DunningMinimalT1History.BLOCKED
fire("ADDON_ACTION_BLOCKED","DunningMinimalT1_Utility")
fire("ADDON_ACTION_BLOCKED","DunningMinimalT1_Unknown")
assert(DunningMinimalT1History.BLOCKED==n+1)
cmd("log");cmd("stock");assert(timers==0)
""")
test("""
local old=ns.api.call
ns.api.call=function(k,...) if k=="loadUI" then error("loader") end;return old(k,...) end
cmd("studio");assert(not DunningMinimalT133Bridge and not ns.studioReady)
ns.api.call=old;cmd("studio");assert(ns.studioReady and not ns.optionsReady)
ns.edit("center");ns.edit("apply")
local last=DunningMinimalT1Layouts.previous
cmd("studio");ns.edit("apply");assert(DunningMinimalT1Layouts.previous==last)
cmd("game");assert(#ns.game.list==45 and #ns.game.profiles==8)
local g=ns.game
assert(g.find(g.by.autoLootDefault,'Auto Loot') and g.find(g.by.autoLootDefault,'자동') and g.find(g.by.autoLootDefault,'AUTOLOOTDEFAULT'))
cmd("stock");assert(timers==0)
""")
test("""
assert(ns.bagsReady and not ns.utilityReady and not ns.optionsReady and DunningMinimalT1DB.bags)
for i=1,20 do tick() end
assert(ns.metric("bags",DunningMinimalT1DB):find("OPEN"))
C_Container={GetContainerNumFreeSlots=function()return 2,0 end}
fire("ADDON_LOADED","Other");tick()
assert(ns.metric("bags",DunningMinimalT1DB)=="PROBATION")
tick();tick();assert(ns.metric("bags",DunningMinimalT1DB)=="OK")
local counter=0
C_Container.GetContainerNumFreeSlots=function() counter=counter+1;return 'secret',0 end
tick();assert(counter==1 and ns.metric("bags",DunningMinimalT1DB):find("WAIT"))
""","""DunningMinimalT1DB={version=3,hud=true,fps=true,latency=true,right=false,advanced=false,safe=false,stock=false,sell=false,repair=false,gryphon=false,move=false,coords=false,url=false,bags=true}
C_Container=nil""")
print('PASS 2.6 bootstrap retirement, partial load rollback, combat queue, lazy packages, diagnostic fault, trace coalescing, Studio deduplication, bilingual lookup, saved toggles and bag rebind')

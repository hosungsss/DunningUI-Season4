from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
assert(not ns.sharedReady and not ns.bagsReady)
C_Container={GetContainerNumFreeSlots=function() return 3,0 end}
cmd("bags");tick()
assert(ns.bagsReady and not ns.utilityReady and not ns.sharedReady and stats.text:find("15"))
local load=LoadAddOn
LoadAddOn=function(name)
 if name=='DunningMinimalT1_Shared' then return false end
 return load(name)
end
cmd("game");assert(not ns.sharedReady and not ns.gameReady and not DunningMinimalT133Bridge)
LoadAddOn=load
cmd("studio");assert(ns.studioReady and ns.sharedReady and not ns.gameReady)
ns.edit("cancel");cmd("game")
local g=ns.game
local draft=g.draft
local start=#items
for i=1,1000 do
 g.prepare(1);g.clear()
 assert(not next(draft) and draft==g.draft)
end
assert(#items==start)
cmd('diag')
assert(ns.metrics and ns.diagnosticsReady and not ns.optionsReady)
assert(ns.api.impact(true,true)==#ns.api.impact(true))
""")
test("""
local calls=0
local m={name="Display",apply=function() calls=calls+1 end}
local faults={Display=true}
local function read() return {hud=true} end
local old=ns.api.call
local cb
ns.api.call=function(k,d,fn) assert(k=="after");cb=fn;return true end
ns.schedule(m,read,faults)
local stale=cb
combat=true;stale();assert(ns.retryState("Display")=="COMBAT")
ns.cancelRecovery(faults);combat=false
faults.Display=true;ns.schedule(m,read,faults)
stale();assert(calls==0 and ns.retryState("Display")=="RETRY")
cb();cb();assert(calls==1 and not faults.Display)
for i=1,3 do ns.stable(m) end
assert(not m.attempt and not m.waiting)
ns.api.call=old
""")
test("""
local old=GetFramerate
GetFramerate=function()return "secret" end
assert(select(2,ns.api.read("fps"))=="RESTRICTED")
GetFramerate=old
cmd("game")
for i=1,10 do
 ns.game.search('autoLootDefault');press('+');press('Apply (1)');press('Confirm (1)')
 press('Restore');press('Apply (1)');press('Confirm (1)')
 assert(vals.autoLootDefault=='0')
end
assert(writes==20)
""")
print("PASS Alpha 2.8 isolated Bags, missing Shared recovery, catalog, draft reuse, stale timer identity, secret data, repeated restore")


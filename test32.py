from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
local saved=stats.SetText;stats.SetText=error;fps=42;tick();stats.SetText=saved
assert(ns.coreState('Display')=='RETRY')
local secret=issecretvalue;issecretvalue=nil;pop(3);issecretvalue=secret
assert(ns.coreState('Display')=='ISOLATED' and timers==0)
cmd('restart');assert(timers==1)
assert(select(2,ns.api.resolve('absent'))=='MISSING')
cmd('memory');assert(ns.diagnosticsReady and ns.host==DunningMinimalT1Health)
cmd('modules');cmd('recovery');ns.closeDashboard()
for _,k in ipairs({'options','studio','game','bags','utility','shared','diagnostics'}) do assert(ns.options(k)) end
assert(ns.options() and not ns.options("invalid"));combat=true;assert(not ns.options("game"));combat=false
assert(timers==1 and not DunningMinimalT133Bridge)
""")
test("""
for i=1,5 do tick() end;cmd("right");for i=1,5 do tick() end
assert(ns.snapshot(true))
for i=1,30000 do
 DunningMinimalT1History.good.right=i
 assert(not ns.snapshot() and ns.snapshot(true).right==false)
 cmd("restore");assert(not DunningMinimalT1DB.right and timers==1)
end
""")
print("PASS Core 5.0 guard loss, retirement, memory/modules/recovery and 30000 corrupt settings restores")
test("""
cmd("game")
local g=ns.game
assert(g.profiles[1].data.autoLootDefault==1 and g.profiles[2].data.showTutorials==0)
assert(g.stage("Sound_MasterVolume",.4) and g.manual() and tonumber(vals.Sound_MasterVolume)==.4)
local lines=0
GameTooltip={SetOwner=function() end,SetText=function() end,AddLine=function() lines=lines+1 end,Show=function() end}
for _,o in ipairs(items) do if o.duTip and o.shown then o:OnEnter() end end
assert(lines==14)
""")
print("PASS decimal volume and recommendation tooltips")

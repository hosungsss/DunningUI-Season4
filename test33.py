from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
local setter=stats.SetText
for i=1,4 do
 stats.SetText=error;fps=35+i;tick();stats.SetText=setter
 if i<4 then
  assert(ns.coreState('Display')=='RETRY');pop(3)
  for j=1,4 do tick() end
  assert(not ns.coreState('Display') and timers==1)
 end
end
assert(ns.coreState("Display")=="ISOLATED" and timers==0 and #calls==0)
cmd("restart");assert(timers==1 and not ns.coreState("Display") and writes==0)
""","GetTime=function() return 22 end")
test("""
local setter=stats.SetText
for i=1,5 do
 clock=120*i;stats.SetText=error;fps=35+i;tick();stats.SetText=setter
 pop(3);for j=1,4 do tick() end
 assert(not ns.coreState('Display') and timers==1)
end
assert(DunningMinimalT1History.RECOVERED==5)
""","GetTime=function() return clock end")
test("""
for _,k in ipairs({'studio','utility','options','diagnostics','game','bags','shared'}) do assert(ns.options(k)) end
assert(not ns.listen and not ns.register and ns.profiles.capture())
cmd('studio');ns.edit('center');ns.edit('cancel');cmd('game');ns.game.close()
cmd('diag');ns.closeDashboard();cmd('profiles');ns.closeProfiles()
assert(timers==1 and not ns.host)
""")
test("""
assert(DunningMinimalT1DB.right and DunningMinimalT1DB.advanced)
assert(not DunningMinimalT1DB.sell and not DunningMinimalT1DB.repair and not DunningMinimalT1DB.url)
assert(DunningMinimalT1History.ROLLBACK==1)
""","DunningMinimalT1DB={version=3,right=true,advanced=true,fps='corrupt'};DunningMinimalT1History={version=1,good={version=2,hud=true,fps=true,latency=true,right=false,advanced=false,safe=false}}")
print("PASS Core 3.9 60s fault window, time reset, registration retirement, selective repair and spending fence")
test("""
local s=stats.SetText
stats.SetText=error;fps=11;tick();stats.SetText=s
combat=true;fire('PLAYER_REGEN_DISABLED');pop(3)
cmd("stock");combat=false;fire('PLAYER_REGEN_ENABLED')
assert(DunningMinimalT1DB.stock and timers==0 and writes==0)
cmd("stock");assert(timers==1 and not ns.coreState("Display"))
""")
print("PASS stale retry canceled during combat stock transition")

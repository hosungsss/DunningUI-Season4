from pathlib import Path
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
cases=[
"cmd('api');assert(writes==0)",
"cmd('verify');assert(writes==0)",
"cmd('bug history');assert(writes==0)",
"cmd('bench detail');assert(ns.bench.full==160)",
"cmd('bench compare');assert(ns.bench.full==160)",
"combat=true;cmd('bench detail');assert(not ns.bench)",
"cmd('bug');assert(exportBox.selected:find('DUI41-',1,true))",
"cmd('game');ns.game.close();cmd('game');assert(DunningGamePanel1.shown)",
"cmd('');cmd('');cmd('');assert(DunningMinimalT1Menu.shown)",
"""
GetFramerate=nil
for i=1,25 do tick() end
local n=DunningMinimalT1History.RECOVERED
GetFramerate=function() return 83 end
fire("PLAYER_ENTERING_WORLD");tick()
assert(ns.metric("fps",DunningMinimalT1DB)=="PROBATION")
combat=true;for i=1,6 do tick() end;assert(DunningMinimalT1History.RECOVERED==n)
combat=false;tick();tick();assert(DunningMinimalT1History.RECOVERED==n+1)
""",
"""
for i=1,5 do
 GetFramerate=function() error('bad') end
 fire('PLAYER_ENTERING_WORLD')
 for j=1,25 do tick() end
end
assert(DunningMinimalT1History.REBIND==3)
GetFramerate=function() return 81 end
cmd("retry");for i=1,5 do tick() end;assert(stats.text:find("81"))
"""
]
for code in cases:
 boot(base+"function UpdateAddOnMemoryUsage() end;function GetAddOnMemoryUsage() return 20 end").execute(code)
print('PASS',len(cases),'Core 5.0, aliases, UI lifecycle and recovery cases')

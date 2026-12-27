from pathlib import Path
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
mock="""
reads=0
function UpdateAddOnMemoryUsage() return refresh end
function GetAddOnMemoryUsage(k) reads=reads+1;if bad and k=="DunningMinimalT1_Game" then return bad end;return amount or 20 end
"""
l=boot(base+mock)
l.execute("""
reads=0;combat=true;cmd("bench");assert(not ns.bench and reads==0);combat=false
refresh=false;cmd("bench");assert(not ns.bench);refresh=nil
local original=C_AddOns.IsAddOnLoaded
C_AddOns.IsAddOnLoaded=function() return true,false end
cmd("bench");assert(not ns.bench);C_AddOns.IsAddOnLoaded=original
cmd("bench");assert(ns.bench.count==1 and ns.bench.full==160 and writes==0)
assert(exportBox.selected:find('Game 20.00 KB',1,true))
amount=21;cmd('bench');assert(exportBox.selected:find('repeat +8.00',1,true))
bad='secret';cmd('bench');assert(not exportBox.selected:find('Game 21') and exportBox.selected:find('RAM  N/A'))
bad=-1;assert(not ns.api.measure('mem'));bad=0/0;assert(not ns.api.measure('mem'));bad=nil
cmd('bench reset');cmd('bench');assert(exportBox.selected:find('load N/A',1,true))
secureKey='nameplateShowEnemies';assert(not ns.game.stage(secureKey,1) and writes==0)
reads=0;cmd('diag');assert(reads==8)
""")
for build,tag in [('71601','PTR'),('71999','UNTESTED')]:
 l=boot(base+mock+"function GetBuildInfo() return '12.2.0','"+build+"','x',120200 end")
 l.execute("cmd('bench');assert(ns.api.policy(ns.api.buildTag())=='"+tag+"' and ns.bench.full==160);assert(not ns.game.stage('autoLootDefault',1) and writes==0)")

vendor=Path("test_alpha1.py").read_text("utf8").split('vendor="""')[1].split('"""')[0]
boot(vendor).execute("""
cmd('sell');cmd('repair')
function GetBuildInfo() return '12.2.0','71601','x',120200 end
visit();assert(sales==0 and repairs==0)
GetBuildInfo=nil;visit();assert(sales==0 and repairs==0)
function GetBuildInfo() return '12.1.7','71586','x',120107 end
C_MerchantFrame.IsSellAllJunkEnabled=nil;visit();assert(sales==0)
""")

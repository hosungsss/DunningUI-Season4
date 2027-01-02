from pathlib import Path
import os,sys,tempfile,zipfile,statistics,time
root=Path.cwd()
def check(file):
 with tempfile.TemporaryDirectory() as temp:
  with zipfile.ZipFile(file) as z:z.extractall(temp)
  for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
  os.chdir(temp)
  try:
   ns={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],ns)
   def boot(extra):return ns['boot'](ns['base']+extra)



   v=boot('''
ram=5;updates=0
function UpdateAddOnMemoryUsage() updates=updates+1 end
function GetAddOnMemoryUsage(k) if k=="DunningMinimalT1" then return ram end return 2 end
''')
   v.execute('''
function steps(n) for i=1,n do tick() end end
steps(9);assert(not ns.watch)
steps(1);assert(ns.watch.first==5 and ns.watch.count==1)
cmd("export");assert(exportBox.selected:find("Core 5.00 KB",1,true) and exportBox.selected:find("Game OFF",1,true))
steps(20);assert(ns.watch.count==3 and ns.watch.first==9)
ram=12;steps(20);assert(ns.watch.peak==16)
cmd("export");assert(exportBox.selected:find("Core 12.00 KB (+7.00)",1,true))
cmd("restart");ram=13;cmd("export");assert(exportBox.selected:find("pre-restart sample +1.0",1,true))
combat=true;fire("PLAYER_REGEN_DISABLED");fps=23;local old=updates;steps(100);assert(updates==old and ns.minFPS==23)
combat=false;fire("PLAYER_REGEN_ENABLED")
ram=-1;steps(20);assert(ns.stale)
ram=6;steps(20);assert(not ns.stale and ns.watch.last==10)
cmd("diag");DunningMinimalT1Health:Hide();old=updates;steps(60);assert(updates==old+3)
cmd("export");steps(20);assert(updates>old)
cmd("bench");steps(20);assert(ns.watch.count==8)
local t=ns.watch;steps(2000);assert(t==ns.watch and #t==16 and timers==1)
assert(writes==0)
''')
   v=boot("""
local baseTimer=C_Timer.NewTicker
function C_Timer.NewTimer() end
function C_Timer.NewTicker(n,f)
 if n==60 then watchTick=f;return {Cancel=function() cancelled=true end} end
 return baseTimer(n,f)
end
ram=75
function UpdateAddOnMemoryUsage() return updateResult end
function GetAddOnMemoryUsage(k) return ram end
""")
   v.execute("""
assert(ns.nativeRAM);cmd('hud');watchTick();assert(ns.watch and ns.watch.samples==1)
combat=true;watchTick();assert(ns.watch.samples==1);combat=false
cmd('bench');watchTick();assert(ns.watch.count==8)
cmd('export');assert(exportBox.selected:find('within 750 KB',1,true))
assert(ns.api.capability({},false)=='UNKNOWN')
local calls,orig=0,ns.run
ns.run=function(k,...) if k=='Vendor' then calls=calls+1 end;return orig(k,...) end
for i=1,1000 do fire('PLAYER_MONEY');fire('BAG_UPDATE_DELAYED') end
assert(calls==0)
fire('MERCHANT_SHOW');assert(ns.merchantActive);fire('MERCHANT_CLOSED');assert(not ns.merchantActive and calls>=2)
ns.run=orig
ns.chooseLanguage('en-GB');assert(DunningUILanguage=='enUS')
ns.chooseLanguage('es_MX');assert(DunningUILanguage=='esES')
ns.chooseLanguage('auto');assert(not DunningUILanguage)
for i=1,4 do ram=75+i;watchTick() end
cmd('export');assert(exportBox.selected:find('last5 median=616.0 spread=32.0 KB 5/5',1,true))
assert(ns.summary():find('delta5=+32.00 KB RISING',1,true))
combat=true;watchTick();combat=false;assert(ns.watch.window[1]==600)
local test={}
for _,n in ipairs({300,100,500,200,400,600}) do ns.trackRAM(test,n) end
assert(#test.window==5 and test.window[1]==100 and test.window[5]==600)
print('PASS 7.0 contracts, locale aliases, 4.0 delta, combat skip, ordered eviction')
ram=100;watchTick();assert(ns.watch.window[1]==608 and #ns.watch.window==5);cmd('export');assert(exportBox.selected:find('over 750 KB',1,true))
updateResult='bad';watchTick();assert(ns.stale and not ns.watch.window);cmd('restart');assert(not ns.beforeMask)
updateResult=nil;watchTick();assert(not ns.stale and #ns.watch.window==1)
ns.closeExport();cmd('profiles');local host=ns.host;assert(host.duView=='profiles')
cmd('compat');fire('PLAYER_SPECIALIZATION_CHANGED','player');assert(ns.host==host and host.duView=='compat')
cmd('profiles');assert(ns.host==host and host.duView=='profiles');ns.close()
ram=0/0;watchTick();assert(ns.stale)
ram=80;watchTick()
local total=ns.watch.all
cmd('bench reset');assert(not ns.watch.mask and not ns.watch.window and not ns.beforeMask)
assert(not ns.summary():find('last5',1,true))
watchTick();assert(ns.watch.samples==1 and ns.watch.all==total+1 and #ns.watch.window==1 and ns.watch.first==640)
local a={};for i=1,10 do a[i]=tostring(i) end
DunningMinimalT1History.ram431=a
local count=ns.watch.samples;fire('PLAYER_LOGOUT');watchTick()
assert(cancelled and ns.watch.samples==count and #a==10 and a[1]=='2')
""")
   print('PASS shared host, spec change, rolling five samples, independent ticker, HUD off, combat, 750, bad return, NaN, invalid restart, history cap, cancellation')
   print('PASS partial, delta, restart, combat, invalid, recovery, hidden, rearm, full, bounded, no writes')
  finally:os.chdir(root)
check(Path(sys.argv[1]).resolve())

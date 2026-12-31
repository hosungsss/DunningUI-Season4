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
cmd("diag");DunningMinimalT1Health:Hide();old=updates;steps(60);assert(updates==old)
cmd("export");steps(20);assert(updates>old)
cmd("bench");steps(20);assert(ns.watch.count==8)
local t=ns.watch;steps(2000);assert(t==ns.watch and #t==16 and timers==1)
assert(writes==0)
''')
   print('PASS partial, delta, restart, combat, invalid, recovery, pause, rearm, full, bounded, no writes')
  finally:os.chdir(root)
check(Path(sys.argv[1]).resolve())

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



   from itertools import permutations
   names='shared options studio game bags utility diagnostics'.split()
   for pair in permutations(names,2):
    v=boot("")
    for name in list(pair)+names:
     v.execute("assert(ns.options('"+name+"'));assert(DunningMinimalT133Bridge==nil)")
    v.execute("assert(not ns.registration and DunningMinimalT1History.ERROR==0);cmd('studio');ns.edit('center');ns.cancelStudio();cmd('studio');ns.cancelStudio();assert(DunningMinimalT1History.ERROR==0)")
   print("PASS 42 ordered initial pairs, full registration, Studio reopen")
   v=boot("""
   local tick0=C_Timer.NewTicker
   C_Timer.NewTimer=function() end
   C_Timer.NewTicker=function(n,fn)
    if n==60 then orphan=fn;fn();return false end
    return tick0(n,fn)
   end
   calls432=0
   function UpdateAddOnMemoryUsage() calls432=calls432+1 end
   function GetAddOnMemoryUsage() return 12 end
   """)
   v.execute("assert(orphan and not ns.nativeRAM);local before=calls432;orphan();assert(calls432==before);for i=1,10 do tick() end;assert(ns.watch and ns.watch.samples==1);orphan();assert(ns.watch.samples==1)")
   print('PASS rejected timer with synchronous and late callbacks, fallback remains live')
  finally:os.chdir(root)
check(Path(sys.argv[1]).resolve())

# Same mock and two isolated Lua VMs. Alternate order to limit run-order bias.
from pathlib import Path
import tempfile,os,sys,zipfile,statistics,time
root=Path.cwd()
def build(arg,mode):
 with tempfile.TemporaryDirectory() as folder:
  with zipfile.ZipFile(arg) as z:z.extractall(folder)
  for f in root.glob('*.py'):Path(folder,f.name).write_bytes(f.read_bytes())
  os.chdir(folder)
  try:
   env={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],env)
   l=env['boot'](env['base']+';local old=CreateFrame; function CreateFrame(...) last=old(...);return last end')
   l.globals().mode=mode
   l.execute('''
    if mode=="map" then cmd("coords") end
    if mode=="frame" then cmd("combat") end
    combat=true;fire("PLAYER_REGEN_DISABLED")
    local f=last
    function run(n)
     if mode=="frame" then for i=1,n do f:OnUpdate(.016) end
     elseif mode=="variable" then for i=1,n do fps=70+i%23;tick() end
     else for i=1,n do tick() end end
    end
   ''')
   return l.globals().run
  finally:os.chdir(root)
assert len(sys.argv)==3
for mode in ('constant','variable','map','frame'):
 runs=[build(p,mode) for p in sys.argv[1:]]
 samples=[[],[]]
 for r in runs:r(500)
 for i in range(10):
  for j in ((0,1) if i%2==0 else (1,0)):
   start=time.perf_counter_ns();runs[j](10000)
   samples[j].append((time.perf_counter_ns()-start)/1e7)
 a,b=[statistics.median(v) for v in samples]
 print(mode,'median wall us/call',round(a,4),round(b,4),'change %',round(100*(b/a-1),2))
 if b>a*1.10:print('::warning::Review simulated regression in '+mode)

# Aggregate CPU time over longer intervals for coarse OS accounting.
# No renderer, real WoW events or live FPS data in this measurement.
for mode in ('constant','variable','map'):
 runs=[build(p,mode) for p in sys.argv[1:]]
 total=[0,0]
 for r in runs:r(1000)
 for i in range(6):
  for j in ((0,1) if i%2==0 else (1,0)):
   start=time.process_time_ns();runs[j](100000)
   total[j]+=time.process_time_ns()-start
 a,b=[v/600000000 for v in total]
 print(mode,'process CPU us/tick',round(a,4),round(b,4),'change %',round(100*(b/a-1),2))

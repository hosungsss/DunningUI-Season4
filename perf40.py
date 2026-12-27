import os,sys,tempfile,zipfile,time,statistics
from pathlib import Path
root=Path.cwd()
for arg in sys.argv[1:]:
 with tempfile.TemporaryDirectory() as folder:
  with zipfile.ZipFile(arg) as z:z.extractall(folder)
  for p in root.glob('*.py'):Path(folder,p.name).write_bytes(p.read_bytes())
  os.chdir(folder)
  try:
   env={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],env)
   for varying in (False,True):
    l=env['boot'](env['base'])
    l.execute('''combat=true;fire("PLAYER_REGEN_DISABLED")
    function run(n,v)
     for i=1,n do if v then fps=70+i%23 end;tick() end
    end''')
    run=l.globals().run
    run(500,varying)
    times=[]
    for i in range(9):
     t=time.perf_counter_ns();run(10000,varying);times.append((time.perf_counter_ns()-t)/1e7)
    gc=l.eval('collectgarbage')
    gc('collect');gc('stop')
    try:
     m=gc('count');run(1000,varying);delta=gc('count')-m
    finally:gc('restart')
    print(Path(arg).name,'varying',varying,'median wall us/tick',round(statistics.median(times),4),'KiB/1000 ticks GC paused',round(delta,3))
  finally:os.chdir(root)

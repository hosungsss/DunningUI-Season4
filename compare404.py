from pathlib import Path
import os, tempfile,zipfile,sys,contextlib,io,shutil
root=Path.cwd()
for name in sys.argv[1:]:
 with tempfile.TemporaryDirectory() as d:
  path=Path(name).resolve()
  with zipfile.ZipFile(path) as z:
   assert not z.testzip()
   z.extractall(d)
  for f in root.glob('*.py'):shutil.copy(f,d)
  os.chdir(d)
  try:
   scope={}
   print(path.name)
   exec(Path('test404.py').read_text('utf8').split('assert not bad,bad')[0],scope)
   print("Unexpected results",scope['bad'])
   if '4.1.0' in name:assert not scope['bad']
   vm=scope['boot'](scope['env'])
   print('stress',vm.execute("""
    local function run()
     for i=1,1000 do
      ready=false;show();fire('BAG_UPDATE_DELAYED');close();drain()
     end
    end
    run();local start=heap();local peak=start
    for i=1,10 do run();peak=math.max(peak,collectgarbage('count')) end
    local change=heap()-start
    assert(sales==0 and #queue==0 and repairs==11000)
    return change,peak-start,#queue
   """))
  finally:os.chdir(root)

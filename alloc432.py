from pathlib import Path
import sys,zipfile,tempfile,os
root=Path.cwd()
with tempfile.TemporaryDirectory() as temp:
 with zipfile.ZipFile(sys.argv[1]) as z:z.extractall(temp)
 for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
 os.chdir(temp)
 try:
  exec(Path('game_test.py').read_text().split('def check(code')[0])
  l=boot(base+"function GetAddOnMemoryUsage() return 42 end;function UpdateAddOnMemoryUsage() end")
  l.execute("""
  cmd('studio')
  function edits()
    for i=1,500 do ns.edit('center');ns.edit('lower');ns.edit('fit');ns.edit('fit') end
  end
  function measure432(fn)
   fn();collectgarbage('collect');collectgarbage('stop')
   local start=collectgarbage('count')
   fn()
   local total=collectgarbage('count')-start
   collectgarbage('restart');collectgarbage('collect')
   return total
  end
  editKB=measure432(edits)
  assert(ns.previewLayout.hud.y==.12)
  ns.edit('undo');assert(ns.previewLayout.hud.y==.5)
  ns.edit('redo');assert(ns.previewLayout.hud.y==.12)
  ns.cancelStudio();assert(not ns.previewLayout)
  cmd('diag');assert(ns.liveHealth)
  dashKB=measure432(function() for i=1,100 do ns.liveHealth() end end)
  assert(DunningMinimalT1History.ERROR==0)
  """)
  print(sys.argv[1],l.eval('editKB,dashKB'))
 finally:os.chdir(root)

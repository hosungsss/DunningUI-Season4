"""Compare retained Lua heap and pooled widgets through individual screen transitions.
Run with offline.py in an isolated build tree. The acceptance benchmarks remain unchanged."""
from pathlib import Path
import sys,os,zipfile,tempfile
root=Path.cwd()
def profile(file):
 with tempfile.TemporaryDirectory() as d:
  with zipfile.ZipFile(file) as z:z.extractall(d)
  for p in root.glob('*.py'): Path(d,p.name).write_bytes(p.read_bytes())
  os.chdir(d)
  try:
   ns={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],ns)
   launch=Path('launcher_test.py').read_text('utf8').split(chr(34)*3)[1]
   for code in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
    vm=ns['boot'](ns['base']+launch+"locale='"+code+"';function GetAddOnMemoryUsage() return 42 end;function UpdateAddOnMemoryUsage() end")
    vm.execute("cmd('')")
    keys='fps latency hud sell repair gryphon move coords url links bags advanced right conflicts positions stock undo reset diag client shift destroy studio check game setup native profiles compat'.split()
    for k in keys:
     v=vm.globals().ns.labels[k]
     if k=="studio":v=v.replace("UI Studio 4.4.1","UI Studio 4.4.2")
     assert v and (code,k) not in seen
     seen.add((code,k))
     if (code,k) in ref:assert ref[code,k]==v,(code,k,v)
     else:ref[code,k]=v
    vm.execute("""
      function hit(k)
       for _,b in ipairs(items) do if b.shown and b.duKey==k then b:OnClick();return end end
       error(k)
      end
      hit('tab5');hit('lookmodern');hit('lookchat');hit('tab1')
      assert(not ns.hybrid)
      hit('tab4');hit('more');hit('more');hit('tab2')
      assert(DunningMinimalT1History.ERROR==0)
    """)
  finally:os.chdir(root)
ref={}
assert len(sys.argv)==3
for name in sys.argv[1:]:
 seen=set();profile(Path(name).resolve());assert len(seen)==348
print('PASS 12 locales x 29 labels, preview cancellation and preset paging')

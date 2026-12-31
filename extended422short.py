from pathlib import Path
import os,tempfile,zipfile,sys
root=Path.cwd()
def measure(file,ptr):
 with tempfile.TemporaryDirectory() as d:
  with zipfile.ZipFile(file) as z:z.extractall(d)
  for p in root.glob('*.py'):Path(d,p.name).write_bytes(p.read_bytes())
  p=Path(d,'test_alpha1.py')
  script=p.read_text('utf8')
  i=script.index(" for f in (p/")
  j=script.index(" opt=p.parent",i)
  k=script.index(" l.execute(\"fire('PLAYER_LOGIN')",j)
  script=script[:i]+script[j:k]+script[i:j]+script[k:]
  p.write_text(script.replace(" for f in (p/"," l.execute(\"function heap() collectgarbage('collect');collectgarbage('collect');return collectgarbage('count') end;empty=heap()\")\n for f in (p/",1),'utf8')
  os.chdir(d)
  try:
   ns={'__file__':'game_test.py'}
   exec(Path('game_test.py').read_text('utf8').split('def check(code')[0],ns)
   launch=Path('launcher_test.py').read_text('utf8').split(chr(34)*3)[1]
   for code in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
    l=ns['boot'](ns['base']+launch+"function GetBuildInfo() return "+("'12.2.0','71601','x',120200" if ptr else "'12.1.7','71586','x',120107")+" end;locale='" + code + "';reads=0;function GetAddOnMemoryUsage() reads=reads+1;return 42 end;function UpdateAddOnMemoryUsage() end")
    data=[l.eval('heap()-empty')]
    for k in 'shared options game studio utility bags diagnostics'.split():
     l.execute("assert(ns.options('"+k+"'))")
     data.append(l.eval('heap()-empty'))
    l.execute('''reads=0;cmd('diag');calls=reads
    function clickStyle(k) for _,b in ipairs(items) do if b.duKey==k and b.shown then b:OnClick();return end end error(k) end
    function cycle() cmd('hybrid');clickStyle('lookmodern');clickStyle('optimize');assert(ns.hybrid);clickStyle('lookminimal');clickStyle('optimize');clickStyle('smart');assert(not ns.hybrid);clickStyle('tab1');right();pick('lang');ns.quickClose();cmd('setup');cmd('compat');cmd('');cmd('profiles');cmd('studio');cmd('game');cmd('diag');cmd('export');ns.closeExport() end
    for i=1,10 do cycle() end;objects=#items;warm=heap()
    for i=1,10 do cycle() end;assert(objects==#items)''')
    print(code,*[round(n,3) for n in data],round(l.eval('warm-empty'),3),round(l.eval('heap()-warm'),3),l.eval('calls'),l.eval('objects'),flush=True)
  finally:os.chdir(root)
print('zip core shared options game studio utility bags diagnostics warm repeat10 reads objects')
for file in sys.argv[1:]:measure(Path(file).resolve(),bool(os.getenv("PTR422")))

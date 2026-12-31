from pathlib import Path
import os,tempfile,zipfile,sys
root=Path.cwd()
def measure(file):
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
   for code in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
    l=ns['boot'](ns['base']+"locale='"+code+"';reads=0;function GetAddOnMemoryUsage() reads=reads+1;return 42 end;function UpdateAddOnMemoryUsage() end")
    data=[l.eval('heap()-empty')]
    for k in 'shared options game studio utility bags diagnostics'.split():
     l.execute("assert(ns.options('"+k+"'))")
     data.append(l.eval('heap()-empty'))
    print(file.name,code,*[round((n-(data[i-1] if i else 0))*1024) for i,n in enumerate(data)])
  finally:os.chdir(root)
print('zip locale core shared options game studio utility bags diagnostics')
for file in sys.argv[1:]:measure(Path(file).resolve())

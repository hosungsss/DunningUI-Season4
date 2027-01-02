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
    for action in ["cmd('')",*[f"tab({i})" for i in (2,3,4,5)],"cmd('setup')","cmd('compat')","cmd('profiles')","cmd('studio')","cmd('game')","cmd('diag')","cmd('lang')"]:
     vm.execute("""function tab(n) for _,b in ipairs(items) do if b.duKey=='tab'..n and b.shown then b:OnClick();return end end error(n) end""")
     vm.execute(action)
     data=vm.eval("""function()
      local rows={}
      for i,b in ipairs(items) do if b.shown and b.OnClick and b.text then rows[#rows+1]=tostring(b.duKey or '')..'/'..b.text end end
      table.sort(rows);return table.concat(rows,';'),#rows end""")()
     data=data[0].replace("UI Studio 4.5.1","UI Studio 4.5.2"),data[1]
     assert data[1]>0,(code,action)
     key=code,action
     if key in ref:assert data==ref[key],(key,data,ref[key])
     else:ref[key]=data
     print(file.name,code,action,data[1])
  finally:os.chdir(root)
ref={}
assert len(sys.argv)==3
for name in sys.argv[1:]:profile(Path(name).resolve())
assert len(ref)==144
print("PASS 12 locales x 12 menu paths, button texts and keys")

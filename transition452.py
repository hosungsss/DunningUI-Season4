from pathlib import Path
import os,sys,tempfile,zipfile,statistics,time
root=Path.cwd()
def check(file):
 with tempfile.TemporaryDirectory() as temp:
  with zipfile.ZipFile(file) as z:z.extractall(temp)
  for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
  os.chdir(temp)
  try:
   ns={}
   exec(Path('test_alpha1.py').read_text('utf8').split("for locale in")[0],ns)
   vm=ns['boot']("locale='"+lang+"'")
   vm.execute("""
cmd('');local panel=DunningMinimalT1Menu
local finder;for _,b in ipairs(items) do if b.OnTextChanged then finder=b end end;assert(finder)
local input="";finder.GetText=function() return input end
local old=ns.loadButton;full=0;ns.loadButton=function(...) full=full+1;return old(...) end
writes=0;for _,o in ipairs(items) do local f=o.SetText;if f then o.SetText=function(self,...) writes=writes+1;return f(self,...) end end end
function typeIn(v) input=v;finder:OnTextChanged(true) end
local words={'r','re','rep','repa','repai','repair'}
function burst() for _,v in ipairs(words) do typeIn(v) end;if panel.OnUpdate then panel:OnUpdate(.11) end end
function findKey(k) for _,b in ipairs(items) do if b.duKey==k and b.shown then return b end end end

local p=DunningMinimalT1Menu
local hide=p.Hide
function p:Hide() local shown=self.shown;hide(self);if shown and self.OnHide then self:OnHide() end end
for i=1,100 do
 typeIn('r');typeIn('rep');assert(p.OnUpdate);p:OnUpdate(.03)
 combat=true;fire('PLAYER_REGEN_DISABLED');assert(not p.shown and not p.OnUpdate)
 combat=false;fire('PLAYER_REGEN_ENABLED');cmd('');assert(p.shown)
 for _,b in ipairs(items) do if b.OnTextChanged then finder=b end end
 finder.GetText=function() return input end
 burst();assert(findKey('repair'));typeIn('')
end
""")
   print(lang,'PASS 100 search combat transitions')
  finally:os.chdir(root)
for lang in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():check(sys.argv[1])

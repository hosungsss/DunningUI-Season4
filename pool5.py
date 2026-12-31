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
   vm=boot("""
local old=CreateFrame
textures=0
function CreateFrame(kind,...)
 local o=old(kind,...)
 function o:SetTextColor(...) end
 function o:SetWidth(...) end
 function o:CreateTexture(...) textures=textures+1;return CreateFrame() end
 if kind=="Button" then function o:SetFontString(f) self.region=f end end
 return o
end
""")
   vm.execute("""
over=true
function turn()
 cmd('game')
 assert(ns.ui.poolVersion==8)
 local row
 for _,b in ipairs(items) do if b.duTip then row=b end end
 assert(row)
 GameTooltip={IsOwned=function(_,owner) return owner==row end,Hide=function(self) self.hidden=true end}
 cmd('compat');assert(GameTooltip.hidden and not ns.ui.showTip);GameTooltip=nil
 local count=0
 for _,b in ipairs(items) do
  assert(not b.duTip)
  if b.caption then
   count=count+1
   if b.action=='move' then
    local old=not not ns.profiles.db.prefer.move
    b:OnClick();assert(old~=ns.profiles.db.prefer.move)
    b:OnClick();assert(old==ns.profiles.db.prefer.move)
   end
  end
 end
 assert(count==6)
 cmd('profiles')
 for _,b in ipairs(items) do assert(not b.caption) end
 cmd('studio');cmd('diag');cmd('')
end
turn();turn();n=#items;m=textures
for i=1,100 do turn();assert(n==#items and m==textures) end
""")
   print('PASS 100 cycles x 6 screens, owner tooltip, compat toggles, caption cleanup. Mock objects / textures',vm.eval('n,m'))
  finally:os.chdir(root)
for name in sys.argv[1:]:check(Path(name).resolve())

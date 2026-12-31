from pathlib import Path
exec(Path('test_alpha1.py').read_text('utf8').split('for locale in')[0])
pre="""
local make=CreateFrame
buttons={}
function CreateFrame(kind,name,parent,...)
 local f=make(kind,name)
 f.SetNormalTexture=function(self,v) self.icon=v end
 f.SetHighlightTexture=function() end
 f.RegisterForClicks=function() end
 if parent==Minimap and kind=='Button' and parent then icon=f end
 if kind=='Button' then table.insert(buttons,f) end
 return f
end
Minimap=make()
function Minimap:GetWidth() return 140 end
Minimap.GetHeight=Minimap.GetWidth
function Minimap:GetCenter() return 80,80 end
function Minimap:GetEffectiveScale() return 1 end
function GetCursorPosition() return 80,160 end
function IsShiftKeyDown() return shift end
function IsControlKeyDown() return ctrl end
function UpdateAddOnMemoryUsage() end
function GetAddOnMemoryUsage(id) if id==bad then return nil end return id=='DunningMinimalT1' and 100 or 10 end
function pick(k)
 for _,f in ipairs(buttons) do if f.action==k then f:OnClick();return end end
 error(k)
end
function right() icon:OnClick('RightButton') end
"""
for lang in ['koKR','enUS']:
 l=boot(pre+"locale='"+lang+"'")
 l.execute("""
 assert(icon and icon.shown and icon.icon and not icon.OnUpdate)
 icon:OnDragStart();icon:OnUpdate();icon:OnDragStop()
 assert(math.abs(DunningLauncherT1.angle-math.pi/2)<.01 and not icon.OnUpdate)
 right();pick('lock');icon:OnDragStart();assert(not icon.OnUpdate)
 right();pick('icon');right();pick('hide');assert(not icon.shown)
 cmd('icon');assert(icon.shown)
 right();pick('restart');assert((DunningMinimalT1History.RESTART or 0)==0)
 pick('restart');assert(DunningMinimalT1History.RESTART==1)
 right();pick('stock');pick('stock');assert(not icon.shown)
 cmd('stock');assert(icon.shown)
 combat=true;fire('PLAYER_REGEN_DISABLED');right();icon:OnDragStart();assert(not icon.OnUpdate)
 combat=false;fire('PLAYER_REGEN_ENABLED')
 icon:OnClick('LeftButton');assert(ns.optionsReady)
 shift=true;icon:OnClick('LeftButton');shift=false;assert(ns.studioReady)
 ctrl=true;icon:OnClick('LeftButton');ctrl=false;assert(ns.diagnosticsReady)
 for _,k in ipairs({'shared','game','bags','utility'}) do assert(ns.options(k)) end
 right();pick('export')
 assert(exportBox.selected:find('170.0 KB (8/8)',1,true),exportBox.selected)
 bad='DunningMinimalT1_Game';assert(ns.metrics.perf():find('RAM  N/A',1,true))
 local n=#buttons
 for i=1,100 do right();pick('close') end
 assert(n==#buttons and timers==1 and (DunningMinimalT1History.ERROR or 0)==0)
 """)
 print(lang,'launcher PASS')


for lang in ["koKR","enUS"]:
 l=boot(pre+"locale='"+lang+"'")
 l.execute("""
 for i=1,3 do
  cmd('')
  local found
  for _,b in ipairs(buttons) do if b.duKey=='about' and b.duAction then found=b end end
  assert(found);found:OnClick()
  assert(exportBox.shown and exportBox.selected=='https://github.com/hosungsss/DunningUI-Season4')
  exportBox:OnEscapePressed();assert(not exportBox.shown)
 end
 cmd('export');assert(exportBox.selected:find('DunningUI Season 4'))
 """)
 print(lang,'About copy PASS')

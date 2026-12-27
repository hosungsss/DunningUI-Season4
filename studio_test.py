from pathlib import Path
import sys
source=Path(__file__).with_name('test_alpha1.py').read_text(encoding='utf8')
exec(source.split('for locale in')[0])
pre="""
w=1920;h=1080;scale=1;cx=0;cy=0
function GetCursorPosition() return cx,cy end
function UIParent:GetWidth() return w end
function UIParent:GetHeight() return h end
function UIParent:GetEffectiveScale() return scale end
local orig=CreateFrame
function CreateFrame(kind,...)
 local o=orig(kind,...)
 function o:SetScale(n) self.scale=n end
 function o:SetAlpha(n) self.alpha=n end
 function o:GetFont() return 'dummy',self.font or 12,'' end
 function o:SetFont(name,n) self.font=n end
 function o:Hide() if self.shown then self.shown=false;if self.OnHide then self:OnHide() end end end
 return o
end
function drag(x,y)
 local g
 for _,o in ipairs(items) do if o.OnDragStart and not o.panel then g=o end end
 assert(g);cx=0;cy=0;g:OnDragStart();cx=x;cy=y;g:OnUpdate();g:OnDragStop()
 assert(not g.OnUpdate)
end
function press(k)
 for _,o in ipairs(items) do if o.text==k and o.OnClick then o:OnClick();return end end
 error(k)
end
calls={}
function C_Timer.After(sec,fn) table.insert(calls,{sec,fn}) end
function pop(sec) local f=table.remove(calls,1);assert(f and f[1]==sec);f[2]() end
"""
l=boot(pre)
l.execute("""
cmd('');press('UI Studio 4.0.0');assert(DunningStudio2.shown and not DunningMinimalT1Menu.shown)
drag(610,330);assert(stats.point[1]=='CENTER')
ns.edit('s+');ns.edit('a-');assert(stats.font==12.6 and stats.alpha==.95)
ns.edit('undo');assert(stats.alpha==1);ns.edit('redo');assert(stats.alpha==.95)
ns.edit('grid');ns.edit('snap');ns.edit('mirror');ns.edit('dock');ns.edit('apply')
assert(not DunningStudio2.shown and DunningMinimalT1Layouts.views['1920x1080'].hud.size==105)
local x=stats.point[4]
cmd('studio');ns.edit('x-');ns.edit('cancel');assert(stats.point[4]==x)
cmd('studio');drag(500,50);combat=true;fire('PLAYER_REGEN_DISABLED');assert(not DunningStudio2.shown)
combat=false;fire('PLAYER_REGEN_ENABLED');assert(stats.point[4]==x)
cmd('studio');ns.edit('reset');ns.edit('apply');assert(stats.point[1]=='BOTTOMLEFT' and stats.font==12)
local n=#items
for _,dims in ipairs({{1024,768},{1280,720},{1920,1080},{2560,1440},{3440,1440},{3840,2160},{1024,600},{1600,900},{2560,1080},{5120,1440}}) do
 for _,sc in ipairs({.64,.8,1,1.25,1.5}) do
    w=dims[1]/sc;h=dims[2]/sc;scale=sc;fire('DISPLAY_SIZE_CHANGED')
    cmd('studio');drag(8000,-2000);ns.edit('apply')
    assert(stats.point[4]<=w and stats.point[5]>=0)
 end
end
assert(#items==n)
for i=1,10000 do
 w=(i%2==0 and 1600 or 1920);h=900;scale=1;fire('UI_SCALE_CHANGED')
 cmd('studio');ns.edit('x+');ns.edit('undo');ns.edit('redo');ns.edit('apply')
 assert(DunningMinimalT1Layouts.views[w..'x900'].hud)
end
assert(#items==n)
cmd('stock');cmd('studio');assert(not DunningStudio2.shown and timers==0)
cmd('stock');assert(timers==1)
""")
print("PASS Studio mouse drag, grid, mirror, scale, alpha, rollback, combat, 50 display combinations, 10000 edit/save and layout switches")
l=boot(pre)
l.execute("""
Minimap=CreateFrame();WorldMapFrame=CreateFrame()
function Minimap:CreateFontString() mini=CreateFrame();return mini end
function WorldMapFrame:CreateFontString() world=CreateFrame();return world end
function WorldMapFrame:GetMapID() return 1 end
C_Map={GetBestMapForUnit=function()return 1 end,GetPlayerMapPosition=function()return {GetXY=function() return .1,.2 end} end}
cmd('coords');assert(timers==1 and mini.shown and world.shown)
cmd('studio');ns.edit(2);drag(180,50);ns.edit('s+');ns.edit(3);ns.edit('a-');ns.edit('apply')
assert(mini.font==12.6 and world.alpha==.95)
local orig=stats.SetText;stats.SetText=error;fps=(fps or 90)+1;tick();assert(not stats.shown and timers==1 and mini.shown)
combat=true;pop(3);stats.SetText=orig;assert(not stats.shown)
combat=false;fire('PLAYER_REGEN_ENABLED');assert(stats.shown and timers==1)
for i=1,3 do tick() end
stats.SetText=error;fps=(fps or 90)+1;tick();pop(3);pop(9);pop(30)
assert(#calls==0 and DunningMinimalT1History.ISOLATED==1 and timers==1)
stats.SetText=orig;cmd('restart');assert(stats.shown and timers==1)
stats.SetText=error;fps=(fps or 90)+1;tick();cmd('stock');pop(3);assert(timers==0 and not stats.shown)
fire('ADDON_ACTION_BLOCKED','other');fire('ADDON_ACTION_FORBIDDEN','DunningMinimalT1')
assert(DunningMinimalT1History.BLOCKED==1)
cmd('check')
""")
print("PASS 2 coordinate labels, shared clock isolation, deferred recovery, 3/9/30 s limit, stale callback, blocked event attribution")
l=boot(pre)
l.execute("""
local n=0;GetFramerate=function() n=n+1;error('forced') end
for i=1,300000 do local v,e=ns.api.read('fps');assert(e=='ERROR') end
assert(n==300000)
GetFramerate=function()return {} end
for i=1,300000 do local v,e=ns.api.read('fps');assert(e=='INVALID') end
GetFramerate=function()return 90 end
for i=1,100000 do
 combat=true;fire('PLAYER_REGEN_DISABLED');cmd('right')
 combat=false;fire('PLAYER_REGEN_ENABLED');assert(timers==1)
end
for i=1,100000 do cmd('hud');assert(timers==0);cmd('hud');assert(timers==1) end
for i=1,1000 do tick() end
collectgarbage('collect');start=collectgarbage('count')
for i=1,403200 do tick() end
collectgarbage('collect');finish=collectgarbage('count')
assert(finish-start<16 and timers==1 and #calls==0)
fire("PLAYER_LOGOUT");assert(timers==0)
""")
print("PASS 300000 exceptions, 300000 invalid reads, 100000 combat cycles, 100000 clock cycles, 336h equivalent, Lua GC KiB",l.globals().start,l.globals().finish)
boot(pre).execute("""
cmd('studio');cmd('pos 682 420');assert(stats.point[4]==682 and stats.point[5]==420)
cmd('pos 999999 2');assert(stats.point[4]==682)
ns.edit('apply');cmd('studio');cmd('pos 768 620');ns.edit('apply')
cmd('studio');ns.edit('previous');ns.edit('apply');assert(stats.point[4]==682)
DunningMinimalT1Layouts.views['1920x1080'].hud={x=0/0,y=false,alpha=1,size=1}
fire('UI_SCALE_CHANGED');assert(stats.point[1]=='BOTTOMLEFT')
DunningMinimalT1Layouts={version=999,views={}};cmd('studio');ns.edit('apply');ns.edit('cancel')
assert(DunningMinimalT1Layouts.version==999)
""")
boot(pre).execute("""
local cap={v=.6,GetAlpha=function(o)return o.v end,SetAlpha=function(o,v)o.v=v end}
MainActionBar={LeftEndCap=cap}
cmd('gryphon');assert(cap.v==0)
local old=cap.SetAlpha;cap.SetAlpha=error;cmd("stock");assert(timers==0)
cap.SetAlpha=old;pop(1);assert(cap.v==.6)
cmd('stock');assert(cap.v==0)
cmd('stock');assert(cap.v==.6)
""")
boot(pre).execute("""
local ids={'ElvUI','MoveAny','Dominos','Leatrix_Plus','WIM','MapCoords','EnhanceQoL','TomTom'}
local enabled={}
C_AddOns.IsAddOnLoaded=function(k) return enabled[k] or false end
for mask=0,255 do
 for i,id in ipairs(ids) do enabled[id]=math.floor(mask/2^(i-1))%2==1 end
 assert((ns.conflict('move')~=nil)==(enabled.ElvUI or enabled.MoveAny))
 assert((ns.conflict('gryphon')~=nil)==(enabled.ElvUI or enabled.Dominos))
 assert((ns.conflict('vendor')~=nil)==(enabled.ElvUI or enabled.Leatrix_Plus or enabled.EnhanceQoL))
 assert((ns.conflict('url')~=nil)==(enabled.ElvUI or enabled.WIM))
 assert((ns.conflict('coords')~=nil)==(enabled.MapCoords or enabled.TomTom))
end
""")
print("PASS direct positions, previous layout, corrupt and future data, deferred stock restoration, 256 mocked conflict flags")
import itertools,importlib.util
spec=importlib.util.spec_from_file_location("maintain",Path(__file__).with_name('maintain.py'))
m=importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
before=m.parse(m.fixtures()[0])[1]
for pair in itertools.islice(itertools.combinations(sorted(m.names),4),5000):
 rows=m.compare(before,{**before,**dict.fromkeys(pair,'absent')})
 for path in pair:assert any(path+' fn -> absent' in row['changes'] for row in rows)
print('PASS 5000 distinct quadruple API removals in offline change detector')

# Alpha 2.1 controls and recovery regression tests
extra=pre+"""
locale='enUS'
local old=CreateFrame
function CreateFrame(...)
 local f=old(...)
 function f:EnableKeyboard(v) self.keys=v end
 function f:SetPropagateKeyboardInput(v) self.pass=v end
 function f:EnableMouseWheel(v) self.wheel=v end
 return f
end
function IsShiftKeyDown() return shift or false end
"""
boot(extra+"""DunningMinimalT1DB={version=3,hud=true,fps=true,latency=true}""").execute("""
fire('PLAYER_ENTERING_WORLD');assert(not DunningWelcome and DunningMinimalT1Prefs.done)
cmd('setup');press('Heritage');press('Skip');assert(ns.themeName()=='Modern')
""")
boot(extra+"DunningMinimalT1Prefs={version=99,theme='future'}").execute("""
fire('PLAYER_ENTERING_WORLD');cmd('theme heritage')
assert(not DunningWelcome and DunningMinimalT1Prefs.theme=='future' and DunningMinimalT1Prefs.version==99)
""")
boot(extra).execute("""
assert(not DunningWelcome and not DunningMinimalT1Menu and not DunningStudio2)
fire('PLAYER_ENTERING_WORLD');assert(DunningWelcome.shown)
press('Heritage');press('Apply and open settings')
assert(DunningMinimalT1Prefs.done and DunningMinimalT1Prefs.theme=='heritage' and DunningMinimalT1Menu.shown)
assert(not DunningMinimalT1DB.sell and not DunningMinimalT1DB.repair and stats.text:find('ffb847'))
fire('PLAYER_ENTERING_WORLD');assert(not DunningWelcome.shown)
press('Display')
for _,b in ipairs(items) do if b.text and b.text:find('Sell junk') then assert(not b.shown) end end
press('Utilities')
for _,b in ipairs(items) do if b.text and b.text:find('Sell junk') then assert(b.shown) end end
press('All')
cmd('');local n=#items
for i=1,10000 do
 cmd('theme');cmd('');assert(DunningMinimalT1Menu.shown);cmd('');assert(not DunningMinimalT1Menu.shown)
end
assert(#items==n and timers==1 and ns.themeName()=='Minimal')
cmd('setup');combat=true;fire('PLAYER_REGEN_DISABLED');cmd('theme heritage');cmd('setup')
assert(not DunningWelcome.shown and ns.themeName()=='Minimal')
combat=false;fire('PLAYER_REGEN_ENABLED')
cmd('studio');local f=DunningStudio2
assert(f.keys);ns.edit('center');assert(stats.point[4]==960)
f:OnKeyDown('RIGHT');assert(not f.pass and stats.point[4]==961)
shift=true;f:OnKeyDown('LEFT');assert(stats.point[4]==951)
shift=false;f:OnKeyDown('A');assert(f.pass)
local wheel
for _,b in ipairs(items) do if b.wheel then wheel=b end end
wheel:OnMouseWheel(1);assert(stats.font==12.6)
ns.edit('lock');cmd('pos 50 50');ns.edit('lower');wheel:OnMouseWheel(-1)
assert(stats.font==12.6 and stats.point[4]==951)
ns.edit('lock');ns.edit('compare');assert(stats.point[1]=='BOTTOMLEFT')
ns.edit('apply');assert(f.shown);ns.edit('compare');assert(stats.point[4]==951)
ns.edit('lower');assert(math.abs(stats.point[5]-129.6)<.01)
f:OnKeyDown('ESCAPE');assert(not f.shown and stats.point[1]=='BOTTOMLEFT')
cmd('studio');ns.edit('center');local count=#items
for i=1,200000 do ns.edit(i%2==0 and 'x-' or 'x+') end
assert(stats.point[4]==960 and #items==count)
for i=1,20 do ns.edit('undo') end
assert(stats.point[4]==960);ns.edit('undo');assert(stats.point[4]==960)
ns.edit('cancel')
for _,k in ipairs({'safe','stock'}) do
 local fn=stats.SetText;stats.SetText=error;fps=(fps or 90)+1;tick()
 assert(not stats.shown and timers==0);cmd(k);stats.SetText=fn;cmd(k)
 assert(stats.shown and timers==1);pop(3);assert(timers==1 and stats.shown)
end
""")
print("PASS 2.1 upgrade, future data, wizard, categories, 10000 theme changes + menu cycles, keys, wheel, lock, compare, 200000 edits, interrupted recovery")
boot(extra+"""
Minimap=CreateFrame()
function Minimap:CreateFontString() mini=CreateFrame();return mini end
C_Map={GetBestMapForUnit=function()return 1 end,GetPlayerMapPosition=function()return {GetXY=function() return xx or .1,.2 end} end}
""").execute("""
cmd('coords');local n=0;local old=mini.SetText
mini.SetText=function(...) n=n+1;old(...) end
for i=1,10000 do tick() end
assert(n==0 and mini.shown)
xx=.3;tick();assert(n==1 and mini.text=='30.0, 20.0')
xx='secret';tick();assert(not mini.shown)
xx=.3;tick();assert(mini.shown and n==1)
""")
print("PASS coordinate write suppression, restricted value and visibility recovery")


# Alpha 2.2
load=extra+"""
ms=24;fps=70;reads=0;bagsRead=0;positions=0;zone=1
function GetNetStats() reads=reads+1;return 0,0,0,ms end
C_Container={GetContainerNumFreeSlots=function() bagsRead=bagsRead+1;return 3,0 end}
Minimap=CreateFrame()
WorldMapFrame=CreateFrame();WorldMapFrame:Hide()
C_Map={GetBestMapForUnit=function()return zone end,GetPlayerMapPosition=function() positions=positions+1;return {GetXY=function() return .1,.3 end} end}
"""
boot(load).execute("""
assert(ns.autoStatus()=='AUTO' and timers==1)
cmd('coords');cmd('bags');reads=0;bagsRead=0;positions=0
ms=150;tick();assert(ns.autoStatus()=='AUTO')
tick();assert(ns.autoStatus()=='LIGHT')
for i=1,98 do tick() end
assert(reads==100 and bagsRead==250 and positions==50 and timers==1)
ms=130;for i=1,10 do tick() end;assert(ns.autoStatus()=='LIGHT')
ms=110;tick();tick();assert(ns.autoStatus()=='LIGHT')
tick();assert(ns.autoStatus()=='AUTO')
fps=34;tick();tick();assert(ns.autoStatus()=='LIGHT')
fps=45;tick();tick();tick();assert(ns.autoStatus()=='AUTO')
ms=250;tick();tick();tick();local old=positions;zone=2;tick();assert(positions==old+1)
ms='secret';tick();assert(ns.autoStatus()=='AUTO' and not stats.text:find('ms'))
ms=280;tick();tick();assert(ns.autoStatus()=='LIGHT')
combat=true;fire('PLAYER_REGEN_DISABLED');cmd('optimize off');assert(ns.autoEnabled())
combat=false;fire('PLAYER_REGEN_ENABLED')
cmd('optimize off');assert(ns.autoStatus()=='OFF' and DunningMinimalT1Prefs.optimize==false)
positions=0;bagsRead=0;for i=1,50 do tick() end;assert(positions==50 and bagsRead==250)
cmd('');press('Optimize OFF');assert(ns.autoEnabled() and DunningMinimalT1Prefs.optimize)
cmd('optimize status');cmd('optimize bogus');assert(ns.autoEnabled())
cmd('stock');assert(timers==0 and ns.autoStatus()=='AUTO')
cmd('stock');assert(timers==1);cmd('latency');reads=0
for i=1,100 do tick() end;assert(reads==0 and ns.autoStatus()=='AUTO')
cmd('hud');assert(timers==1);cmd('coords');assert(timers==0)
""")
boot(load+"DunningMinimalT1Prefs={version=1,optimize=false}").execute("""
assert(not ns.autoEnabled());cmd('optimize on');assert(ns.autoEnabled())
cmd('studio');ns.edit('center')
for i=1,100 do ns.edit('x+') end
for i=1,20 do ns.edit('undo');assert(math.abs(stats.point[4]-(1060-i))<1e-7) end
ns.edit('undo');assert(math.abs(stats.point[4]-1040)<1e-7)
for i=1,20 do ns.edit('redo');assert(math.abs(stats.point[4]-(1040+i))<1e-7) end
ns.edit('undo');ns.edit('x-');ns.edit('redo');assert(math.abs(stats.point[4]-1058)<1e-7)
ns.edit('apply');assert(math.abs(stats.point[4]-1058)<1e-7)
""")
boot(load+"DunningMinimalT1Prefs={version=999,optimize=true}").execute("""
cmd('optimize off');assert(DunningMinimalT1Prefs.optimize==true)
""")
print("PASS 2.2 load thresholds, hysteresis, secret data, timer, 50% fewer bag/map calls, zone transition, opt-out, settings isolation, recycled history")


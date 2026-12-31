if not __debug__: raise RuntimeError("Enable assertions")
from pathlib import Path
import zipfile
from lupa.lua51 import LuaRuntime
p=Path("DunningMinimalT1")
def boot(pre=""):
 l=LuaRuntime()
 l.execute("""
 SlashCmdList={};UISpecialFrames={};ns={};timers=0;items={};function print() end
 function GetLocale() return locale or 'koKR' end
 function InCombatLockdown() return combat end
 function issecretvalue(v) return v=='secret' end
 function GetFramerate() return fps or 90 end
 function GetNetStats() return 0,0,0,24 end
 C_AddOns={IsAddOnLoaded=function(s) return s==other end}
 C_Timer={NewTicker=function(n,f) assert(n==3);tick=f;timers=timers+1;return {Cancel=function() timers=timers-1 end} end}
 function CreateFrame(_,name)
 local a={shown=true}
 for k in ('SetSize SetHeight SetPoint SetFrameStrata EnableMouse SetAllPoints SetColorTexture ClearAllPoints'):gmatch('%S+') do a[k]=function() end end
 function a:SetScript(k,f) self[k]=f end
 function a:RegisterEvent(e) fire=function(event,...) self:OnEvent(event,...) end end
 function a:Hide() self.shown=false end
 function a:Show() self.shown=true end
 function a:SetShown(v) self.shown=v end
 function a:IsShown() return self.shown end
 function a:SetText(v) self.text=v end
 function a:CreateTexture() return CreateFrame() end
 function a:CreateFontString() local b=CreateFrame();if self==UIParent then stats=b end;return b end
 if _=='EditBox' then
  exportBox=a
  function a:SetAutoFocus() end
  function a:ClearFocus() self.focus=false end
  function a:SetFocus() self.focus=true end
  function a:HighlightText() self.selected=self.text end
 end
 function a:RegisterForDrag() end
 function a:HookScript(k,fn) self[k]=fn end
 function a:SetPoint(...) self.point={...} end
 if name then _G[name]=a end
 table.insert(items,a);return a end
 UIParent=CreateFrame()
 """+pre)
 for f in (p/'DunningMinimalT1.toc').read_text(encoding='utf-8-sig').splitlines():
  if f.endswith('.lua'): l.execute((p/f).read_text(encoding='utf-8-sig'),'DunningMinimalT1',l.globals().ns)
 opt=p.parent/'DunningMinimalT1_Options'
 if (p/'Loader.lua').exists():
  modules=[]
  for kind in ('Options','Game','Studio','Utility','Diagnostics','Shared','Bags'):
   folder=p.parent/('DunningMinimalT1_'+kind)
   if not folder.exists():continue
   files=[(folder/f).as_posix() for f in (folder/(folder.name+'.toc')).read_text().splitlines() if f.endswith('.lua')]
   modules.append(folder.name+'={'+','.join(repr(f) for f in files)+'}')
  l.execute("local mods={"+','.join(modules)+"};function LoadAddOn(name) for _,f in ipairs(mods[name]) do assert(loadfile(f))(name,{}) end;return true end")
 l.execute("fire('PLAYER_LOGIN');cmd=SlashCmdList.DUNNINGMINIMAL")
 return l
for locale in ['koKR','enUS']:
 boot("locale='"+locale+"'").execute("""
 assert(timers==1 and not DunningMinimalT1Menu and stats.text:find('90'))
 cmd('');assert(DunningMinimalT1Menu.shown)
 local count=#items
 for i=1,100 do cmd('');cmd('');cmd('advanced') end
 assert(#items==count and timers==1)
 for _,b in ipairs(items) do if b.OnClick and b.text:find('FPS') then b:OnClick() end end
 assert(not DunningMinimalT1DB.fps and stats.text=='24 ms')
 cmd('latency');assert(timers==0 and not stats.shown)
 cmd('undo');assert(timers==1);cmd('reset')
 combat=true;fire('PLAYER_REGEN_DISABLED');assert(not DunningMinimalT1Menu.shown)
 cmd('hud');cmd('right');assert(DunningMinimalT1DB.hud and not DunningMinimalT1DB.right)
 cmd('');combat=false;fire('PLAYER_REGEN_ENABLED')
 assert(DunningMinimalT1Menu.shown and timers==0 and DunningMinimalT1DB.right)
 cmd('undo');assert(timers==1 and not DunningMinimalT1DB.right)
 fps='secret';tick();assert(not stats.text:find('secret'))
 GetFramerate=function() error('test') end;tick();assert(timers==1 and stats.text=='24 ms')
 cmd('');cmd('');assert(DunningMinimalT1Menu.shown)
 fire('PLAYER_LOGOUT');assert(timers==0)
 """)
 print(locale,'PASS menu, 100 cycles, click, timer, undo, combat, secret, fault isolation')
for pre in ["other='DunningUI'","other='DunningUI4'","DunningMinimalT1DB={version=99}"]:
 boot(pre).execute("assert(not cmd and timers==0)")
boot("DunningMinimalT1DB={hud='wrong',fps=1}").execute("assert(DunningMinimalT1DB.fps==true and timers==1)")
boot('combat=true').execute("assert(not cmd);combat=false;fire('PLAYER_REGEN_ENABLED');assert(timers==1)")
print("PASS conflicts, future schema, malformed data, combat login")
boot().execute("""
local original=GetFramerate
local n=0
GetFramerate=function() n=n+1;error("broken") end
tick()
combat=true
for i=1,100 do tick() end
assert(n==1 and stats.text=='24 ms')
combat=false
for i=1,1000 do
 tick()
 local expected=i<1 and 1 or i<3 and 2 or i<13 and 3 or 4
 assert(n==expected and timers==1 and stats.text=='24 ms')
end
GetNetStats=nil
for i=1,14 do tick() end
assert(timers==0 and not stats.shown)
GetFramerate=original
combat=true;cmd('retry');assert(timers==0)
combat=false;fire('PLAYER_REGEN_ENABLED')
assert(timers==1 and stats.text:find('90'))
GetNetStats=function() return 0,0,0,39 end
tick();assert(stats.text:find('39 ms'))
for i=1,100 do cmd('retry');cmd('health');assert(timers==1) end
fire('PLAYER_LOGOUT');assert(timers==0)
""")
print('PASS 100 combat + 1000 fault ticks, 4 total FPS calls, 3/6/30 s metric intervals, dual failure, deferred manual recovery')
for value in ['nil','false','0/0','math.huge','-1','"secret"','{}','"90"']:
 boot().execute("""
 local original=GetFramerate
 GetFramerate=function() return """+value+""" end
 tick();assert(stats.text=='24 ms')
 GetFramerate=original
 for i=1,3 do tick();assert(stats.text:find('90')) end
 """)
print('PASS 8 invalid/restricted outputs and recovery')
boot('C_AddOns=nil;IsAddOnLoaded=function() return false end;GetFramerate=nil').execute("""
 assert(cmd and stats.text=='24 ms')
 GetFramerate=function() return 77 end
 tick();assert(stats.text:find('77'))
 for i=1,1000 do
    GetNetStats=function() error("fault") end;tick();assert(not stats.text:find('ms'))
    GetNetStats=function() return 0,0,0,24 end
    for j=1,3 do tick();assert(stats.text:find("24 ms") and timers==1) end
 end
 GetFramerate=function() return 99 end;stats.SetText=function() error('display') end
 tick();assert(timers==0);cmd('');assert(DunningMinimalT1Menu.shown)
""")
print('PASS legacy binding, late FPS API, 1000 separate latency errors and recoveries, renderer isolation')
boot('C_AddOns=nil').execute('assert(not cmd and timers==0)')
boot('C_AddOns.IsAddOnLoaded=error').execute('assert(not cmd and timers==0)')
print('PASS missing/throwing addon detection fails closed')
l=boot()
l.execute("""
cmd('right');tick();tick();assert(not ns.snapshot());tick()
assert(ns.snapshot().right)
cmd('right');tick();assert(ns.snapshot().right and not DunningMinimalT1DB.right)
cmd('restore');assert(DunningMinimalT1DB.right)
GetFramerate=nil;tick();assert(DunningMinimalT1History.MISSING==1)
fire("PLAYER_LOGOUT")
""")
def encode(v):
 if isinstance(v,str):return repr(v)
 if isinstance(v,bool):return str(v).lower()
 if isinstance(v,(int,float)):return str(v)
 return '{'+','.join(k+'='+encode(x) for k,x in v.items())+'}'
saved=encode(l.globals().DunningMinimalT1History)
boot("DunningMinimalT1History="+saved+";DunningMinimalT1DB={version=1,right='invalid'}").execute("""
assert(DunningMinimalT1DB.right and DunningMinimalT1History.ROLLBACK==1 and DunningMinimalT1History.MISSING==1)
cmd('report')
""")
print('PASS snapshot after 3 updates, manual restore, fresh Lua session counters and corrupt settings rollback')
boot().execute("""
tick();tick();tick()
stats.SetPoint=function() error('anchor changed') end
cmd('right')
assert(not DunningMinimalT1DB.right and timers==0)
assert(DunningMinimalT1History.ROLLBACK==1 and DunningMinimalT1History.Display==1)
cmd('');assert(DunningMinimalT1Menu.shown)
""")
boot('DunningMinimalT1History={version=3}').execute("assert(not cmd and DunningMinimalT1History.version==3)")
boot("DunningMinimalT1History={good={version=1},ERROR='bad'}").execute("assert(not ns.snapshot() and DunningMinimalT1History.ERROR==0)")
print("PASS failed settings application, isolation, future history preservation, invalid snapshot rejection")
for toc,expected in [(120107,'TARGET'),(130000,'UNTESTED')]:
 boot("log='';function print(...) for _,v in ipairs({...}) do log=log..tostring(v) end end; function GetBuildInfo() return 'test','71586','date',"+str(toc)+" end").execute("cmd('report');assert(log:find('"+expected+"') and log:find('C_AddOns.IsAddOnLoaded'))")
boot("C_Timer=nil").execute("assert(timers==0 and DunningMinimalT1History.Display==1);cmd('');assert(DunningMinimalT1Menu.shown)")
boot("issecretvalue=nil").execute("assert(not cmd and timers==0)")
boot("C_AddOns='changed';IsAddOnLoaded=function() return false end").execute("assert(cmd and timers==1)")
boot("GetLocale=nil").execute("assert(cmd);cmd('report')")
print("PASS target and hypothetical expansion, missing ticker, secret detector, namespace change, missing locale")
boot("DunningMinimalT1DB={version=1,hud=true,fps=true,latency=false,right=true,advanced=true}").execute("""
assert(DunningMinimalT1DB.version==3 and DunningMinimalT1DB.right and not DunningMinimalT1DB.safe and not DunningMinimalT1DB.latency and DunningMinimalT1History.MIGRATE==1)
cmd('diag');assert(DunningMinimalT1Health.shown)
local n=#items
for i=1,100 do cmd('diag');assert(#items==n) end
cmd('safe');assert(timers==0 and not stats.shown)
cmd('safe');assert(timers==1)
local old=C_Timer
C_Timer=nil;cmd('restart');assert(timers==0 and table.concat(ns.api.impact()):find("Display / clock"))
C_Timer=old;cmd('restart');assert(timers==1 and stats.shown)
for i=1,1000 do
 cmd('restart');assert(timers==1)
 cmd('right');local r=DunningMinimalT1DB.right;cmd('restore')
 if not ns.snapshot() then for j=1,3 do tick() end end
 cmd('right');cmd('restore');assert(DunningMinimalT1DB.right==ns.snapshot().right)
 combat=true;fire('PLAYER_REGEN_DISABLED');cmd('restart');cmd('right')
 assert(DunningMinimalT1DB.right==ns.snapshot().right)
 combat=false;fire('PLAYER_REGEN_ENABLED');assert(DunningMinimalT1DB.right~=ns.snapshot().right and timers==1)
end
for i=1,10000 do cmd('hud');assert(timers==0);cmd('hud');assert(timers==1) end
fire('PLAYER_LOGOUT');assert(timers==0)
""")
print('PASS v1 migration, dashboard, safe mode, clock recovery, 1000 restart/restore/combat cycles, 10000 ticker cycles')
boot().execute("""
local real=GetFramerate
for i=1,1000 do
 GetFramerate=nil;assert(table.concat(ns.api.impact()):find('Display / fps'))
 tick();assert(stats.text=='24 ms')
 GetFramerate=real
 for j=1,3 do tick() end
 assert(stats.text:find('90'))
end
local count=0
GetFramerate=function() count=count+1;error('test') end
for i=1,10000 do tick() end
assert(count==4 and stats.text=='24 ms')
for i=1,10000 do
 local v,reason=ns.api.read("fps");assert(not v and reason=="ERROR")
end
GetFramerate=function() return {} end
for i=1,10000 do
 local v,reason=ns.api.read("fps");assert(not v and reason=="INVALID")
end
""")
print('PASS 1000 API changes, 10000 blocked-loop ticks, 10000 thrown errors, 10000 invalid values')
for i,pre in enumerate(['','GetFramerate=nil','GetNetStats=nil','C_Timer=nil','GetLocale=nil','C_AddOns=nil;IsAddOnLoaded=function() return false end','GetNetStats=function() return {} end','GetFramerate=function() return "secret" end','GetFramerate=function() error("boom") end','GetFramerate=nil;GetNetStats=nil']):
 boot("function GetBuildInfo() return 'mock','99999','-',"+str(130000+i)+" end;"+pre).execute("assert(cmd);cmd('report');cmd('diag');assert(DunningMinimalT1Health.shown and timers<=1);fire('PLAYER_LOGOUT');assert(timers==0)")
print("PASS 10 hypothetical client configurations")
boot("function GetCVar() return '1' end;function UpdateAddOnCPUUsage() end;function GetAddOnCPUUsage() return 21 end;function UpdateAddOnMemoryUsage() end;function GetAddOnMemoryUsage() return 54 end").execute("""
assert(ns.api.perf():find('63.0 ms (3/8)',1,true) and ns.api.perf():find('162.0 KB (3/8)',1,true))
GetCVar=function() return '0' end;assert(ns.api.perf():find('CPU  N/A'))
""")
boot("DunningMinimalT1History={version=1,paths={addons='IsAddOnLoaded'}}").execute("assert(table.concat(ns.api.impact()):find('IsAddOnLoaded > C_AddOns.IsAddOnLoaded'))")
print('PASS mock CPU and RAM, disabled profiler, cross-session binding change')
boot("InCombatLockdown=nil").execute("assert(not cmd and timers==0)")
boot("DunningMinimalT1DB={version=2,safe=true,advanced=false,hud=true,right=false,latency=true,fps=true}").execute("""
assert(timers==0 and not stats)
cmd('diag');assert(DunningMinimalT1Health.shown)
cmd('');assert(not DunningMinimalT1Health.shown and DunningMinimalT1Menu.shown)
cmd('safe');assert(timers==1)
""")
print('PASS guard absence, persistent safe boot and menu switch')
boot("function GetBuildInfo() return '12.1.7','71586','x',120107 end; function debugprofilestop() counter=(counter or 0)+1;return counter/4 end").execute("""
cmd('profile');cmd('right');tick();cmd('profile')
cmd('diag');cmd('export')
assert(exportBox.focus and exportBox.selected:find('HUD=1/0.2500') and exportBox.selected:find('120107/71586'))
assert(exportBox.selected:find('Display=') and not DunningMinimalT1Health.shown)
local n=#items
for i=1,200 do cmd('export');assert(exportBox.selected==ns.summary()) end
assert(#items==n)
combat=true;fire('PLAYER_REGEN_DISABLED');cmd('export')
assert(not exportBox.focus and not exportBox.shown)
""")
print("PASS timing opt-in, build tag, export 200 times, combat closes export")
boot("C_Timer.NewTicker=function(n,fn) timers=timers+1;tick=fn;return {Cancel=function() error('cannot cancel') end} end").execute("""
local stale=tick
cmd('restart');assert(DunningMinimalT1History.CANCEL==1)
local n=0
GetFramerate=function() n=n+1;return 9 end
for i=1,100 do cmd('restart');stale() end
assert(n==0 and timers==1 and not stats.shown)
cmd('');assert(DunningMinimalT1Menu.shown)
""")
print("PASS failed cancellation: old callbacks inert, no timer duplication, reload needed")
boot().execute("""
local stale=tick;cmd('restart')
local n=0
GetFramerate=function() n=n+1;return 22 end
stale();assert(n==0)
tick();assert(n==1)
local secret=issecretvalue
issecretvalue=function() error('bad guard') end
tick();assert(not stats.shown)
issecretvalue=secret
tick();assert(stats.shown)
combat=true;fire('PLAYER_REGEN_DISABLED')
cmd('restart');cmd('right')
GetNetStats=nil
GetFramerate=function() error("private player name") end
for i=1,100 do tick() end
combat=false;fire('PLAYER_REGEN_ENABLED')
for i=1,20 do tick() end
assert(timers==0 and not stats.shown and not ns.summary():find("private player name"))
GetFramerate=function() return 90 end
GetNetStats=function() return 1,2,3,55 end
cmd("restart");tick();tick();tick()
assert(timers==1 and stats.text:find("55 ms") and ns.snapshot().right)
DunningMinimalT1History.good.right='broken';assert(not ns.snapshot())
cmd("restore");assert(DunningMinimalT1DB.right)
""")
print('PASS stale callback isolation, combined faults, secret guard failure, recovery, export redaction, corrupt live snapshot')
l=boot()
print('Lua heap KiB after GC, warmup and 4 x 25200 ticks:',l.execute("""
local function heap() collectgarbage('collect');return collectgarbage('count') end
for i=1,2000 do tick() end
local n=#items
local base=heap()
local result=string.format('%.2f',base)
for j=1,4 do
 for i=1,25200 do tick() end
 local value=heap()
 assert(value-base<16 and timers==1 and #items==n)
 result=result..string.format(' %.2f',value)
end
fire("PLAYER_LOGOUT");assert(timers==0)
return result
"""))
print("PASS 100800 ticks (84 simulated hours), max allowed retained growth under 16 KiB, fixed frame and timer counts")
l=boot("function GetBuildInfo() return '12.1.7','71586','x',120107 end")
l.execute("""
cmd('snapshot')
assert(exportBox.selected==ns.api.snapshot())
assert(exportBox.selected:find('DM1;120107/71586;')==1)
local before=exportBox.selected
GetNetStats=function() error('must not call') end
assert(ns.api.snapshot()==before)
GetNetStats=false;GetFramerate=nil
cmd('snapshot')
assert(exportBox.selected:find('GetNetStats=other') and exportBox.selected:find('GetFramerate=absent'))
combat=true;fire('PLAYER_REGEN_DISABLED');cmd('snapshot');assert(not exportBox.shown)
""")
print("PASS deterministic API inventory, function type changes, missing function, combat guard")
for lang in 'koKR enUS enGB esES esMX deDE frFR itIT ptBR ruRU zhCN zhTW'.split():
 boot("locale='"+lang+"'").execute("""
 cmd('');cmd('advanced')
 local count=0
 for _,b in ipairs(items) do
  if b.OnClick and b.shown then assert(b.text and #b.text>0);count=count+1 end
 end
 assert(count>=20)
 for _,b in ipairs(items) do if b.text==ns.labels.stock then b:OnClick();break end end
 assert(DunningMinimalT1DB.stock and timers==0)
 cmd("stock");assert(timers==1)
 """)
print("PASS 12 locale environments, menu bindings, one-click stock and return")
vendor="""
function GetBuildInfo() return "12.1.7","71586","x",120107 end
MerchantFrame=CreateFrame()
sales=0;repairs=0;money=1000;price=100;shift=false
function IsShiftKeyDown() return shift end
C_MerchantFrame={SellAllJunkItems=function() sales=sales+1 end,IsSellAllJunkEnabled=function() return true end}
function GetMoney() return money end
function CanMerchantRepair() return true end
function GetRepairAllCost() return price,true end
function RepairAllItems(guild) assert(guild==false);repairs=repairs+1 end
function visit() fire("MERCHANT_SHOW");fire("MERCHANT_SHOW");fire("MERCHANT_CLOSED") end
"""
boot(vendor).execute("""
visit();assert(sales==0 and repairs==0)
cmd('sell');cmd('repair')
for i=1,1000 do visit();assert(sales==i and repairs==i) end
shift=true;visit();shift=false;combat=true;visit();combat=false;fire("PLAYER_REGEN_ENABLED")
other="Leatrix_Plus";visit();other=nil
cmd("safe");visit();cmd("safe");cmd("stock");visit();cmd("stock")
assert(sales==1000 and repairs==1000)
money=1;visit();price="secret";visit();price=0;visit()
assert(repairs==1000 and sales==1003)
C_MerchantFrame.SellAllJunkItems=function() sales=sales+1;error("vendor") end
price=1;visit();cmd('retry');cmd('restart')
assert(repairs==1001 and sales==1004)
""")
print("PASS vendor 1000 double events, Shift/combat/stock/safe/conflict, hidden cost, insufficient money, no retry")
boot().execute("""
local function cap(a)
 return {alpha=a,GetAlpha=function(s) return s.alpha end,SetAlpha=function(s,n) s.alpha=n end}
end
function hooksecurefunc(o,key,fn)
 local prev=o[key];o[key]=function(...) prev(...);fn(...) end
end
local a,b=cap(0.7),cap(1)
MainActionBar={EndCaps={LeftEndCap=a,RightEndCap=b}}
cmd('gryphon');assert(a.alpha==0 and b.alpha==0)
for i=1,400 do a:SetAlpha(1);b:SetAlpha(.5);assert(a.alpha==0 and b.alpha==0) end
combat=true;a:SetAlpha(1);assert(a.alpha==1);combat=false;fire("PLAYER_REGEN_ENABLED");assert(a.alpha==0)
cmd("stock");assert(a.alpha==.7 and b.alpha==1)
cmd('stock');other='Bartender4';fire('ADDON_LOADED','Bartender4');assert(a.alpha==.7 and b.alpha==1)
other=nil;MainActionBar=nil;MainMenuBar={LeftEndCap=a,RightEndCap=b};fire("PLAYER_ENTERING_WORLD")
assert(a.alpha==0 and b.alpha==0);cmd("gryphon");assert(a.alpha==.7 and b.alpha==1)
""")
print("PASS gryphons nested/direct, 400 resets, combat, Bartender4 conflict and original alpha restoration")
l=boot()
l.execute('''targets={"CharacterFrame","PlayerSpellsFrame","ProfessionsFrame","ProfessionsCustomerOrdersFrame",
 "QuestFrame","GossipFrame","MerchantFrame","BankFrame","AuctionHouseFrame","MailFrame",
 "AchievementFrame","CollectionsJournal","FriendsFrame","CommunitiesFrame","TradeFrame",
 "DressUpFrame","InspectFrame","PVEFrame","EncounterJournal","TabardFrame","GuildBankFrame","ClassTrainerFrame"}''')
l.execute("""
UIParent.GetEffectiveScale=function() return 1 end
UIParent.GetWidth=function() return 1920 end
UIParent.GetHeight=function() return 1080 end
function frame()
 local f=CreateFrame()
 f.GetEffectiveScale=UIParent.GetEffectiveScale;f.GetCenter=function() return 960,540 end
 f.GetWidth=function() return 400 end;f.GetHeight=function() return 300 end
 f.GetNumPoints=function() return 1 end;f.GetPoint=function() return "TOP",UIParent,"TOP",0,-10 end
 return f
end
x=0;y=0;GetCursorPosition=function() return x,y end
IsShiftKeyDown=function() return shift end
for _,k in ipairs(targets) do _G[k]=frame() end
for _,k in ipairs({"PlayerFrame","TargetFrame","Minimap","MainActionBar","WorldMapFrame","ContainerFrame1","SettingsPanel","StaticPopup1"}) do _G[k]=frame() end
cmd('move')
local grips={}
for _,v in ipairs(items) do if v.OnDragStart then grips[#grips+1]=v end end
assert(#grips==22,#grips)
for i,g in ipairs(grips) do
 assert(g.panel==_G[targets[i]])
 x=0;y=0;g:OnDragStart();x=100;y=80;g:OnUpdate();g:OnDragStop()
 local f=g.panel;assert(f.point[4]==100 and f.point[5]==80)
 f.point=nil;f:OnShow();assert(f.point[4]==100)
 shift=true;g:OnMouseUp("RightButton");shift=false;assert(f.point[1]=="TOP")
end
local g=grips[1]
g:OnDragStart();x=9999;y=-9999;g:OnUpdate();assert(g.panel.point[4]==760 and g.panel.point[5]==-390)
combat=true;fire("PLAYER_REGEN_DISABLED");assert(not g.OnUpdate)
shift=true;g:OnMouseUp("RightButton");shift=false;assert(DunningMinimalT1Positions[g.key])
g:OnDragStart();assert(not g.OnUpdate)
combat=false;fire("PLAYER_REGEN_ENABLED")
cmd('stock');assert(not g.shown and g.panel.point[1]=='TOP')
cmd('stock');assert(g.shown and g.panel.point[4]==760)
other='MoveAny';fire('ADDON_LOADED','MoveAny');assert(not g.shown)
other=nil;fire('PLAYER_REGEN_ENABLED')
DunningMinimalT1Positions[g.key]={x="bad"};g.panel:OnShow();assert(not DunningMinimalT1Positions[g.key])
cmd('positions');assert(not next(DunningMinimalT1Positions))
CharacterFrame=frame();fire('ADDON_LOADED','ReplacedFrame')
local latest
for _,o in ipairs(items) do if o.panel==CharacterFrame then latest=o end end
assert(latest and latest.shown and not g.shown)
g:OnDragStart();assert(not g.OnUpdate)
""")
print("PASS 22 frames, 8 exclusions, drag, reset, bounds, conflict, stock and corrupted positions")
boot().execute("""
local create=CreateFrame
Minimap=create();WorldMapFrame=create()
local cur=1
WorldMapFrame.GetMapID=function() return cur end
function Minimap:CreateFontString() mini=create();return mini end
function WorldMapFrame:CreateFontString() world=create();return world end
local a,b=.123,.456
C_Map={GetBestMapForUnit=function() return 1 end,GetPlayerMapPosition=function() return {GetXY=function() return a,b end} end}
C_Container={GetContainerNumFreeSlots=function(i) return 2,0 end}
cmd("bags");assert(stats.text:find("10"))
cmd("coords");assert(timers==1 and mini.text=="12.3, 45.6" and world.text==mini.text)
cur=2;tick();assert(not world.shown and mini.shown)
a="secret";tick();assert(not mini.shown)
a=.1;tick();assert(mini.shown)
combat=true;fire("PLAYER_REGEN_DISABLED");assert(not mini.shown)
combat=false;fire("PLAYER_REGEN_ENABLED")
cmd('stock');assert(timers==0 and not mini.shown and not stats.shown)
cmd('stock');assert(timers==1)
cmd('url');fire('CHAT_MSG_PARTY','go https://example.org/abc?x=42.')
cmd('links');assert(exportBox.selected=='https://example.org/abc?x=42')
fire('CHAT_MSG_GUILD','secret');assert(ns.lastURL()==exportBox.selected)
assert(not ns.summary():find('example.org',1,true))
cmd('url');assert(not ns.lastURL())
cmd("stock");assert(timers==0)
""")
print("PASS maps, restricted values, chat URL copy, bag count and shared timer shutdown")
full=vendor+"""
local callbacks={}
function C_Timer.NewTicker(n,fn)
 assert(n==3)
 timers=timers+1
 local t={}
 callbacks[t]=fn
 function t:Cancel() assert(callbacks[self]);timers=timers-1;callbacks[self]=nil end
 return t
end
function pulse() for k,v in pairs(callbacks) do v() end end
Minimap=CreateFrame();WorldMapFrame=CreateFrame()
WorldMapFrame.GetMapID=function() return 2 end
C_Map={GetBestMapForUnit=function() return 2 end,GetPlayerMapPosition=function() return {GetXY=function() return .32,.49 end} end}
C_Container={GetContainerNumFreeSlots=function() return 5,0 end}
CharacterFrame=CreateFrame()
CharacterFrame.IsProtected=function() return true end
CharacterFrame.GetCenter=function() error('protected') end
local function cap()
 return {a=1,SetAlpha=function(o,v)o.a=v end,GetAlpha=function(o)return o.a end}
end
MainActionBar={EndCaps={LeftEndCap=cap(),RightEndCap=cap()}}
"""
l=boot(full)
print("Full feature simulation KiB after GC:",l.execute("""
for _,key in ipairs({'sell','repair','gryphon','move','coords','url','bags','advanced'}) do cmd(key) end
cmd('');cmd('')
assert(timers==1 and stats.text:find('25'))
for _,o in ipairs(items) do assert(o.panel~=CharacterFrame) end
local cap=MainActionBar.EndCaps.LeftEndCap
for i=1,500 do
 assert(cap.a==0)
 cmd("stock");assert(timers==0 and cap.a==1)
 visit();fire("CHAT_MSG_PARTY","https://example.org");assert(not ns.lastURL())
 cmd("stock");visit();assert(sales==i and repairs==i and timers==1)
 combat=true;fire("PLAYER_REGEN_DISABLED");visit();fire("MERCHANT_CLOSED")
 combat=false;fire("PLAYER_REGEN_ENABLED")
 assert(sales==i and repairs==i)
end
for i=1,1000 do pulse() end
collectgarbage("collect")
local before=collectgarbage("count")
local count=#items
for i=1,100800 do
 pulse()
 if i%100==0 then fire("CHAT_MSG_GUILD","https://example.org/info") end
end
collectgarbage("collect")
local after=collectgarbage("count")
assert(after-before<16 and #items==count and timers==1)
local cfg,faults=ns.state();assert(not next(faults))
assert(ns.snapshot().sell and ns.snapshot().repair)
cmd("sell");cmd("repair");cmd("restore");visit()
assert(sales==500 and repairs==500)
fire("PLAYER_LOGOUT");assert(timers==0)
return before,after
"""))
print("PASS 500 stock/restore + combat cycles, protected frame exclusion, 100800 shared ticks, stable frames, no automatic spending re-enable")
boot(vendor+"DunningMinimalT1DB={version=2,hud=true,advanced=false,fps=true,latency=true,right=true,safe=false,sell=true,repair=true}").execute("""
visit();assert(DunningMinimalT1DB.version==3 and DunningMinimalT1DB.right and sales==0 and repairs==0)
""")
boot(vendor+"DunningMinimalT1DB={version=3,sell=true,repair=true}").execute("""
visit();assert(sales==0 and repairs==0)
""")
print("PASS migration of P6 and malformed data without activating vendor spending")

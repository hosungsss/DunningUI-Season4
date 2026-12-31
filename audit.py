from pathlib import Path
from lupa.lua51 import LuaRuntime
import sys
source=Path(__file__).with_name('test_alpha1.py').read_text(encoding="utf8")
exec(source.split("for locale in")[0].replace("fire('PLAYER_LOGIN');cmd=", "if fire then fire('PLAYER_LOGIN') end;cmd="))
if "--baseline" in sys.argv:p=Path(sys.argv[sys.argv.index("--baseline")+1])
vendor=source.split('vendor="""')[1].split('"""')[0]
checks=[]
def case(name,code,pre=''):
 try:
  l=boot(pre)
  l.execute(code)
  print("PASS",name)
 except Exception as ex:
  checks.append(name)
  print("FAIL",name,str(ex).splitlines()[0])
case("missing frame factory", "assert(not cmd and timers==0)", "CreateFrame=nil")
case("register event failure", "assert(not cmd and timers==0)", "local old=CreateFrame;CreateFrame=function(...) local f=old(...);f.RegisterEvent=function() error('event gone') end;return f end")
case("broken namespace report","C_AddOns=setmetatable({},{__index=function() error('removed') end});cmd('report');cmd('stock');assert(timers==0)")
case("invalid locale","cmd('');assert(DunningMinimalT1Menu.shown)","GetLocale=function() return {} end")
case("export cleanup failure", "cmd('export');exportBox.ClearFocus=function() error('gone') end;cmd('stock');assert(timers==0 and not exportBox.shown)")
case("restricted slash msg","cmd({});assert(timers==1)")
case("partial export widget","local create=CreateFrame;CreateFrame=function(...) local f=create(...);f.SetAutoFocus=nil;return f end;cmd('export');cmd('reset');assert(timers==1)")
case("partial menu retry","local create=CreateFrame;local first=true;CreateFrame=function(...) local f=create(...);if first then first=false;f.SetSize=function() error('once') end end;return f end;cmd('');cmd('restart');cmd('');assert((DunningMinimalT1Menu2 or DunningMinimalT1Menu).shown)")
case("safe menu fault rollback","cmd('sell');cmd('');DunningMinimalT1Menu.SetHeight=function() error('render') end;cmd('stock');visit();assert(sales==0 and timers==0 and DunningMinimalT1DB.stock)",vendor)
case("privacy restore","cmd('url');tick();tick();tick();cmd('url');cmd('restore');assert(not DunningMinimalT1DB.url)")
case("queued opt out","cmd('sell');tick();tick();tick();combat=true;cmd('sell');cmd('restore');combat=false;fire('PLAYER_REGEN_ENABLED');visit();assert(sales==0)",vendor)
case("damaged live counters","DunningMinimalT1History.ERROR=0/0;DunningMinimalT1History.RESTART={};cmd('report');cmd('restart');assert(DunningMinimalT1History.RESTART==1)")
case("unknown settings safe stop","assert(not cmd and timers==0 and DunningMinimalT1DB.version==5)","DunningMinimalT1DB={version=5}")
case("schema 4 session isolation","assert(cmd and timers==1 and ns.futureDB);cmd('reset');assert(DunningMinimalT1DB==old and old.version==4 and not old.hud)","DunningMinimalT1DB={version=4};old=DunningMinimalT1DB")
case("timer invalid handle","C_Timer.NewTicker=function() timers=timers+1;return {} end;cmd('restart');for i=1,30 do cmd('restart') end;assert(timers<=1)")
case("map cleanup failure","""Minimap=CreateFrame();function Minimap:CreateFontString() mini=CreateFrame();return mini end
C_Map={GetBestMapForUnit=function() return 1 end,GetPlayerMapPosition=function() return {GetXY=function() return .5,.5 end} end}
cmd('coords');mini.Hide=function() error("hide") end;cmd('stock');assert(timers==0)""")
case("map malformed vector","""C_Map={GetBestMapForUnit=function() return 1 end,GetPlayerMapPosition=function() return 42 end};cmd('coords')
local cfg,faults=ns.state();assert(cfg.coords and not faults.Coordinates)""")
case("map late conflict","cmd('coords');other='TomTom';fire('ADDON_LOADED','TomTom');assert(timers==1)")
case("bag permanent failure","""local calls=0;C_Container={GetContainerNumFreeSlots=function() calls=calls+1;error('bags') end};cmd('bags');for i=1,500 do tick() end;assert(calls<=4 and stats.shown)""")
case("link token boundary","cmd('url');fire('CHAT_MSG_SAY','xhttps://example.org');assert(not ns.lastURL())")
case("privacy URL focus","cmd('url');fire('CHAT_MSG_SAY','https://example.org');cmd('links');cmd('diag');assert(not exportBox.shown and not exportBox.focus)")
case("merchant actuation error","C_MerchantFrame.IsSellAllJunkEnabled=function() return 'secret' end;cmd('sell');visit();assert(sales==0)",vendor)
case("secret chat","cmd('url');fire('CHAT_MSG_SAY','secret');assert(not ns.lastURL())")
case("unreadable shift drag","""IsShiftKeyDown=function() return 'secret' end;assert(ns.api.restricted(IsShiftKeyDown()))""")
case("late addon and combat","cmd('move');combat=true;fire('PLAYER_REGEN_DISABLED');other='MoveAny';fire('ADDON_LOADED','MoveAny');combat=false;fire('PLAYER_REGEN_ENABLED');assert(ns.conflict('move')=='MoveAny')")
case("dashboard partial rebuild","local raw=CreateFrame;local once=true;CreateFrame=function(...) local f=raw(...);if once then once=false;f.SetSize=function() error('first') end end;return f end;cmd('diag');cmd('diag');assert((DunningMinimalT1Health2 or DunningMinimalT1Health).shown and (DunningMinimalT1Health2 or DunningMinimalT1Health).SetSize)")
case("latency secret on bag count","C_Container={GetContainerNumFreeSlots=function() return 'secret',0 end};cmd('bags');tick();assert(stats.shown and not stats.text:find('secret'))")
case("menu report while faulted","cmd('');local r=stats.SetText;stats.SetText=error;fps=(fps or 90)+1;tick();assert(not stats.shown);stats.SetText=r;cmd('restart');assert(stats.shown and timers==1)")
case("safe mode privacy","cmd('url');fire('CHAT_MSG_SAY','https://example.org');cmd('links');cmd('safe');assert(not ns.lastURL() and not exportBox.shown)")
case("clock blocked merchant","cmd('repair');GetRepairAllCost=function() return 100.1,true end;visit();assert(repairs==0)",vendor)
case("optional event failure","cmd('url');fire('CHAT_MSG_SAY','https://ok.example');assert(ns.lastURL())","local raw=CreateFrame;CreateFrame=function(...) local f=raw(...);local add=f.RegisterEvent;f.RegisterEvent=function(s,k) if k=='CHAT_MSG_CHANNEL' then error('unsupported') else add(s,k) end end;return f end")
case("deferred cap restoration","""local cap={v=.8,GetAlpha=function(o)return o.v end,SetAlpha=function(o,v) o.v=v end}
MainActionBar={LeftEndCap=cap};cmd('gryphon');assert(cap.v==0)
local set=cap.SetAlpha;cap.SetAlpha=error;cmd('stock');cap.SetAlpha=set;fire('PLAYER_REGEN_ENABLED');assert(cap.v==.8)""")
case("stale conflict status","cmd('coords');other='TomTom';fire('ADDON_LOADED','TomTom');assert(timers==1);other=nil;fire('PLAYER_REGEN_ENABLED');assert(timers==1)")
case("window isolation","""local first=CreateFrame();first.IsForbidden=error;CharacterFrame=first
MailFrame=CreateFrame();local f=MailFrame;f.GetCenter=function()return 1,1 end;f.GetEffectiveScale=function()return 1 end;f.GetNumPoints=function()return 1 end
cmd('move');local found=false;for _,o in ipairs(items) do if o.panel==MailFrame then found=true end end;assert(found)""")
case("future schema history","assert(not cmd and DunningMinimalT1History.version==77)","DunningMinimalT1History={version=77}")
print('Failures:',len(checks))
if checks and '--baseline' not in sys.argv:sys.exit(1)

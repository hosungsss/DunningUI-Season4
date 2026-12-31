from pathlib import Path
if not __debug__:raise RuntimeError("assertions required")
s=Path(__file__).with_name("game_test.py").read_text(encoding="utf-8-sig")
exec(s.split('def check(code')[0])
env=base+"""
function GetSpecialization() return 1 end
function GetSpecializationInfo() return specID or 104 end
function heap() collectgarbage('collect');return collectgarbage('count') end
"""
def test(body,prelude=''):
 l=boot(env+prelude)
 l.execute("p=ns.profiles;assert(not ns.optionsReady and DunningMinimalT133Bridge==nil and timers==1)")
 l.execute(body)
 return l
test("""
cmd('studio');assert(ns.studioReady and not ns.gameReady and not ns.optionsReady)
cmd('game');assert(ns.gameReady and not ns.optionsReady and not DunningStudio2.shown)
cmd('');assert(ns.optionsReady and DunningMinimalT1Menu.shown and not DunningGamePanel1.shown)
""")
test("""
local loader=LoadAddOn
LoadAddOn=nil;cmd('');assert(not ns.optionsReady and not DunningMinimalT1Menu)
LoadAddOn=function() DunningMinimalT133Bridge.game={};error('partial') end
cmd('game');tick();assert(not DunningMinimalT133Bridge and not ns.optionsReady and timers==1)
LoadAddOn=loader;combat=true;cmd('');assert(not ns.optionsReady);combat=false
fire('PLAYER_REGEN_ENABLED');assert(DunningMinimalT1Menu.shown and not DunningMinimalT133Bridge)
cmd('stock');assert(timers==0)
""")
test("""
local get=GetFramerate;GetFramerate=nil;cmd('latency')
for i=1,15 do tick() end
assert(timers==0 and not stats.shown)
GetFramerate=get;combat=true;fire('ADDON_LOADED','Map');assert(timers==0)
combat=false;fire('PLAYER_REGEN_ENABLED')
assert(timers==1 and stats.shown and DunningMinimalT1History.REBIND==1)
for i=1,1000 do fire('ADDON_LOADED','Map');assert(timers==1) end
""")
test("""
Minimap=CreateFrame()
function Minimap:CreateFontString() mini=CreateFrame();return mini end
C_Map={GetBestMapForUnit=function()return 1 end,GetPlayerMapPosition=function()return {GetXY=function()return .2,.2 end}end}
cmd('coords')
local hud,map=stats.SetText,mini.Show
stats.SetText=error;mini.Show=error;fps=101;tick()
assert(timers==0 and #calls==2)
for _,n in ipairs({3,9,30}) do pop(n);pop(n) end
assert(DunningMinimalT1DB.safe and DunningMinimalT1History.SAFETY==1 and #calls==0)
stats.SetText=hud;mini.Show=map
cmd('safe');cmd('restart');assert(timers==1 and stats.shown and mini.shown and not ns.coreState('Display'))
""")
test("""
stats.SetText=error;fps=72;tick();assert(ns.coreState('Display')=='ISOLATED' and not DunningMinimalT1DB.safe)
""","C_Timer.After=function()return false end")
print('PASS Core 5.0 loader errors, missing metrics rebind, dual isolation to safe mode, restart and rejected retries')
test("""
assert(p.action('save','Bear',true))
cmd('right');cmd('theme heritage')
assert(p.action('save','Heal',false))
local code=p.action('export','Heal',false)
assert(p.action('import','Copy',true,code))
assert(p.action('rename','Copy',true,'Resto'))
assert(p.action('copy','Resto',true,'Alt'))
assert(not p.action('import','bad',false,'DU24:111111111:Modern()'))
assert(not p.action('import','bad',false,'DU24:100000000:Modern'))
assert(not p.action('delete','Alt',true,'wrong') and p.action('delete','Alt',true,'Alt'))
assert(p.action('bind','Bear',true))
combat=true;fire('PLAYER_SPECIALIZATION_CHANGED','player');assert(DunningMinimalT1DB.right)
combat=false;fire('PLAYER_REGEN_ENABLED');assert(not DunningMinimalT1DB.right and ns.themeName()=='Modern')
assert(p.action('backup','',false) and DunningMinimalT1DB.right)
assert(not DunningMinimalT1DB.sell and not DunningMinimalT1DB.repair and not DunningMinimalT1DB.url)
cmd('profiles');assert(DunningProfilePanel.shown)
cmd('compat');assert(DunningCompatPanel.shown and not DunningProfilePanel.shown)
combat=true;fire('PLAYER_REGEN_DISABLED');assert(not DunningCompatPanel.shown)
""")
test("assert(not p.action('save','test',false) and DunningLocal24T1.version==99)","DunningLocal24T1={version=99}")
test("""
cmd('find volume');assert(DunningGamePanel1.shown)
local master=ns.game.by.Sound_MasterVolume
press('* '..ns.color()..master.group..'|r   '..master.label..'    0%');assert(p.db.stars.Sound_MasterVolume)
press('Favorites');press('+');press('Apply (1)');press('Confirm (1)')
assert(#p.db.recent==1 and vals.Sound_MasterVolume=='0.1')
press('Recent');cmd('diag');assert(DunningMinimalT1Health.shown)
UpdateAddOnMemoryUsage=function() end;local n=0;GetAddOnMemoryUsage=function() n=n+1;return 42 end
for i=1,30 do tick() end;assert(n>0)
DunningMinimalT1Health:Hide();local last=n;for i=1,30 do tick() end;assert(n==last and timers==1)
cmd('studio');ns.edit('spacing');ns.edit('spread');ns.edit('fit');ns.edit('apply')
local view=DunningMinimalT1Layouts.views['1920x1080']
assert(view.hud.x==.25 and view.mini.x==.5 and view.world.x==.75)
cmd('');press('Defaults');assert(not DunningMinimalT1DB.stock)
""")
test("""
cmd('game');assert(not ns.game.stage('autoLootDefault',1) and writes==0 and DunningMinimalT1History.BUILD==1)
""","function GetBuildInfo()return '13','999','',130000 end")
test("""
zone='party';keystone=true;fire('CHALLENGE_MODE_START');assert(ns.scene()=='KEY')
zone='raid';fire('ZONE_CHANGED_NEW_AREA');assert(ns.scene()=='RAID')
ms=250;tick();tick();local n=0
for i=1,30 do tick();if ns.deferMap() then n=n+1 end end;assert(n==20)
zone='pvp';fire('PLAYER_ENTERING_WORLD');assert(ns.scene()=='PVP')
zone='none';function IsResting() return true end;fire('PLAYER_UPDATE_RESTING');assert(ns.scene()=='REST')
cmd('optimize off');assert(not ns.deferMap())
""")
print('PASS allowlisted profile fields, scopes, strict import, spec deferral, UI, search, history, bookmarks, diagnostics, Studio, build guard, context')
test("""
local ids={'ElvUI','MoveAny','Dominos','Leatrix_Plus','WIM','MapCoords','EnhanceQoL','TomTom','Bartender4','Prat-3.0','Cell','BigWigs','DBM-Core','Grid2','BlizzMove'}
local on={}
C_AddOns.IsAddOnLoaded=function(k) return on[k] or false end
for mask=0,32767 do
 for i,id in ipairs(ids) do on[id]=math.floor(mask/2^(i-1))%2==1 end
 assert((ns.overlap('party')~=nil)==(on.Cell or on.Grid2) and (ns.overlap('boss')~=nil)==(on.BigWigs or on['DBM-Core']))
 assert((ns.conflict('move')~=nil)==(on.ElvUI or on.MoveAny or on.BlizzMove))
 assert((ns.conflict('gryphon')~=nil)==(on.ElvUI or on.Dominos or on.Bartender4))
 assert((ns.conflict('vendor')~=nil)==(on.ElvUI or on.Leatrix_Plus or on.EnhanceQoL))
 assert((ns.conflict('url')~=nil)==(on.ElvUI or on.WIM or on['Prat-3.0']))
 assert((ns.conflict('coords')~=nil)==(on.MapCoords or on.TomTom))
end
p.db.prefer.move=true;p.db.prefer.vendor=true;assert(not ns.conflict('move') and ns.conflict('vendor'))
""")
print("PASS 32768 addon masks, selective override, merchant always yields")


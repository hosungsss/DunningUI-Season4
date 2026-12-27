if not __debug__: raise RuntimeError("Enable assertions")
from pathlib import Path
s=Path(__file__).with_name('studio_test.py').read_text(encoding='utf8')
exec(s.split('l=boot(pre)')[0])
base=pre+"""
locale='enUS'
function GetBuildInfo() return '12.1.7','71586','x',120107 end
writes=0;vals={};zone='none';ms=35
function GetNetStats() return 0,0,0,ms end
C_CVar={}
function C_CVar.GetCVarInfo(k)
 if k==missing then return end
 if k==fault then error('read failed') end
 return vals[k] or '0','0',k~='autoLootDefault',k=='autoLootDefault',k==locked,k=='nameplateShowEnemies',k==ro
end
function C_CVar.SetCVar(k,v)
 assert(not combat)
 writes=writes+1
 if k==denied then return false end
 if k==ignore then return true end
 vals[k]=v
 if k==throws then error('changed then threw') end
 return true
end
function IsInInstance() return zone~='none',zone end
C_ChallengeMode={IsChallengeModeActive=function() return keystone end}
function GetNumGroupMembers() return members or 5 end
Settings={OpenToCategory=function() opened=true end}
EditModeManagerFrame={}
function ShowUIPanel(f) assert(f==EditModeManagerFrame);editor=true end
local make=CreateFrame
function CreateFrame(kind,...)
 local f=make(kind,...)
 if kind=='EditBox' then
   function f:GetText() return self.text end
   function f:SetText(t) self.text=t;if self.OnTextChanged then self:OnTextChanged() end end
 end
 return f
end
"""
def check(code,extra=""):
 l=boot(base+extra)
 l.execute("assert(ns.options('game'));g=ns.game;key='autoLootDefault';shadow='graphicsShadowQuality';assert(writes==0 and not DunningGamePanel1)")
 l.execute(code)
check("""
cmd('');press('Game settings');assert(DunningGamePanel1.shown and not DunningMinimalT1Menu.shown)
local start=#items
press('Beginner');assert(writes==0);press('Apply (4)');assert(writes==0);press('Confirm (4)')
assert(writes==4 and vals[key]=='1' and DunningGameCharacterT1[key].before==0)
assert(DunningGameAccountT1.lockActionBars.before==0 and not DunningGameAccountT1[key])
press('Review restore');press('Apply (4)');press('Confirm (4)')
assert(writes==8 and vals[key]=='0' and not DunningGameCharacterT1[key])
exportBox:SetText('AUTOLOOT');press('+');press('Apply (1)');press('Confirm (1)');assert(vals[key]=='1')
press('Restore');press('Apply (1)');press('Confirm (1)');assert(vals[key]=='0')
exportBox:SetText('[');exportBox:SetText('음량')
assert(g.find(g.by.Sound_MasterVolume,'음량') and g.find(g.by.maxFPS,'fps'))
assert(#items>=start and #items<=start+7);start=#items
for i=1,1000 do cmd('game');assert(DunningGamePanel1.shown);press('Beginner');DunningGamePanel1:Hide();assert(not next(g.draft)) end
assert(#items==start and timers==1 and writes==10)
cmd('game');press('WoW settings');assert(opened)
cmd('game');press('Edit Mode');assert(editor)
cmd('game');press('Beginner');combat=true;fire('PLAYER_REGEN_DISABLED')
assert(not DunningGamePanel1.shown and not next(g.draft))
cmd('game');assert(not DunningGamePanel1.shown);combat=false;fire('PLAYER_REGEN_ENABLED');assert(writes==10)
""")
print('PASS Game menu, search, backup scopes, preview/confirm, single/all restore, native shortcuts, combat, 1000 opens')
check("""
assert(#g.list==45 and #g.profiles==8)
for _,d in ipairs(g.list) do
 assert(not g.stage(d.key,123456))
 for _,n in ipairs(d.values) do
    assert(g.stage(d.key,n))
    if next(g.draft) then assert(g.manual());assert(tonumber(vals[d.key])==n) end
 end
 g.prepare(0);if next(g.draft) then assert(g.manual()) end
end
for i=1,8 do
 assert(g.prepare(i)==0);assert(next(g.draft));assert(g.manual())
 g.prepare(0);assert(g.manual())
end
assert(not g.stage('unknown',1))
""", "vals.showTutorials='1';vals.nameplateShowFriends='1'")
check("""
g.prepare(1);vals.lockActionBars='1';assert(not g.manual() and writes==0)
vals.lockActionBars='0';denied='showTutorials';g.prepare(1);assert(not g.manual())
assert(vals[key]=='0' and vals.lockActionBars=='0' and not DunningGameCharacterT1[key])
denied=nil;throws='countdownForCooldowns';g.prepare(1);assert(not g.manual())
assert(vals[key]=='0' and vals.countdownForCooldowns=='0')
throws=nil;ignore=key;assert(g.stage(key,1));assert(not g.manual());ignore=nil
assert(g.stage(key,1));assert(g.manual())
vals[key]='0';local n=writes;assert(not g.stage(key,1));assert(g.prepare(0)==1)
assert(writes==n and g.release(key) and not DunningGameCharacterT1[key])
for _,flag in ipairs({'missing','ro','locked','fault'}) do _G[flag]=key;assert(not g.stage(key,1));_G[flag]=nil end
vals[key]='secret';assert(not g.stage(key,1));vals[key]='0'
assert(g.stage(key,1));combat=true;assert(not g.manual());assert(writes==n);combat=false
DunningGameCharacterT1={version=999};assert(not g.stage(key,1));assert(DunningGameCharacterT1.version==999)
C_CVar.SetCVar=nil;assert(not g.stage(shadow,1))
""")
print('PASS 45 settings, 8 presets, external conflict, rejection, partial rollback, thrown write, locked/secret, future schema')
check("""
vals[shadow]='5';zone='party';keystone=true;assert(g.recommend()==5)
zone='raid';assert(g.recommend()==6);ms=210;tick();tick();assert(writes==0)
assert(g.arm() and vals[shadow]=='1');zone='none';fire('PLAYER_ENTERING_WORLD');assert(vals[shadow]=='5')
zone='party';combat=true;tick();assert(vals[shadow]=='5')
combat=false;fire('PLAYER_REGEN_ENABLED');assert(vals[shadow]=='1')
ms=30;tick();tick();tick();assert(vals[shadow]=='5')
ms=180;tick();tick();assert(vals[shadow]=='1')
cmd('stock');assert(vals[shadow]=='5' and not g.armed())
cmd('game');assert(not DunningGamePanel1);cmd('stock')
assert(g.arm());tick();tick();assert(vals[shadow]=='1')
vals[shadow]='3';zone='none';fire('PLAYER_ENTERING_WORLD');assert(vals[shadow]=='3' and not g.armed())
""")
check("""
vals[shadow]='4';assert(g.arm());vals[shadow]='3';zone='raid';ms=200;tick();tick()
assert(not g.armed() and writes==0)
""")
print('PASS opt-in, challenge/raid, external edits, LIGHT recovery, combat deferral, stock restoration')
for locale in 'koKR enUS enGB esES esMX deDE frFR itIT ptBR ruRU zhCN zhTW'.split():
 check("cmd('game');assert(DunningGamePanel1.shown and writes==0)", "locale='"+locale+"';C_CVar=nil")
print("PASS game panel fallback 12 locales without CVar APIs")

check("""
assert(writes==0 and not g.armed())
assert(g.prepare(0)==0 and g.manual() and vals[shadow]=='4')
assert(not DunningGameAccountT1[shadow])
""","vals.graphicsShadowQuality='1';DunningGameAccountT1={version=1,graphicsShadowQuality={before=4,last=1,temp=true}}")
check("""
assert(not g.stage(key,1))
assert(g.prepare(0)==1 and not g.manual() and writes==0)
""","DunningGameCharacterT1={version=1,autoLootDefault={before=999,last=0}}")
check("""
g.prepare(1);local orig=C_CVar.SetCVar
function C_CVar.SetCVar(k,v)
 local ok=orig(k,v)
 if k==key then combat=true end
 return ok
end
assert(not g.manual() and writes==1)
combat=false;C_CVar.SetCVar=orig;assert(g.prepare(0)==0 and g.manual() and vals[key]=='0')
""")
check("""
vals[shadow]='5';zone='raid';assert(g.arm());ms=200;tick();tick();assert(vals[shadow]=='1')
fire('PLAYER_LOGOUT');assert(vals[shadow]=='5' and timers==0)
""")
check("""
local setter=C_CVar.SetCVar
local getter=C_CVar.GetCVarInfo
C_CVar=nil;GetCVarInfo=getter;SetCVar=setter
assert(g.stage(key,1) and g.manual() and vals[key]=='1')
GetCVarInfo=nil;assert(g.prepare(0)==1 and not next(g.draft))
GetCVarInfo=getter;assert(g.prepare(0)==0 and g.manual())
assert(vals[key]=='0')
""")
check("""
local old=C_CVar.GetCVarInfo
C_CVar.GetCVarInfo=function() return '0','0',false,false,false,'secret',false end
assert(not g.stage(key,1) and writes==0)
C_CVar.GetCVarInfo=old
for i=1,2000 do
 g.prepare((i-1)%8+1)
 if next(g.draft) then assert(g.manual()) end
 assert(g.prepare(0)==0)
 if next(g.draft) then assert(g.manual()) end
 assert(not DunningGameCharacterT1[key])
end
""")
print("PASS stale temporary backup, corrupt data, mid-batch combat, logout, legacy fallback, restricted flags, 2000 preset/restore cycles")

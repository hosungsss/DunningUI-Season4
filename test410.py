from pathlib import Path
exec(Path('test404.py').read_text(encoding='utf8').split('checks=[')[0])
exec(Path('game_test.py').read_text(encoding='utf8').split('def check(code')[0])
def build(t,b):
 return base+env+f";function GetBuildInfo() return 'simulated','{b}','x',{t} end"
for toc,b,mode in [(120107,71586,'TARGET'),(120107,71587,'PATCH'),(120108,71600,'READ_ONLY'),(120200,71601,'READ_ONLY'),(120200,71999,'READ_ONLY'),(130000,80000,'READ_ONLY')]:
 vm=boot(build(toc,b))
 vm.globals().mode=mode
 vm.execute("""
 assert(ns.api.mode(ns.api.buildTag())==mode)
 cmd('');assert(DunningMinimalT1Menu.shown)
 cmd('profiles');cmd('studio');cmd('game')
 local enabled=mode~='READ_ONLY'
 assert((not not ns.game.stage('autoLootDefault',1))==enabled)
 cmd('destroy');assert((ns.deleteStatus()=='HOOKED')==enabled)
 show();assert(sales==(enabled and 1 or 0) and repairs==sales)
 cmd('caps');cmd('export');assert(exportBox.selected:find('Core 5.0',1,true))
 assert(writes==0)
 """)
 print(toc,b,mode,'PASS')
checks=[
("C_MerchantFrame=nil",0,1,"MISSING"),
("C_MerchantFrame.IsSellAllJunkEnabled=function()return 1 end",1,1,"SENT"),
("C_MerchantFrame.IsSellAllJunkEnabled=function()return 2 end",0,1,"UNKNOWN"),
("RepairAllItems=nil",1,0,"MISSING"),
("RepairAllItems=function()return 'FAILED' end",1,0,"REPAIR=ERROR"),
("RepairAllItems=function()return true,'extra' end",1,0,"REPAIR=ERROR"),
("C_MerchantFrame.SellAllJunkItems=function()return 'FAILED' end",0,1,"SELL=ERROR"),
("GetRepairAllCost=function()return 100 end",1,0,"UNKNOWN"),
("GetRepairAllCost=function()return 100,true,42 end",1,0,"UNKNOWN"),
("GetRepairAllCost=function()return 'secret',true end",1,0,"UNKNOWN"),
("GetRepairAllCost=function()return {},true end",1,0,"UNKNOWN"),
("GetMoney=function()error('fail')end",1,0,"UNKNOWN"),
("GetBuildInfo=nil",0,0,"BUILD"),
("C_Timer.After=nil",1,1,"EVENT_ONLY"),
("C_AddOns.IsAddOnLoaded=nil;IsAddOnLoaded=function()return false end",1,1,"SENT")]
for change,a,b,token in checks:
 vm=boot(env+';'+change)
 result=vm.execute("show();drain();return sales,repairs,ns.vendorStatus()")
 assert result[:2]==(a,b) and token in result[2],(change,result)
print('PASS',len(checks),'API mutations')
boot(env).execute("""
local r=RepairAllItems;RepairAllItems=nil;show();assert(sales==1 and repairs==0)
RepairAllItems=r;update();assert(repairs==0)
close();show();assert(repairs==1 and ns.api.capability('repair')=='READY')
close();local f=GetRepairAllCost;GetRepairAllCost=function()error('bad') end
show();GetRepairAllCost=f;update();assert(repairs==1);close();show();assert(repairs==2)
""")
boot(env+";DunningMinimalT1DB={version=4,keep='yes',sell=true};saved=DunningMinimalT1DB").execute("""
cmd('');assert(DunningMinimalT1Menu.shown);cmd('sell');cmd('repair');cmd('hud');cmd('reset');show()
assert(saved==DunningMinimalT1DB and saved.keep=='yes' and saved.sell and saved.version==4 and not saved.hud)
assert(sales==0 and repairs==0 and ns.api.capability('game')=='SCHEMA')
""")
for k in ('issecretvalue','InCombatLockdown'):
 boot(env+';saved='+k+';'+k+'=nil').execute("assert(not cmd);"+k+"=saved;fire('PLAYER_ENTERING_WORLD');assert(SlashCmdList.DUNNINGMINIMAL and timers==1)")
boot(build(120107,71587)+";C_CVar.GetCVarInfo=nil;GetCVarInfo=function()return '0','0',false,false,false,false,false end").execute("""
cmd('game');assert(ns.game.stage('autoLootDefault',1));assert(writes==0)
""")
print('PASS recovery, guard restoration, CVar fallback, schema preservation')

boot(env).execute('''
local saved=RepairAllItems
RepairAllItems=nil;ns.api.scan();local n=DunningMinimalT1History.REBIND
RepairAllItems=saved;ns.api.scan()
assert(ns.api.summary():find('API_RESTORED=1') and DunningMinimalT1History.REBIND==n)
''')

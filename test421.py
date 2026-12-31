from pathlib import Path
exec(Path('test404.py').read_text(encoding='utf8').split('checks=[')[0])
exec(Path('game_test.py').read_text(encoding='utf8').split('def check(code')[0])
def launch(lang='koKR',version='12.2.0',b='71601',extra=''):
 return boot(base+env+f"""locale='{lang}';function GetBuildInfo() return '{version}','{b}','x',120200 end
 function click(k)
  for _,b in ipairs(items) do if b.duKey==k and b.shown then b:OnClick();return end end
  error(k)
 end
 """+extra)
for lang in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
 l=launch(lang)
 l.execute("""
 assert(ns.api.mode()=='READ_ONLY' and ns.api.mode(nil,true)=='PATCH')
 show();close();assert(sales==0 and repairs==0)
 cmd('hybrid');click('lookmodern');click('optimize');assert(ns.hybrid and ns.hybrid.id=='modern')
 click('smart');assert(not ns.hybrid)
 click('tab3')
 for _,k in ipairs({'compat','check','setup'}) do
  local found=false
  for _,b in ipairs(items) do if b.duKey==k and b.shown then assert(#b.text>0);found=true end end
  assert(found,k)
 end
 combat=true;cmd("ptr on");combat=false;assert(ns.api.mode()=="READ_ONLY")
 cmd("ptr on");assert(ns.api.mode()=="PATCH")
 show();update();close();assert(sales==1 and repairs==1,ns.vendorStatus())
 cmd('game');assert(ns.game.stage('autoLootDefault',1));assert(ns.game.apply() and writes==1)
 cmd('ptr off');assert(ns.api.mode()=="READ_ONLY")
 show();close();assert(sales==1 and repairs==1)
 assert(not ns.game.stage('autoLootDefault',0))
 """)
for v,b in [('12.2.1','71601'),('12.2.0','71602'),('12.2.0','secret'),('secret','71601')]:
 launch(version=v,b=b).execute("""cmd("ptr on");show();assert(sales==0 and repairs==0 and ns.api.mode(nil,true)=='READ_ONLY')""")
for code in ["RepairAllItems=nil","GetRepairAllCost=function()return 'secret',true end","CanMerchantRepair=function()return false end"]:
 launch(extra=code).execute("""cmd('ptr on');show();close();assert(repairs==0)""")
launch(extra="C_MerchantFrame.GetNumJunkItems=nil").execute("""cmd('ptr on');show();close();assert(sales==0 and repairs==1)""")
launch().execute("""cmd('ptr on');show();close();assert(repairs==1)""")
launch().execute("""show();close();assert(repairs==0)""")

from pathlib import Path
exec(Path("test_alpha1.py").read_text("utf8").split("for locale in")[0])
labels=set()
for lang in 'koKR enUS frFR deDE esES ptBR ruRU itIT jaJP zhCN zhTW trTR'.split():
 l=boot("locale='"+lang+"';function GetBuildInfo() return 'x','71586','x',120107 end")
 labels.add(l.eval("ns.bugLabel"))
 l.execute("""
 assert(ns.disclosure and ns.bugLabel)
 cmd('bug')
 assert(exportBox.selected:find('Core%-MANUAL%-'..locale))
 ns.closeExport()
 hits=0
 print=function(a,b,c) if c=='/dmin bug' then hits=hits+1 end end
 combat=true;fire('PLAYER_REGEN_DISABLED')
 ns.incident('Vendor','ERROR');ns.incident('Vendor','ERROR')
 cmd('bug');assert(hits==0 and not exportBox.focus)
 combat=false;fire('PLAYER_REGEN_ENABLED');assert(hits==1)
 ns.incident('Vendor','ERROR');assert(hits==1)
 UnitName=function() return 'PrivateName' end;DunningMinimalT1DB.personal='privateURL'
 cmd('bug')
 local token='DUI41-120107-71586-Vendor-ERROR-'..locale
 assert(exportBox.selected=='https://github.com/hosungsss/DunningUI-Season4/issues/new?title='..token..'&body='..token)
 GetFramerate=nil
 for i=1,25 do tick() end
 assert(ns.problem=='fps-MISSING')
 GetFramerate=function() return 85 end;fire('PLAYER_ENTERING_WORLD')
 for i=1,5 do tick() end
 assert(stats.text:find('85') and timers==1)
 """)
assert len(labels)==12

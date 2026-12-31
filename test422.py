from pathlib import Path
exec(Path('test421.py').read_text('utf8').split('for lang in')[0])
for glitch,expected in [
 ("n=0;function GetRepairAllCost() n=n+1;return n==1 and 100 or 150,true end",(1,0)),
 ("n=0;function GetMoney() n=n+1;return n==1 and 500 or 0 end",(1,0)),
 ("n=0;function C_MerchantFrame.GetNumJunkItems() n=n+1;return n==1 and 1 or 0 end",(0,1)),
 ("n=0;function C_MerchantFrame.GetNumJunkItems() n=n+1;return n==1 and 1 or 'secret' end",(0,1)),
 ("function C_MerchantFrame.IsSellAllJunkEnabled() shift=true;return true end",(0,0)),
 ("function GetRepairAllCost() return 0/0,true end",(1,0)),
 ("function RepairAllItems(g) assert(g==false);repairs=repairs+1;error('after payment') end",(1,1)),
 ("function C_MerchantFrame.SellAllJunkItems(...) assert(select('#',...)==0);sales=sales+1;error('after sale') end",(1,1))]:
 l=launch(extra=glitch)
 got=l.execute("cmd('ptr on');show();drain();update();close();return sales,repairs")
 assert got==expected,(glitch,got)
launch().execute("cmd('ptr on');combat=true;cmd('ptr off');combat=false;show();assert(not ns.api.ptr and sales==0 and repairs==0)")
launch().execute("cmd('ptr on');function GetBuildInfo()return '12.2.0','71603','x',120200 end;show();assert(sales==0 and repairs==0)")
launch().execute("cmd('ptr on');ready=false;show();cmd('ptr off');ready=true;drain();assert(sales==0)")
quick=Path('launcher_test.py').read_text('utf8').split(chr(34)*3)[1]
launch(extra=quick).execute('''
cmd('game');assert(ns.gameReady);local host=ns.host
right();pick('lang');ns.quickClose();assert(ns.host==host and host.shown)
cmd('');right();pick('lang');ns.quickClose()
for i=1,100 do right();pick('lang');ns.quickClose() end
assert(DunningMinimalT1History.ERROR==0)
''')

from pathlib import Path
exec(Path('test404.py').read_text(encoding='utf8').split('checks=[')[0])
cases=[
('clock rollback','money=0;show();now=6;update();now=4;money=500;fire("PLAYER_MONEY")',1,0),
('shift during credit','money=0;show();junk=0;now=11;money=500;shift=true;fire("PLAYER_MONEY");shift=false;fire("PLAYER_MONEY")',1,0),
('clock failed','money=0;show();money=500;GetTime=nil;update()',1,0),
('conflict delay','money=0;ready=false;show();money=500;ready=true;other="Scrap";update()',0,0),
('stale timer','ready=false;show();close();show();ready=true;table.remove(queue,1)();assert(sales==0 and #queue==1);drain()',1,2),
('stale closed','ready=false;show();close();ready=true;drain()',0,1),
('missing slot','ready=false;C_Container.GetContainerItemInfo=nil;show();ready=true;update()',0,1),
('slot exception','ready=false;C_Container.GetContainerItemInfo=function()error("read")end;show();ready=true;update()',0,1),
('lost inventory','ready=false;show();C_Container=nil;ready=true;update()',0,1),
('bad count','C_MerchantFrame.GetNumJunkItems=function()return 1,true end;show()',0,1),
('zero item id','id=0;ready=false;show();ready=true;update()',0,1),
('bad cash','money=2^53;show()',1,0),
('extra cash','GetMoney=function()return 500,1 end;show()',1,0),
('quote changed','money=0;show();junk=0;now=11;money=20;price=150;fire("PLAYER_MONEY");money=500;fire("PLAYER_MONEY")',1,0),
('credit deadline','money=0;show();junk=0;now=16;money=500;fire("PLAYER_MONEY")',1,0),
('late credit','money=0;show();junk=0;now=15.99;money=500;fire("PLAYER_MONEY");fire("PLAYER_MONEY")',1,1),
('sell exception','C_MerchantFrame.SellAllJunkItems=function()sales=sales+1;error("failed")end;show();update()',1,1),
('repair exception','RepairAllItems=function(g)assert(g==false);repairs=repairs+1;error("failed")end;show();update()',1,1),
('instant close','C_MerchantFrame.SellAllJunkItems=function()sales=sales+1;close()end;show()',1,0),
('combat','ready=false;money=0;show();combat=true;fire("PLAYER_REGEN_DISABLED");ready=true;money=500;update()',0,0),
('both off','cmd("sell");cmd("repair");show()',0,0),
('repair only','cmd("sell");show()',0,1),
('sale only','cmd("repair");show()',1,0),
('normal','show();for i=1,1000 do update();fire("PLAYER_MONEY");show() end',1,1)]
for name,case,s,r in cases:
 vm=boot(env)
 got=vm.execute(case+';drain();close();drain();return sales,repairs,#queue')
 assert got==(s,r,0),(name,got)
print('PASS',len(cases),'merchant boundary cases')

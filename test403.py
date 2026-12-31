from pathlib import Path
exec(Path('test401.py').read_text(encoding='utf8').split('l=boot(pre)')[0])
l=boot(pre+"""
now=0
function GetTime() return now end
function storm()
 for i=1,50 do fire("MERCHANT_UPDATE") end
end
function open(n)
 ready=true;junk=n;price=100;money=0;now=0;fire("MERCHANT_SHOW")
end
function close() fire("MERCHANT_CLOSED");drain() end
""")
l.execute("""
for i=1,200 do
 open(1);storm()
 now=4;money=150;junk=0;fire("PLAYER_MONEY");storm()
 assert(sales==i and repairs==i,ns.vendorStatus())
 now=12;price=0;fire("MERCHANT_UPDATE")
 assert(ns.vendorStatus():find("SELL=CLEAR REPAIR=CLEAR"),ns.vendorStatus())
 close()
end
open(0);junk=2;fire("BAG_UPDATE_DELAYED");storm();close()
assert(sales==200)
open(1);now=12;money=1000;fire("PLAYER_MONEY");close()
assert(repairs==200)
for _,mode in ipairs({"count","bag","combat","shift","close","conflict","secret"}) do
 ready=false;junk=2;now=0;price=0;fire("MERCHANT_SHOW")
 if mode=="count" then junk=3
 elseif mode=="bag" then fire("BAG_UPDATE_DELAYED")
 elseif mode=="combat" then combat=true;fire("PLAYER_REGEN_DISABLED");combat=false
 elseif mode=="shift" then shift=true
 elseif mode=="close" then fire("MERCHANT_CLOSED")
 elseif mode=="conflict" then other="Scrap"
 else junk="secret" end
 ready=true;storm();drain();assert(sales==201,mode);shift=false;other=nil;close()
end
local sell=C_MerchantFrame.SellAllJunkItems
C_MerchantFrame.SellAllJunkItems=function() sales=sales+1;fire("MERCHANT_UPDATE");error("sale") end
open(1);money=500;storm();drain()
assert(sales==202 and repairs==201 and ns.vendorStatus():find("SELL=ERROR"))
close();C_MerchantFrame.SellAllJunkItems=sell
open(1);drain();money=500;fire("PLAYER_MONEY");assert(repairs==201)
junk=0;fire("MERCHANT_UPDATE");assert(ns.vendorStatus():find("SELL=CLEAR"));close()
""")
print("PASS delayed income, event bursts, read-only verification, blocked writes, no resubmission")
boot(pre).execute("""
function GetBuildInfo() return '12.1.7','71587','x',120107 end
ready=true;junk=1;money=500;price=100
visit();drain();assert(sales==1 and repairs==1)
C_MerchantFrame.GetNumJunkItems=nil
visit();drain();assert(sales==1 and repairs==2)
function GetBuildInfo() return '12.2.0','71601','x',120200 end
visit();drain();assert(sales==1 and repairs==2)
""")

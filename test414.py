from pathlib import Path
exec(Path("test401.py").read_text("utf8").split("l=boot(pre)")[0])
for peer in ["Scrap","ElvUI","Leatrix_Plus","EnhanceQoL","Dejunk","AutoVendor"]:
 l=boot(pre+"locale='enUS';other='"+peer+"'")
 l.execute("""
 ready=true;junk=2
 function pickRow(label)
  cmd("compat")
  for _,b in ipairs(items) do
   if b.shown and b.OnClick and b.text and b.text:find(label,1,true)==1 then b:OnClick();return end
  end
  error(label)
 end
 function finish() fire("MERCHANT_CLOSED");drain() end
 function show() fire("MERCHANT_SHOW");fire("MERCHANT_SHOW") end
 show();assert(sales==0 and repairs==0 and ns.vendorStatus():find("REPAIR=BLOCKED"),ns.vendorStatus())
 pickRow("Auto repair");fire("MERCHANT_UPDATE");assert(repairs==0);finish()
 show();assert(repairs==1 and sales==0,ns.vendorStatus())
 price=0;fire("UPDATE_INVENTORY_DURABILITY");assert(ns.vendorStatus():find("REPAIR=CLEAR"))
 price=100;drain();assert(repairs==1);finish()
 shift=true;show();finish();shift=false;assert(repairs==1)
 money=1;show();assert(repairs==1);money=500;fire("PLAYER_MONEY");assert(repairs==2);finish()
 pickRow("Sell junk");pickRow("Auto repair");show();finish();assert(sales==1 and repairs==2)
 pickRow("Auto repair");show();finish();assert(sales==2 and repairs==3)
 other=other=="Scrap" and "ElvUI" or "Scrap";show();finish();assert(sales==2 and repairs==3)
 other=nil;show();finish();assert(sales==3 and repairs==4)
 """)
l=boot(pre)
l.execute("""
 ready=true;junk=1;other="Scrap"
 local pref=ns.profiles.db.prefer
 pref.repair="Scrap";pref.sell="Scrap"
 local old=C_AddOns.IsAddOnLoaded
 C_AddOns.IsAddOnLoaded=function(id) if id=="ElvUI" then error("unavailable") end return old(id) end
 visit();drain();assert(repairs==0 and sales==0)
 C_AddOns.IsAddOnLoaded=function(id) return id=="ElvUI" or old(id) end
 visit();drain();assert(repairs==0 and sales==0)
 C_AddOns.IsAddOnLoaded=old
 money=0;fire("MERCHANT_SHOW");other="ElvUI";money=1000;fire("PLAYER_MONEY")
 assert(repairs==0 and sales==1);fire("MERCHANT_CLOSED");drain()
 other="Scrap";combat=true;visit();combat=false;drain();assert(repairs==0)
 fire("PLAYER_REGEN_ENABLED");price="secret";visit();drain();assert(repairs==0)
 """)

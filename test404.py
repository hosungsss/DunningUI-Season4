from pathlib import Path
exec(Path("test401.py").read_text(encoding="utf8").split("l=boot(pre)")[0])
env=pre+"""
now=1;junk=1;price=100;ready=true;money=500;reads=0
function GetTime() return now end
function C_MerchantFrame.IsSellAllJunkEnabled() reads=reads+1;return ready end
function show() fire('MERCHANT_SHOW') end
function close() fire('MERCHANT_CLOSED') end
function update() fire('MERCHANT_UPDATE') end
function heap() collectgarbage('collect');collectgarbage('collect');return collectgarbage('count') end
C_Container={GetContainerNumSlots=function(b) return b==0 and 1 or 0 end,
 GetContainerItemInfo=function()return {quality=0,itemID=id or 17,stackCount=1,hyperlink='item:'..(id or 17)} end}
"""
checks=[
("burst", "ready=false;show();for i=1,100000 do update() end;return reads",lambda x:x<10),
("callbacks", "for i=1,2000 do show();close() end;local n=#queue;while #queue>0 do table.remove(queue,1)() end;return n,sales,repairs",lambda x:x==(1,2000,2000)),
("unchanged", "ready=false;show();ready=true;fire('BAG_UPDATE_DELAYED');return sales",lambda x:x==1),
("replaced", "ready=false;show();ready=true;id=42;fire('BAG_UPDATE_DELAYED');return sales",lambda x:x==0),
("shift", "show();price=0;junk=0;shift=true;update();return ns.vendorStatus()",lambda x:'SELL=CLEAR REPAIR=CLEAR' in x),
("combat", "show();combat=true;fire('PLAYER_REGEN_DISABLED');price=0;junk=0;combat=false;fire('PLAYER_REGEN_ENABLED');return ns.vendorStatus()",lambda x:'SELL=CLEAR REPAIR=CLEAR' in x),
("fault", "GetRepairAllCost=function()error('bad')end;show();drain();return DunningMinimalT1History.ERROR,repairs",lambda x:x==(1,0)),
("badSell", "C_MerchantFrame.IsSellAllJunkEnabled=function()error('bad')end;show();drain();return DunningMinimalT1History.ERROR,sales,repairs",lambda x:x==(1,0,1)),
("late", "money=0;show();junk=0;now=11;money=500;fire('PLAYER_MONEY');return repairs",lambda x:x==1),
("noSaleLate", "money=0;junk=0;show();now=11;money=500;fire('PLAYER_MONEY');return repairs",lambda x:x==0),
("tooLate", "money=0;show();now=18;money=500;junk=0;fire('PLAYER_MONEY');return repairs",lambda x:x==0),
("reenter", "C_MerchantFrame.SellAllJunkItems=function() sales=sales+1;update();show();close();show() end;show();return sales,repairs",lambda x:x==(1,0)),
("normalNested", "C_MerchantFrame.SellAllJunkItems=function() sales=sales+1;update();show() end;show();return sales,repairs",lambda x:x==(1,1)),
("invalid", "for _,x in ipairs({0/0,math.huge,-1,0.5,'secret',{},false}) do price=x;show();close();drain() end;return repairs",lambda x:x==0),
("retention", "function cycles(n) for i=1,n do show();close();drain() end end;cycles(200);local a=heap();cycles(5000);return heap()-a",lambda x:x<1),
]
bad=[]
for label,case,ok in checks:
 l=boot(env)
 res=l.execute(case)
 print(label,res,flush=True)
 if not ok(res):bad.append(label)
assert not bad,bad

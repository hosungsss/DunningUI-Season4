from pathlib import Path
src=Path('test_alpha1.py').read_text(encoding='utf8')
exec(src.split("for locale in")[0])
vendor=src.split('vendor="""')[1].split('"""')[0]
pre=vendor+"""
queue={}
C_Timer.After=function(t,f) table.insert(queue,f) end
function drain() local n=0 while #queue>0 do n=n+1;assert(n<=12);table.remove(queue,1)() end end
function C_MerchantFrame.GetNumJunkItems() return junk end
function C_MerchantFrame.IsSellAllJunkEnabled() return ready end
function hooksecurefunc(k,h)
 local old=_G[k];assert(type(old)=='function')
 _G[k]=function(...) local r=old(...);h(...);return r end
end
function StaticPopup_Show() end
DELETE_ITEM_CONFIRM_STRING="DELETE"
StaticPopup1=CreateFrame()
StaticPopup1.EditBox=CreateFrame()
DunningMinimalT1DB={version=3,hud=true,latency=true,fps=true,safe=false,stock=false,sell=true,repair=true,advanced=false,right=false,move=false,coords=false,url=false,gryphon=false,bags=false}
"""
l=boot(pre)
l.execute("""
assert(DunningMinimalT1DB.sell and DunningMinimalT1DB.repair and not DunningMinimalT1DB.destroy)
assert(ns.vendorStatus and not SlashCmdList.DUNNINGUIAUTOLOGGER)
for i=1,1000 do
 junk=2;ready=true;price=100;money=1000
 local x=i%5
 if x==0 then MerchantFrame:Hide() elseif x==1 then ready=false elseif x==2 then price=0 elseif x==3 then money=0 end
 fire('MERCHANT_SHOW');fire('MERCHANT_SHOW')
 if x==0 then assert(sales==i-1 and repairs==i-1) end
 MerchantFrame:Show();ready=true;price=100;money=1000
 if x==0 then table.remove(queue,1)() else fire('PLAYER_MONEY') end
 assert(sales==i and repairs==i,ns.vendorStatus())
 junk=0;price=0
 for j=1,10 do fire('MERCHANT_UPDATE') end
 drain();assert(ns.vendorStatus():find('SELL=CLEAR REPAIR=CLEAR'),ns.vendorStatus())
 fire('MERCHANT_CLOSED')
end
junk=1;price=100
for _,how in ipairs({'close','combat','shift','conflict','safe','stock','money','disable'}) do
 MerchantFrame:Hide();fire('MERCHANT_SHOW');MerchantFrame:Show()
 if how=='close' then fire('MERCHANT_CLOSED')
 elseif how=='combat' then combat=true;fire('PLAYER_REGEN_DISABLED')
 elseif how=='shift' then shift=true
 elseif how=='conflict' then other='ElvUI'
 elseif how=='money' then money='secret';ready=false
 elseif how=='disable' then cmd('sell');cmd('repair')
 else cmd(how) end
 drain();fire('MERCHANT_CLOSED');assert(sales==1000 and repairs==1000,how)
 combat=false;other=nil;shift=false;money=1000;ready=true;fire('PLAYER_REGEN_ENABLED')
 if how=='safe' or how=='stock' then cmd(how) end
 if how=='disable' then cmd('sell');cmd('repair') end
end
cmd('destroy');local p=StaticPopup1;p.which='DELETE_GOOD_ITEM'
StaticPopup_Show(p.which);local b=items[#items];assert(b.text=='DELETE' and b.OnClick)
b:OnClick();assert(p.EditBox.text=='DELETE' and p.shown)
p.EditBox.text=nil;StaticPopup_Show(p.which);p.which='OTHER';b:OnClick();assert(not p.EditBox.text)
p.which='DELETE_GOOD_ITEM';StaticPopup_Show(p.which);combat=true;fire('PLAYER_REGEN_DISABLED');b:OnClick();assert(not p.EditBox.text and not b.shown)
""")
for code in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
 boot(pre+';locale="'+code+'"').execute("""cmd('');for _,k in ipairs({'destroy'}) do assert(type(ns.labels[k])=='string' and #ns.labels[k]>0,k) end""")
print("PASS migration, 1000 visits, cancellation, popup guards, 12 locales")

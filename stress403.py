from pathlib import Path
import tempfile,zipfile,os
root=Path.cwd()
exec(Path("game_test.py").read_text(encoding="utf8").split('def check(code')[0])
scope={}
exec(Path('test401.py').read_text(encoding='utf8').split('l=boot(pre)')[0],scope)
tmp=tempfile.TemporaryDirectory()
zipfile.ZipFile("out/DunningUI_Season4_4.1.0.zip").extractall(tmp.name)
os.chdir(tmp.name)
l=boot(scope["pre"]+";now=0;function GetTime() return now end")
print(l.execute("""
math.randomseed(403)
for i=1,5000 do
 local a,b=sales,repairs
 now=0;junk=i%3;ready=false;money=0;price=100;shift=false
 fire('MERCHANT_SHOW')
 for j=1,20 do
  local x=math.random(11)
  local sa,sb=sales,repairs
  now=now+.5
  if x==1 then ready=true elseif x==2 then money=200 elseif x==3 then fire('MERCHANT_SHOW') elseif x==4 then fire('PLAYER_MONEY') elseif x==5 then fire('MERCHANT_UPDATE') elseif x==6 and #queue>0 then table.remove(queue,1)() elseif x==7 then cmd('sell');cmd('sell') elseif x==8 then shift=true elseif x==9 then junk=junk+1;fire('BAG_UPDATE_DELAYED') elseif x==10 then fire('UPDATE_INVENTORY_DURABILITY') else shift=false end
  if now>=8 or shift then assert(sa==sales and sb==repairs) end
 end
 fire('MERCHANT_CLOSED');local c,d=sales,repairs;drain();assert(sales==c and repairs==d and sales-a<=1 and repairs-b<=1)
 if i%3==0 then assert(sales==a) end
end
assert(DunningMinimalT1History.ERROR==0)
return 'PASS visits, events, sales, repairs',5000,100000,sales,repairs"""))
os.chdir(root);tmp.cleanup()

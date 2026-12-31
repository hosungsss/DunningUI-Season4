from pathlib import Path
import sys,zipfile,tempfile,os
root=Path.cwd()
with tempfile.TemporaryDirectory() as temp:
 with zipfile.ZipFile(sys.argv[1]) as z:z.extractall(temp)
 for p in root.glob('*.py'):Path(temp,p.name).write_bytes(p.read_bytes())
 os.chdir(temp)
 try:
  exec(Path("test404.py").read_text().split("checks=[")[0])
  l=boot(env)
  l.execute("""
  for i=1,10000 do
   local a,b=sales,repairs
   local mode=i%5
   now=now+20;junk=1;price=100;money=500;ready=mode~=3;shift=mode==1
   show();show();update()
   if mode==2 then close();show()
   elseif mode==3 then id=41;ready=true;fire('BAG_UPDATE_DELAYED');id=nil
   elseif mode==4 then combat=true;fire('PLAYER_REGEN_DISABLED');combat=false;fire('PLAYER_REGEN_ENABLED') end
   junk=0;price=0;update();close();drain()
   assert(sales-a==((mode==1 or mode==3) and 0 or mode==2 and 2 or 1),i..' sales '..sales)
   assert(repairs-b==(mode==1 and 0 or mode==2 and 2 or 1),i..' repairs '..repairs)
  end
  assert(#queue==0 and DunningMinimalT1History.ERROR==0)
  """)
  print('PASS 10000 scenarios, 12000 visits, sales / repairs',l.eval('sales,repairs'),flush=True)
 finally:os.chdir(root)

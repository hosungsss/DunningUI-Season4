from pathlib import Path
exec(Path('stress403.py').read_text('utf8').split("print(l.execute")[0])
try:
 print(l.execute("""
 local n=0
 debug.sethook(function() n=n+1;if n>20000 then error('instruction limit') end end,'',10000)
 local depth,peak=0,0
 function C_MerchantFrame.SellAllJunkItems()
  sales=sales+1;depth=depth+1;peak=math.max(peak,depth)
  fire('MERCHANT_CLOSED');fire('MERCHANT_SHOW');fire('MERCHANT_UPDATE')
  depth=depth-1
 end
 ready=true;junk=1;money=500;price=100
 for i=1,10000 do fire('MERCHANT_SHOW');fire('MERCHANT_CLOSED') end
 debug.sethook()
 assert(n<20000 and sales==10000 and peak==1 and repairs==0 and #queue==0)
 C_Timer.After=function(_,fn)fn() end
 C_MerchantFrame.SellAllJunkItems=function()sales=sales+1 end
 fire('MERCHANT_SHOW');fire('MERCHANT_UPDATE')
 assert(sales==10001 and repairs==1)
 return "PASS 10000 reentrant visits, max sale nesting, watchdog ticks, pending callbacks",peak,n,#queue
 """))
finally:
 os.chdir(root);tmp.cleanup()

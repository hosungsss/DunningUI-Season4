from pathlib import Path
import re
exec(Path('test401.py').read_text(encoding='utf8').split('l=boot(pre)')[0])
for f in Path('.').glob('Dunning*/*.*'):
 if f.suffix in ('.lua','.toc','.txt'):
  assert not re.search(r'LoggingCombat|AutoLogger|AutoLog|lograid|logparty|logkey|/dl\b|/dmin logger',f.read_text(encoding='utf8'),re.I),f
l=boot(pre+"""
DunningMinimalT1DB.lograid=true;DunningMinimalT1DB.logparty=true;DunningMinimalT1DB.logkey=true
DunningMinimalT1DB.destroy=true
logWrites=0
function LoggingCombat() logWrites=logWrites+1 end
""")
l.execute("""
assert(not DunningMinimalT1DB.lograid and not DunningMinimalT1DB.logkey and not DunningMinimalT1DB.logparty)
assert(DunningMinimalT1DB.destroy and DunningMinimalT1DB.sell and DunningMinimalT1DB.repair)
assert(not ns.registered('AutoLog') and not SlashCmdList.DUNNINGUIAUTOLOGGER)
for _,ev in ipairs({'PLAYER_ENTERING_WORLD','CHALLENGE_MODE_START','CHALLENGE_MODE_COMPLETED','CHALLENGE_MODE_RESET'}) do fire(ev) end
assert(logWrites==0)
ready=true;junk=2;money=500;price=100
for i=1,500 do
 fire('MERCHANT_SHOW')
 assert(sales==i and repairs==i)
 local k=({'sell','repair','safe','stock','sell'})[1+i%5]
 cmd(k);fire('MERCHANT_SHOW');cmd(k);fire('MERCHANT_SHOW')
 fire('PLAYER_MONEY');fire('MERCHANT_UPDATE');drain()
 assert(sales==i and repairs==i)
 assert(ns.vendorStatus():find('GATE=REOPEN'),ns.vendorStatus())
 fire('MERCHANT_CLOSED')
 assert(ns.vendorStatus()=='SELL=IDLE REPAIR=IDLE GATE=CLOSED')
end
MerchantFrame:Hide();fire('MERCHANT_SHOW');fire('MERCHANT_CLOSED')
MerchantFrame:Show();shift=true;fire('MERCHANT_SHOW');shift=false;drain();fire('MERCHANT_SHOW')
assert(sales==500 and repairs==500)
fire('MERCHANT_CLOSED');fire('MERCHANT_SHOW')
assert(sales==501 and repairs==501)
price=0;junk=0;drain()
assert(ns.vendorStatus():find('SELL=CLEAR REPAIR=CLEAR'))
cmd('sell');cmd('repair')
assert(ns.vendorStatus()=='SELL=OFF REPAIR=OFF GATE=OFF')
fire('MERCHANT_CLOSED');assert(logWrites==0)
""")
print('PASS 500 settings changes, stale timers, disabled status and logging removal')

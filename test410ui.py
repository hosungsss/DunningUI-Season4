from pathlib import Path
exec(Path("game_test.py").read_text(encoding="utf8").split("def check(code")[0])
for locale in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
 l=boot(base+";locale='"+locale+"'")
 l.execute("""
 for i=1,10 do
  for _,x in ipairs({'','profiles','studio','game','diag','export','compat','setup','lang','caps','restart','health'}) do cmd(x) end
  combat=true;fire('PLAYER_REGEN_DISABLED');cmd('');combat=false;fire('PLAYER_REGEN_ENABLED')
 end
 local _,errors=ns.state()
 assert(not next(errors) and timers==1 and writes==0)
 """)
print("PASS 12 locales, 1440 commands, 120 combat transitions")


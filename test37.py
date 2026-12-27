from pathlib import Path
exec(Path("test_alpha1.py").read_text("utf8").split("for locale in")[0])
for fn in ("error","function() return 'secret' end","function() return -1 end","nil"):
 l=boot()
 l.execute("""
 GetFramerate="""+fn+"""
 for i=1,25 do tick() end
 assert(ns.metric('fps',DunningMinimalT1DB):find('OPEN'))
 local count=DunningMinimalT1History.REBIND
 fire("PLAYER_ENTERING_WORLD");assert(DunningMinimalT1History.REBIND==count)
 combat=true;GetFramerate=function() return 76 end
 fire("PLAYER_ENTERING_WORLD");assert(DunningMinimalT1History.REBIND==count)
 combat=false;fire("PLAYER_REGEN_ENABLED")
 for i=1,4 do tick() end
 assert(DunningMinimalT1History.REBIND==count+1 and stats.text:find('76') and timers==1)
 fire("PLAYER_ENTERING_WORLD");assert(DunningMinimalT1History.REBIND==count+1)
 """)

from pathlib import Path
exec(Path(__file__).with_name("test_alpha1.py").read_text(encoding="utf8").split("for locale in")[0])
l=boot("DunningMinimalDB={right=true};DunningGameAccount={version=1};DunningProfiles24={version=1}")
l.execute("""
cmd('test');assert(ns.diagnosticsReady and timers==1)
assert(not DunningMinimalT1DB.right and DunningMinimalDB.right and not DunningGameAccountT1)
cmd('export');assert(exportBox.selected:find('Alpha 3.5',1,true) and exportBox.selected:find('NOT LOADED'))
cmd('stock');assert(timers==0);cmd('stock');assert(timers==1)
""")
boot("other='DunningMinimal'").execute("assert(not SlashCmdList.DUNNINGMINIMAL and timers==0)")
print("PASS T1 isolation, conflict stop, diagnostic smoke test, export, stock roundtrip")


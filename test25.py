from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
for i=1,3 do tick() end
assert(ns.snapshot() and not ns.snapshot(true))
cmd('right');for i=1,3 do tick() end
assert(ns.snapshot().right and not ns.snapshot(true).right)
cmd('restore older');assert(not DunningMinimalT1DB.right)
for i=1,30 do ns.trace('Display',tostring(i)) end
local n=0;print=function(i,v) n=n+1;assert(v=="Display / "..(31-i)) end
ns.log();assert(n==12)
""")
test("""
local m=stats.SetText;stats.SetText=error;fps=11;tick()
local old=ns.api.ready;ns.api.ready=error;pop(3)
assert(ns.coreState("Display")=="ISOLATED" and timers==0)
ns.api.ready=old;stats.SetText=m;cmd("restart")
assert(timers==1 and not ns.coreState("Display"))
local sync=0
ns.game.armed=function() return true end
ns.game.sync=function() error("injected") end
ns.game.stop=function() sync=sync+1 end
tick();assert(sync==1 and ns.latest()=="Game / SYNC")
""")
test("""
assert(p.action("save","a",true) and p.action("bind","a",true))
local b=p.db.bindings[104];p.db.bindings[104]=nil
assert(p.action("rename","a",true,"b"))
p.db.bindings[104]=b;cmd("right");fire("PLAYER_SPECIALIZATION_CHANGED","player")
assert(b.name=="b" and not DunningMinimalT1DB.right)
p.db.bindings[104]=nil;assert(p.action("delete","b",true,"b") and p.action("save","b",true))
p.db.bindings[104]=b;cmd("right");fire("PLAYER_SPECIALIZATION_CHANGED","player")
assert(DunningMinimalT1DB.right)
""")
test("""
cmd("studio");ns.edit("center");ns.edit("apply");cmd("layout pin")
local d=DunningMinimalT1Layouts
local k=next(d.views);assert(d.pins[k])
for i=1,32 do w=1920+i;cmd("studio");ns.edit("center");ns.edit("apply") end
local n=0;for _ in pairs(d.views) do n=n+1 end
assert(n==11 and #d.recent==10 and d.views[k])
d.views["legacy"]={};cmd("layout prune");assert(d.archive.legacy and not d.views.legacy)
cmd("layout recover");assert(d.views.legacy and not d.archive)
""")
test("""
for i=1,30 do
 cmd("game");assert(ns.host==DunningGamePanel1)
 ns.game.search("auto");ns.game.close();assert(not ns.host)
 for _,o in ipairs(items) do assert(not o.duAction and not o.OnTextChanged) end
 cmd("profiles");assert(ns.host==DunningProfilePanel);cmd("compat");assert(ns.host==DunningCompatPanel)
 cmd("studio");assert(ns.host==DunningStudio2);ns.edit("cancel");assert(not ns.host)
 cmd("diag");assert(ns.liveHealth);tick();ns.closeDashboard();assert(not ns.liveHealth and not ns.host)
end
assert(#items<=160 and timers==1)
""","""
local old=CreateFrame
function CreateFrame(...)
 local f=old(...)
 function f:SetParent(v) self.owner=v end
 function f:Hide() if self.shown then self.shown=false;if self.OnHide then self:OnHide() end end end
 return f
end
""")
print("PASS 3.4 snapshots, bounded log, retry fault inside recovery, sync failure, cross-character rename, deleted binding, 10 recent + pins, legacy archive, OnHide cleanup")

from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
test("""
local loader=LoadAddOn
for _,name in ipairs({"Duplicate","Display"}) do
 LoadAddOn=function()
  local c=DunningMinimalT133Bridge
  c.utilityReady=true
  c.register(name,print,print)
  c.register(name,print,print)
  return true
 end
 assert(not ns.options("utility") and not ns.utilityReady and not ns.registered("Duplicate") and not DunningMinimalT133Bridge)
end
LoadAddOn=loader;assert(ns.options("utility") and timers==1)
assert(ns.options("game") and not rawget(ns.game,"list"))
local g=ns.game
assert(#g.list==45 and not getmetatable(g))
for i,d in ipairs(g.list) do assert(g.by[d.key]==d and #d.values>=2) end
""")
test("""
local order=""
local faults={Display=true,Coordinates=true}
local function read() return {hud=true,coords=true} end
for _,name in ipairs({"Coordinates","Display"}) do
 local m={name=name,apply=function() order=order..name end}
 ns.schedule(m,read,faults);ns.schedule(m,read,faults)
end
assert(#calls==2)
combat=true;pop(3);pop(3);assert(order=="")
combat=false;ns.resumeRecovery();ns.resumeRecovery()
assert(order=="DisplayCoordinates" and not next(faults))
local m={name="Display",apply=error}
faults.Display=true;ns.schedule(m,read,faults)
ns.cancelRecovery(faults);pop(3);assert(not faults.Display and not ns.coreState("Display"))
""")
test("""
cmd('studio');ns.edit('center')
local function value() return ns.previewLayout.hud end
ns.edit('s+');ns.edit('a-');ns.edit('undo')
assert(value().size==105 and value().alpha==100)
ns.edit('redo');assert(value().alpha==95)
ns.edit('undo');ns.edit('x+');ns.edit('redo')
assert(value().alpha==100 and stats.point[4]==961)
ns.edit('undo');ns.edit('undo');assert(value().size==100)
for i=1,30 do ns.edit('x+') end
for i=1,30 do ns.edit('undo') end
assert(math.abs(stats.point[4]-970)<.001)
ns.edit('cancel');assert(not ns.previewLayout)
""")
print('PASS 2.7 duplicate registrations, lazy catalog, combat recovery order, stale callback, branching and bounded history')


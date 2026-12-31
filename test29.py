from pathlib import Path
exec(Path(__file__).with_name('test24.py').read_text(encoding='utf-8-sig').split('test("""')[0])
native="""
local prev=CreateFrame
function CreateFrame(kind,...)
 local f=prev(kind,...)
 function f:SetWidth(n) self.w=n end
 function f:SetTextColor(...) self.tc={...} end
 function f:SetColorTexture(...) self.fill={...} end
 function f:SetJustifyV(x) self.j=x end
 if kind=="Button" then function f:SetFontString(t) self.label=t end end
 return f
end
function btn(s) for _,o in ipairs(items) do if o.shown and o.text==s and o.OnClick then return o end end;error(s) end
function mint(s) return btn(s).duFace.fill[1]==.345 end
"""
v=test("""
cmd('');assert(mint('All'));press('Display');assert(mint('Display'))
cmd('game');press('Beginner');assert(mint('Beginner') and writes==0);press('Apply (4)');press('Confirm (4)');assert(writes==4)
cmd('studio');assert(mint('HUD') and DunningStudio2.xGuide);ns.edit('grid');assert(not DunningStudio2.xGuide.shown);ns.edit('cancel')
cmd('diag');assert(DunningMinimalT1Health.shown);ns.closeDashboard()
local function cycle() cmd('');cmd('game');cmd('studio');ns.edit('cancel');cmd('diag');ns.closeDashboard() end
cycle();regions=#items;for i=1,50 do cycle() end;assert(regions==#items)
""",native)
print('PASS accented UI, confirmation, guides, 50 cycles; extended mock objects',v.globals().regions)
test("""GetFramerate=error;tick();tick();assert(ns.latest()=="fps / UNSTABLE",ns.latest())""")
test("""cmd('diag');for i=1,90 do mem=10+10*i;tick() end;assert(ns.memoryAlert and ns.autoStatus()=="LIGHT","rising");for i=1,20 do tick() end;assert(not ns.memoryAlert and ns.autoStatus()=="AUTO");for i=1,90 do mem=mem+10;tick() end;assert(ns.memoryAlert);GetAddOnMemoryUsage=nil;for i=1,20 do tick() end;assert(not ns.memoryAlert)""","function GetAddOnMemoryUsage() return mem or 10 end;function UpdateAddOnMemoryUsage()end")
print('PASS core warning and memory alert reset')


test("""assert(ns.sharedReady and stats.point[1]=="CENTER" and stats.point[4]==960 and stats.point[5]==540)""","""DunningMinimalT1Layouts={version=1,views={['1920x1080']={hud={x=.5,y=.5,size=100,alpha=100}}}}""")
test("""assert(ns.api.impact(true,true)>0 and DunningMinimalT1History.paths:sub(1,4)=="A29:")""","""DunningMinimalT1History={version=1,paths={fps="MISSING"}}""")
print("PASS saved layout login and legacy path conversion")

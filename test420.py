from pathlib import Path
exec(Path("launcher_test.py").read_text("utf8").split("for lang in")[0])
pre=pre+"""
function GetBuildInfo() return "12.1.7","71586","x",120107 end
function click(k)
 for _,b in ipairs(items) do if b.duKey==k and b.shown then b:OnClick();return end end
 error(k)
end
function art(v)
 local f=CreateFrame();f.alpha=v
 function f:GetAlpha() return self.alpha end
 function f:SetAlpha(a) assert(not combat);self.alpha=a end
 function f:CreateTexture()
  assert(not combat);local line=CreateFrame();self.line=line;return line
 end
 return f
end
MainActionBar=art(1);MainActionBar.LeftEndCap=art(.7);MainActionBar.RightEndCap=art(.9)
MinimapBorder=art(.8)
ChatFrame1=art(1);ChatFrame1Background=art(.6)
PlayerFrame=art(1);TargetFrame=art(1)
"""
for lang in 'koKR enUS frFR deDE esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
 l=boot(pre+"locale='"+lang+"'")
 l.execute("""
 cmd("hybrid");assert(ns.ui and ns.ui.swatch)
 click("lookmodern");assert(not ns.hybrid and ChatFrame1Background.alpha==.6)
 click("optimize")
 assert(ns.hybrid and ns.hybrid.id=="modern")
 assert(MainActionBar.LeftEndCap.alpha==0 and ChatFrame1Background.alpha==0 and PlayerFrame.line.shown)
 assert(MinimapBorder.alpha==.15 and MainActionBar.line.shown)
 click("lookchat");assert(ns.hybrid.chat and ChatFrame1Background.alpha==0)
 click("smart");assert(not ns.hybrid and ChatFrame1Background.alpha==.6 and MainActionBar.LeftEndCap.alpha==.7 and not PlayerFrame.line.shown)
 local n=#items
 for i=1,25 do
  click("lookheritage");click("optimize");assert(ns.hybrid.id=="heritage" and ns.themeName()=="Heritage")
  click("lookminimal");click("optimize");assert(ns.hybrid.idle and not stats.shown)
  combat=true;tick();assert(stats.shown);cmd("original");assert(ns.hybrid)
  combat=false;tick();assert(not stats.shown);click("smart");assert(stats.shown)
  click("lookmodern");click("optimize");click("lookoriginal");click("optimize");assert(not ns.hybrid)
 end
 assert(#items==n and timers==1 and DunningMinimalT1History.ERROR==0,#items.."/"..n.." errors "..DunningMinimalT1History.ERROR)
 click("lookmodern");click("optimize");ChatFrame1Background.alpha=.4;cmd("original")
 assert(ChatFrame1Background.alpha==.4 and not ns.hybrid)
 click("tab1");click("tab5");click("lookmodern");click("optimize")
 cmd("stock");assert(not MainActionBar.line.shown and MainActionBar.LeftEndCap.alpha==.7)
 cmd("stock");assert(MainActionBar.line.shown);cmd("original");assert(not MainActionBar.line.shown)
 """)
l=boot(pre+"DunningMinimalT1Prefs={version=1,done=true,hybrid={v=1,id='modern',caps=true,chat=true,base='minimal'}}")
l.execute("""assert(ChatFrame1Background.alpha==0);cmd('original');assert(ChatFrame1Background.alpha==.6 and ns.themeName()=='Minimal')""")
l=boot(pre)
l.execute("""
cmd("hybrid");click("lookmodern");click("optimize");assert(ns.hybrid)
MainActionBar.LeftEndCap.alpha=.33
cmd("original");assert(MainActionBar.LeftEndCap.alpha==.33 and not ns.hybrid)
click("lookminimal");cmd("original");assert(not ns.hybrid);click("optimize");assert(not ns.hybrid)
other="ElvUI";click("lookmodern");click("optimize")
assert(MainActionBar.LeftEndCap.alpha==.33 and ChatFrame1Background.alpha==.6 and not PlayerFrame.line.shown)
click("smart");other=nil
ChatFrame1Background.IsProtected=function() return true end
click("lookmodern");click("optimize");assert(ChatFrame1Background.alpha==.6)
click("smart");assert(not ns.hybrid)
""")
l=boot(pre+"PlayerFrame.CreateTexture=error")
l.execute("""cmd("hybrid");click("lookmodern");click("optimize");assert(not ns.hybrid and MainActionBar.LeftEndCap.alpha==.7 and not MainActionBar.line.shown)""")
l=boot(pre+'function GetBuildInfo() return "13.0","99999","x",130000 end')
l.execute("""cmd("hybrid");click("lookmodern");click("optimize");assert(not ns.hybrid and ChatFrame1Background.alpha==.6 and MainActionBar.LeftEndCap.alpha==.7)""")

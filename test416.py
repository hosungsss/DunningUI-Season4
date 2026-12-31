from pathlib import Path
exec(Path('test_alpha1.py').read_text(encoding="utf8").split("for locale in")[0])
for lang in "koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR".split():
 l=boot("locale='"+lang+"'")
 l.execute("""
 cmd('')
 function click(k)
 for _,b in ipairs(items) do if b.duKey==k and b.shown then b:OnClick();return end end
 error(k)
 end
 assert(not ns.smart())
 cmd("theme classic");assert(ns.themeName()=="Heritage");cmd("theme modern")
 click("theme");assert(ns.themeName()=="Heritage")
 click("theme");assert(ns.themeName()=="Minimal")
 click("theme");assert(ns.themeName()=="Modern")
 click("smart");assert(ns.smart())
 assert(ns.hudView():find("FPS"),ns.hudView())
 combat=true;tick();assert(not ns.hudView():find("FPS") and ns.hudView():find("ms"),ns.hudView())
 combat=false;tick();assert(ns.hudView():find("FPS"))
 click("tab4")
 local cfg=ns.state()
 local n=#items
 for i,k in ipairs({"TANK","HEALER","MELEE","RANGED","WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST","DEATHKNIGHT","SHAMAN","MAGE","WARLOCK","MONK","DRUID","DEMONHUNTER","EVOKER"}) do
 if i==10 then click("more") end
 click(k)
 local v=ns.state()
 assert(v.hud and v.repair==cfg.repair and v.sell==cfg.sell and v.destroy==cfg.destroy)
 if k=="HEALER" then assert(v.latency and not v.fps) end
 if k=="MELEE" then assert(v.fps and not v.latency and v.right) end
 end
 click("undo");assert(ns.state().right)
 click("more");click("HEALER");click("undo");assert(ns.state().fps)
 assert(#items==n and timers==1)
 click("smart");assert(not ns.smart())
 """)

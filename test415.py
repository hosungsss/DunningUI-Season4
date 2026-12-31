from pathlib import Path
exec(Path('test_alpha1.py').read_text(encoding="utf8").split("for locale in")[0])
for lang in "koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR".split():
 l=boot("locale='"+lang+"'")
 l.execute("""
 cmd('')
 function button(k)
 for _,b in ipairs(items) do if b.duKey==k and b.shown then return b end end
 error(k)
 end
 function search(v)
 for _,b in ipairs(items) do if b.OnTextChanged then b.GetText=function() return v end;b:OnTextChanged();return end end
 error("finder")
 end
 button('tab3'):OnClick();button('repair');button('sell')
 button('tab2'):OnClick();button('latency')
 search("zzzzz");assert(not pcall(button,"hud"))
 search("repair");button("repair")
 search("");button("hud")
 local n=#items
 for i=1,30 do button('tab1'):OnClick();button('tab2'):OnClick();button('tab3'):OnClick() end
 assert(#items==n)
 """)
 if lang=="enUS":
  l.execute("""search("a");button("more"):OnClick();assert(button("more").text:find("2 / 2"));button("more"):OnClick();search("repair");button("repair")""")
 if lang=="koKR":
  l.execute("""search("zzzzz");local ok=false;for _,b in ipairs(items) do if b.text and b.text:find("검색 결과 없음") then ok=true end end;assert(ok)""")

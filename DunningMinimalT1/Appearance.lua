local _,C=...
local A,t=C.api,C.t
local colors={modern="|cff58f2cf",heritage="|cffffb847",minimal="|cffdddddf"}


local theme,prefs,offer="modern"
function C.color() return colors[theme] end
function C.themeName() return theme=="modern" and "Modern" or theme=="heritage" and "Heritage" or "Minimal" end
function C.initPrefs(fresh)
	local p=DunningMinimalT1Prefs
	if p==nil then p={version=1,done=not fresh};DunningMinimalT1Prefs=p end
	if type(p)~="table" or p.version~=1 then return end
	prefs=p
	theme=colors[p.theme] and p.theme or "modern"
	offer=p.done==false
 if A.mode(nil,true)~="READ_ONLY" and not C.futureDB and type(p.hybrid)=="table" and p.hybrid.v==1 and (p.hybrid.id=="modern" or p.hybrid.id=="heritage" or p.hybrid.id=="minimal") then C.hybrid=p.hybrid end
end
function C.chooseTheme(id)
 if colors[id] then theme=id;if prefs then prefs.theme=id end;return true end
end
function C.finishWelcome() offer=false;if prefs then prefs.done=true end end

C.listen("Welcome","PLAYER_ENTERING_WORLD",function()
	if offer and not A.combat() and C.options() then offer=false;C.showSetup() end
end)

function C.smart(toggle)
 if not prefs then return false end
 if toggle and not C.api.combat() and not C.futureDB then
  prefs.smart=prefs.smart~=true
  C.rebind()
 end
 return prefs.smart==true
end

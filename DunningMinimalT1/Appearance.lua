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
end
function C.setTheme(id)
	if A.combat() then return end
	id=id or (theme=="modern" and "heritage" or theme=="heritage" and "minimal" or "modern")
	if not colors[id] then return end
	theme=id
	if prefs then prefs.theme=id end
	if C.repaint then C.repaint() end
	if C.tint then pcall(C.tint) end
	if C.menuTheme then C.menuTheme() end
end

function C.finishWelcome() offer=false;if prefs then prefs.done=true end end

C.listen("Welcome","PLAYER_ENTERING_WORLD",function()
	if offer and not A.combat() and C.options() then offer=false;C.showSetup() end
end)

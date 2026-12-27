local C=DunningMinimalT133Bridge
if not C then return end
local panel,options,status,ready
local controls={}
local resetArmed=false
local t=C.t
local page=1
local filter=""
local finder
local groups={"hud sell repair move url coords advanced diag fps","hud fps latency bags right coords gryphon move advanced","sell repair url links advanced diag conflicts"}
local extras="hud fps latency bags right positions conflicts advanced diag"
local slots={}
local tabs={t("전체|All"),t("화면|Display"),t("편의 기능|Utilities")}
function C.menuTheme()
	if not ready or C.host~=panel then return end
	controls.theme:SetText(C.color()..C.themeName().."|r")
	for i,label in ipairs(tabs) do local b=controls["tab"..i];b:SetText(label);C.accent(b,i==page) end
end
local L=C.labels
function C.close() if panel then pcall(panel.Hide,panel) end end
function C.loadButton()
	if ready and C.host==panel then C.accent(controls.optimize,C.autoEnabled());controls.optimize:SetText(t("자동 최적화 |Optimize ")..(C.autoEnabled() and "ON" or "OFF")) end
end
local function render()
	C.loadButton()
	resetArmed=false
	panel:SetHeight(562)
	local parent=UIParent
	if panel.SetScale and parent.GetWidth and parent.GetHeight then
		local db=C.profiles.db
		local scale=db and db.scale
		if type(scale)~="number" or not (scale>=.75 and scale<=1.25) then scale=1 end
		panel:SetScale(math.min(scale,parent:GetWidth()/556,parent:GetHeight()/582))
	end
	C.menuTheme()
	status:SetText("|cff58f2cfDUNNING|r  /  3.4 Final   "..(options.stock and "BLIZZARD" or options.safe and "SAFE" or "ALPHA"))
	local list=page==1 and options.advanced and extras or groups[page]
	if filter~="" then list=groups[1].." gryphon links latency bags right positions conflicts" end
	local i=0
	for key in list:gmatch("%a+") do
		if filter=="" or (L[key].." "..key):lower():find(filter,1,true) then
			i=i+1
			local b=slots[i]
			if not b then status:SetText(t("검색어 추가|Refine search"));break end
			b.duKey=key
			local mark=""
			if options[key]~=nil then
				local group=(key=="sell" or key=="repair") and "vendor" or key
				local pause=key~="advanced" and (options.stock or options.safe or C.conflict(group))
				mark=options[key] and (pause and "  |cffffbf69?|r" or "  |cff58f2cfON|r") or "  |cff89939eOFF|r"
			end
			b:SetText(L[key]..mark);b:Show()
		end
	end
	for j=i+1,#slots do slots[j].duKey=nil;slots[j]:SetText("");slots[j]:Hide() end
	controls.stock:SetText(options.stock and "DunningUI" or L.stock)
end
local builds=0
local function build()
	if not ready then
		if builds>=3 then error("reload required") end
		builds=builds+1
		local name=builds==1 and "DunningMinimalT1Menu" or "DunningMinimalT1Menu"..builds
		panel=C.dialog(name,536,436)

	end
	C.mount(panel,nil,536)
	status=C.label(20,-19,"","GameFontNormalLarge")
	local function invokeControl(b)
			local key=b.duKey
			if key=="zoom1" or key=="zoom2" then
				local db=C.profiles.db
				if db then
					local n=type(db.scale)=="number" and db.scale or 1
					db.scale=math.min(1.25,math.max(.75,n+(key=="zoom1" and -.05 or .05)))
					pcall(render)
				end
				return
			elseif key=="about" then
		print("DunningUI 4.0.0-alpha.3.4.1 / Azshara Horde / 더닝")
		print("3.4 Game Center / Core 3.9 / Profiles / Studio 3.9")
		print("Google: 더닝UI   https://github.com/hosungsss/DunningUI-Season4")
		if C.options("diagnostics") then C.tools("github") end
				return
			end
			if key=="reset" and not resetArmed then
				resetArmed=true;b:SetText(t("초기화 확정|Confirm reset"));return
			elseif resetArmed then resetArmed=false;controls.reset:SetText(L.reset) end
			if key and key:match("^tab") then filter="";finder:SetText("");page=tonumber(key:sub(4));pcall(render);return end
			if not key then C.close();return end
			if key=="diag" or key=="links" then C.close() end
			if key=="advanced" then finder:SetText("");filter="";page=1 end
			C.command(key)
		end
	local function button(x,y,w,key,anchor)
		local b=C.button(x,y,w,L[key] or "X",invokeControl,anchor,29)
		b.duKey=key
		if key then controls[key]=b end
	end
	L.studio="UI Studio 3.9";L.check=L.client;L.game=t("게임 설정|Game settings")
	button(490,-12,30)
	for i,k in ipairs({"studio","game","optimize","check"}) do button(18+(i-1)*126,-56,121,k) end
	C.label(23,138,t("검색 · Enter로 게임 설정 검색|Search · Enter for game options"),"GameFontHighlightSmall","BOTTOMLEFT")
	finder=C.input(273,131,240,45)
	finder:SetScript("OnTextChanged",function(self)
		if not self.GetText or C.api.combat() then return end
		local s=self:GetText()
		if not C.api.restricted(s) and type(s)=="string" then filter=s:lower();page=1;pcall(render) end
	end)
	finder:SetScript("OnEnterPressed",function(self)
		self:ClearFocus()
		if filter~="" and not C.api.combat() then C.command("find "..filter) end
	end)
	finder:SetScript("OnEscapePressed",function(self) self:SetText("");self:ClearFocus() end)
	L.profiles=t("개인 프로필|Profiles")
	L.compat=t("애드온 호환성|Compatibility")
	button(18,91,245,"profiles","BOTTOMLEFT");button(273,91,245,"compat","BOTTOMLEFT")
	if panel.SetMovable and panel.GetCenter then
		panel:SetMovable(true);panel:RegisterForDrag("LeftButton")
		if panel.SetClampedToScreen then panel:SetClampedToScreen(true) end
		local root=UIParent
		local db=C.profiles.db
		local function save()
			panel:StopMovingOrSizing()
			local x,y=panel:GetCenter()
			if db and type(x)=="number" and type(y)=="number" and not C.api.restricted(x) and not C.api.restricted(y) then
				local s=panel:GetScale()
				db.x=x*s/root:GetWidth();db.y=y*s/root:GetHeight()
			end
		end
		panel:SetScript("OnDragStart",function() if not C.api.combat() then panel:StartMoving() end end)
		panel:SetScript("OnDragStop",function() pcall(save) end)
		
	end
	L.setup=t("시작 안내|Setup")
	for i,k in ipairs({"tab1","tab2","tab3","theme","setup"}) do button(18+(i-1)*101,-106,96,k) end
	for i=1,9 do slots[i]=C.button(18+((i-1)%2)*255,-151-math.floor((i-1)/2)*34,245,"",invokeControl,nil,29) end
	C.label(22,69,L.shift,"GameFontHighlightSmall","BOTTOMLEFT")
	for i=1,2 do
		local k="zoom"..i
		button(360+(i-1)*32,-13,31,k)
		controls[k]:SetText(i==1 and "-" or "+")

	end
	button(430,-13,55,"about")
	controls.about:SetText(t("정보|About"))

	C.label(22,52,t("아즈샤라 호드 더닝   ·   Google 검색  더닝UI   ·   /dmin report|Dunning, Azshara Horde   ·   Google  더닝UI   ·   /dmin report"),"GameFontHighlightSmall","BOTTOMLEFT")
	for i,k in ipairs({"stock","undo","reset"}) do button(18+(i-1)*169,19,162,k,"BOTTOMLEFT") end
	panel:SetScript("OnHide",function() if panel.StopMovingOrSizing then pcall(panel.StopMovingOrSizing,panel) end;C.release(panel);controls={};slots={} end)
	ready=true
end
function C.open()
	if not ready or C.host~=panel then
		if panel then pcall(panel.Hide,panel) end
		build()
	end
	if panel:IsShown() then C.close() else
		filter="";finder:SetText("");render()
		local db=C.profiles.db
		if panel.GetScale and db and type(db.x)=="number" and type(db.y)=="number" and db.x>=0 and db.x<=1 and db.y>=0 and db.y<=1 then
			local r=UIParent;local s=panel:GetScale()
			panel:ClearAllPoints();panel:SetPoint("CENTER",r,"BOTTOMLEFT",db.x*r:GetWidth()/s,db.y*r:GetHeight()/s)
		end
		panel:Show()
	end
end
function C.findSetting(s)
	if s=="studio" or s=="profiles" or s=="compat" or s=="diag" then C.command(s) elseif C.options("game") then C.game.search(s) end
end
function C.renderMenu(cfg)
	options=cfg
	if ready and C.host==panel and panel:IsShown() then render() end
end

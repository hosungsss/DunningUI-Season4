local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local U=C.ui
local panel,options,status
local controls
local resetArmed=false
local t=C.t
local page=1
local filter,offset="",0
local finder
local groups={"hud sell repair move url coords advanced diag fps","hud fps latency bags right coords gryphon move advanced","sell repair destroy url links conflicts compat check setup"}
local searchKeys=groups[1].." destroy gryphon links latency bags right positions conflicts"
local extras="hud fps latency bags right positions conflicts advanced diag"

local tabs={t("전체|All"),t("화면|Display"),t("편의 기능|Utilities"),t("프리셋|Presets"),t("디자인|Design")}
local presets=" TANK1 HEALER2 MELEE3 RANGED4 WARRIOR1 PALADIN1 HUNTER4 ROGUE3 PRIEST2 DEATHKNIGHT1 SHAMAN2 MAGE4 WARLOCK4 MONK3 DRUID2 DEMONHUNTER3 EVOKER4 "
local function role(key)
 if key and key:match("^[A-Z]+$") then return tonumber(presets:match(" "..key.."(%d) ")) end
end

local function caption(key)
 if key=="TANK" then return t("방어|Tank") elseif key=="HEALER" then return t("치유|Healer") elseif key=="MELEE" then return t("근접|Melee") elseif key=="RANGED" then return t("원거리|Ranged") end
 return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[key] or key
end
local function preview()
 if page==5 then return end
 if not panel or C.host~=panel or not controls then return end
 local live,ms,net=C.hudView()
 local smart=C.smart()
 controls.live:SetText("HUD   /   "..(live or "OFF")..(smart and live and ms and ("     "..t("전투|Combat").."   "..ms..(net and " ms" or " FPS")) or ""))
 controls.smart:SetText(t("전투 간소화 |Smart HUD ")..(smart and "ON" or "OFF"))
 U.accent(controls.smart,smart)
end
function C.menuTheme()
	if not panel or C.host~=panel then return end
	controls.theme:SetText(C.color()..(C.themeName()=="Heritage" and "Classic" or C.themeName()).."|r")
	for i,label in ipairs(tabs) do local b=controls["tab"..i];b:SetText(label);U.accent(b,filter=="" and i==page) end
end
local L=C.labels

local credits="\n\n"..t("아즈샤라 호드 더닝   ·   Google 검색  더닝UI   ·   /dmin report|Dunning, Azshara Horde   ·   Google  더닝UI   ·   /dmin report")
function C.close() if panel then pcall(panel.Hide,panel);C.previewHUD=nil end end
function C.loadButton()
	if panel and controls and C.host==panel then U.accent(controls.optimize,C.autoEnabled());controls.optimize:SetText(t("자동 최적화 |Optimize ")..(C.autoEnabled() and "ON" or "OFF")) end
end
local draftLook
local designs={original="Original",heritage="Classic",modern="Modern",minimal="Minimal"}
local function editLook(id)
 if not id then draftLook=C.hybrid or {id="original"};return end
 local modern=id=="modern"
 local lite=id=="minimal"
 draftLook={id=id,caps=modern or lite,bar=not lite and id~="original",units=modern,map=modern or lite,chat=modern or lite,idle=lite}
end

local function placeTheme(native)
 local b=controls.theme
 b:ClearAllPoints()
 b:SetPoint("TOPLEFT",native and 504 or 20,native and -65 or -503)
 b:SetSize(native and 276 or 164,29)
 if b.duText then b.duText:SetWidth(native and 270 or 158) end
 b.duKey=native and "native" or "theme"
 b:Show()
end
local remaining
local function cancel()
 if remaining then panel:SetScript("OnUpdate",nil);remaining=nil end
end
local function render(part)
 cancel()
 local tone=C.color()
 if not part then
	C.loadButton()
	resetArmed=false
	panel:SetHeight(554)
	local parent=UIParent
	if panel.SetScale and parent.GetWidth and parent.GetHeight then
		local db=C.profiles.db
		local scale=db and db.scale
		if type(scale)~="number" or not (scale>=.75 and scale<=1.25) then scale=1 end
		panel:SetScale(math.min(scale,parent:GetWidth()/820,parent:GetHeight()/574))
	end
	C.menuTheme()
 status:SetText("|TInterface\\AddOns\\DunningMinimalT1\\Icon.tga:22:22|t  DUNNING"..tone.."UI|r   |cff95a7b7 4.5.2|r   "..(options.stock and "BLIZZARD" or options.safe and "SAFE" or C.autoStatus()))
 controls.reset:SetText(L.reset)
 if page==5 then do
 if not draftLook then editLook() end
 local id=draftLook.id
 local color=id=="original" and (C.hybrid and C.hybrid.base or C.themeName():lower()) or id
 if not U.palette[color] then color="modern" end
 local shade=U.palette[color][8]
 U.sample(color)
 finder:ClearFocus();finder:Hide()
 controls.hint:SetText(t("디자인 미리보기   /   |Preview   /   ")..shade..designs[id].."|r")
 placeTheme(true);controls.theme:SetText(L.native)
 local i=0
 for k in ("original heritage modern minimal caps bar map chat units idle"):gmatch("%a+") do
  i=i+1
  local b=controls[i] or controls.more
  b.duKey="look"..k
  if designs[k] then
   b:SetText(designs[k]);U.accent(b,id==k);b:Show()
  elseif id=="original" then b:Hide()
  else
   local name=k=="caps" and t("독수리 숨김|Hide gryphons") or k=="bar" and t("단축바 강조선|Bar accent") or k=="map" and t("미니맵 간소화|Simplify minimap") or k=="chat" and t("채팅 배경 투명화|Clear chat background") or k=="units" and t("플레이어 · 대상 강조선|Unit accents") or t("비전투 HUD 숨김|Hide idle HUD")
   U.accent(b,false);b:SetText(name..(draftLook[k] and "   "..shade.."ON|r" or "   |cff95a7b7OFF|r"));b:Show()
  end
 end
 controls.optimize:SetText(t("디자인 적용|Apply style"));U.accent(controls.optimize,true)
 controls.smart:SetText(t("원본 복원|Restore original"));U.accent(controls.smart,false)
 controls.live:SetText(t("현재 적용  |Active  ")..designs[C.hybrid and C.hybrid.id or "original"].."     /     "..shade.."HUD   "..(draftLook.idle and t("전투 중|Combat only") or t("기존 설정|Current settings")).."|r")
 controls.help:SetText((t("기본 프레임 유지  ·  단축바와 시전바 위치는 편집 모드에서 변경|Blizzard frames retained. Use Edit Mode to move bars."))..credits)
 controls.stock:SetText(options.stock and "DunningUI" or L.stock)
end;return end
 if U.swatch then U.sample(nil);C.menuTheme();C.loadButton() end
 if controls.theme.duKey=="native" then placeTheme(false) end
 finder:Show()
 controls.more.duKey="more"
 for i=1,9 do if controls[i].duOn then U.accent(controls[i],false) end end
 preview()
 end
 local list=page==4 and presets or page==1 and options.advanced and extras or groups[page]
 if filter~="" then list=searchKeys end
 local i,total=0,0
 for key in list:gmatch("%a+") do
  local title=L[key]
  if filter=="" or key:find(filter,1,true) or title:lower():find(filter,1,true) or (filter:find(" ",1,true) and (title.." "..key):lower():find(filter,1,true)) then
   total=total+1
   if total>offset and i<9 then
    i=i+1
    local b=controls[i]
    local mark="   |cff96acbe>|r"
    if options[key]~=nil then
     local pause=key~="advanced" and (options.stock or options.safe or C.conflict(key))
     local on=options[key];if key=="gryphon" and C.hybrid then on=C.hybrid.caps end
     mark=on and (pause and "   |cffffbf69?|r" or "   "..tone.."ON|r") or "   |cff95a7b7OFF|r"
    end
    if not part or b.duKey~=key then
    b.duKey=key
    local m=page==4 and role(key)
    if m then
     b:SetText(caption(key).."   |cff9baebe"..(m==1 and "FPS + ms  L" or m==2 and "ms  L" or m==3 and "FPS  R" or "FPS + ms  R").."|r")
    else b:SetText(title..mark) end
    b:Show()
    end
   end
  end
 end
 for j=i+1,9 do local b=controls[j];if not part or b.duKey then b.duKey=nil;b:SetText("");b:Hide() end end
 if total>9 then
  controls.more:SetText(offset==0 and "1 / 2    >" or "<    2 / 2");controls.more:Show()
 else controls.more:Hide() end
 controls.hint:SetText(total==0 and t("검색 결과 없음  ·  Esc|No results  ·  Esc") or t("검색  /  Enter로 게임 설정 열기|Search  /  Enter for game settings"))
	 if part then return end
 controls.help:SetText((page==4 and t("HUD 표시와 기본 위치만 변경  ·  L 왼쪽 / R 오른쪽|HUD metrics and default side only  ·  L left / R right") or L.shift)..credits)
 controls.stock:SetText(options.stock and "DunningUI" or L.stock)
end

-- A short, visible-only delay during a real typing burst.
local function flush(_,dt)
 if not remaining then return end
 remaining=remaining-dt
 if remaining>0 then return end
 cancel()
 if controls and C.host==panel and not A.combat() then render(true) end
end
local function changed(self,user)
 if self~=finder or not self.GetText or A.combat() then return end
 local s=self:GetText()
 if A.restricted(s) or type(s)~="string" then return end
 s=s:lower()
 if filter==s then return end
 local partial=filter~="" and s~="" and page==1
 offset,filter,page=0,s,1
 if partial and user then
  if not remaining then panel:SetScript("OnUpdate",flush) end
  remaining=.1
 else pcall(render) end
end
local function enter(self)
 self:ClearFocus()
 if filter~="" and not A.combat() then C.command("find "..filter) end
end
local function escape(self) self:SetText("");self:ClearFocus() end
local function invokeControl(b,mouse)
 if remaining then
  local key=b.duKey
  render(true)
  if b.duKey~=key then return end
 end
			local key=b.duKey
   if key=="gryphon" and C.hybrid then C.openStyles();return end
   if key=="native" then
    if not A.restricted(EditModeManagerFrame) and EditModeManagerFrame then
     C.close();A.call("showPanel",EditModeManagerFrame)
    else controls.hint:SetText(t("편집 모드 사용 불가|Edit Mode unavailable")) end
    return
   end
   if page==5 and key then
    if key:sub(1,4)=="look" then
     local k=key:sub(5)
     if designs[k] then editLook(k)
     elseif draftLook and draftLook.id~="original" then
      if draftLook==C.hybrid then
       local tmp={};for name,val in pairs(draftLook) do tmp[name]=val end;draftLook=tmp
      end
      draftLook[k]=not draftLook[k]
     end
     render();return
    end
    if key=="optimize" or key=="smart" then
     local target=key=="optimize" and draftLook.id~="original" and draftLook or nil
     local ok=C.options("utility") and C.applyLook and C.applyLook(target)
     if ok then editLook();render()
     else controls.hint:SetText(t("적용 보류  /dmin health|Paused  /dmin health")) end
     return
    end
    if key=="theme" then return end
   end
   if key=="smart" then C.smart(true);preview();return end
   if key=="theme" then if C.hybrid then C.openStyles() else C.setTheme();render() end;return end
   local m=page==4 and role(key)
   if m then
    local v=C.state()
    v.hud=true;v.fps=m~=2;v.latency=m~=3;v.right=m>=3
    if C.applyProfile(v) then
     render();controls.hint:SetText(C.color()..caption(key).."|r   /   "..L.undo)
    else controls.hint:SetText(t("현재 적용 불가|Cannot apply now")) end
    return
   end
   if key=="more" then offset=9-offset;render();return end
			if key=="zoom" then
				local db=C.profiles.db
				if db then
					local n=type(db.scale)=="number" and db.scale or 1
					db.scale=math.min(1.25,math.max(.75,n+(mouse=="RightButton" and .05 or -.05)))
					pcall(render)
				end
				return
			elseif key=="about" then
		print("DunningUI 4.5.2 / Azshara Horde / 더닝")
		print("4.5.2 Game Center / Core 7.0 / Profiles / Studio 4.5.2")
		print("Google: 더닝UI   /dmin github")
		if C.options("diagnostics") then C.tools("github") end
				return
			end
			if key=="reset" and not resetArmed then
				resetArmed=true;b:SetText(t("초기화 확정|Confirm reset"));return
			elseif resetArmed then resetArmed=false;controls.reset:SetText(L.reset) end
			if key and key:match("^tab") then offset=0;filter="";finder:SetText("");page=tonumber(key:sub(4));draftLook=nil;pcall(render);return end
			if not key then C.close();return end
			if key=="diag" or key=="links" then C.close() end
			if key=="advanced" then filter="";finder:SetText("");offset=0;page=1 end
			C.command(key)
		end

 local function button(x,y,w,key,anchor)
  local b=U.button(x,y,w,L[key] or "X",invokeControl,anchor,29)
  b.duKey=key;if key then controls[key]=b end
 end
local function buildMenu()
  panel=U.dialog("DunningMinimalT1Menu",800,554)
 if panel.SetMovable and panel.GetCenter then

		panel:SetMovable(true);panel:RegisterForDrag("LeftButton")
		if panel.SetClampedToScreen then panel:SetClampedToScreen(true) end
		local root=UIParent
		local db=C.profiles.db
		local function save()
			panel:StopMovingOrSizing()
			local x,y=panel:GetCenter()
			if db and type(x)=="number" and type(y)=="number" and not A.restricted(x) and not A.restricted(y) then
				local s=panel:GetScale()
				db.x=x*s/root:GetWidth();db.y=y*s/root:GetHeight()
			end
		end
		panel:SetScript("OnDragStart",function() if not A.combat() then panel:StartMoving() end end)
		panel:SetScript("OnDragStop",function() pcall(save) end)

	end

	panel.duClear=function() cancel();controls,finder,status,draftLook,C.previewHUD=nil;filter="" end
 panel:SetScript("OnHide",function() if panel.StopMovingOrSizing then pcall(panel.StopMovingOrSizing,panel) end;U.release(panel) end)

L.studio="UI Studio 4.5.2";L.check=L.client;L.game=t("게임 설정|Game settings")
		L.setup=t("시작 안내|Setup")
 L.native=t("블리자드 편집 모드|Blizzard Edit Mode")
 L.profiles=t("개인 프로필|Profiles")
 L.compat=t("애드온 호환성|Compatibility")

end
function C.open()
	if not panel or C.host~=panel then
		if panel then pcall(panel.Hide,panel) end
		do
 if not panel then buildMenu();buildMenu=nil end
	U.mount(panel)
 controls={}

	status=U.label(20,-19,"","GameFontNormalLarge")
	 for x,y,w,key in ("746,14,34,;20,281,164,studio;20,323,164,game;20,503,164,theme;220,335,276,optimize;504,335,276,smart;20,365,164,profiles;"):gmatch("(%d+),(%d+),(%d+),(%a*);") do
  button(tonumber(x),-tonumber(y),tonumber(w),key~="" and key or nil)
 end
 controls.live=U.label(220,-390,"","GameFontHighlightSmall")
 controls.hint=U.label(220,-74,"","GameFontHighlightSmall")
	finder=U.input(500,-65,275,45)
	finder:SetScript("OnTextChanged",changed)
 finder:SetScript("OnEnterPressed",enter)
 finder:SetScript("OnEscapePressed",escape)

for i=1,5 do button(20,-65-(i-1)*40,164,"tab"..i) end
	for i=1,9 do controls[i]=U.button(220+((i-1)%2)*284,-121-math.floor((i-1)/2)*38,276,"",invokeControl,nil,32) end

	button(504,-273,276,"more")
 controls.help=U.label(220,80,"","GameFontHighlightSmall","BOTTOMLEFT")

 button(568,-14,84,"zoom");button(660,-14,78,"about")
 local z=controls.zoom
 z:SetText(t("좌− 우+|L− R+"))
 if z.RegisterForClicks then z:RegisterForClicks("LeftButtonUp","RightButtonUp");z.duDual=true end

	controls.about:SetText(t("정보|About"))

	local x=220;for k in ("stock undo reset"):gmatch("%a+") do button(x,22,180,k,"BOTTOMLEFT");x=x+190 end

end
	end
	if panel:IsShown() then C.close() else
		offset=0;filter="";draftLook=nil;finder:SetText("");render()
		local db=C.profiles.db
		if panel.GetScale and db and type(db.x)=="number" and type(db.y)=="number" and db.x>=0 and db.x<=1 and db.y>=0 and db.y<=1 then
			local r=UIParent;local s=panel:GetScale()
			panel:ClearAllPoints();panel:SetPoint("CENTER",r,"BOTTOMLEFT",db.x*r:GetWidth()/s,db.y*r:GetHeight()/s)
		end
		C.previewHUD=preview;panel:Show()
	end
end
function C.clearDesignPreview()
 draftLook=nil
 if page==5 and panel and C.host==panel then render() end
end
function C.openStyles()
 if not panel or C.host~=panel or not panel:IsShown() then C.command("") end
 if panel and C.host==panel then
  filter="";finder:SetText("");offset=0;page=5;draftLook=nil;render()
 end
end
function C.findSetting(s)
	if s=="studio" or s=="profiles" or s=="compat" or s=="diag" then C.command(s) elseif C.options("game") then C.game.search(s) end
end
function C.renderMenu(cfg)
	options=cfg
	if panel and controls and C.host==panel and panel:IsShown() then render() end
end

function C.quickCanBorrow() return panel and C.host==panel and page~=5 and filter=="" end

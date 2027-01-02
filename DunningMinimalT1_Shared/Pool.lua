local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local U={poolVersion=8}
C.ui=U
-- One movable content layer. Only our non-protected dialogs borrow these widgets.
local stage,bg,edge
local copy
local buttons,labels,inputs={},{},{}
local nb,nl,ni=0,0,0
local function clicked(b,...)
	if not A.combat() and b.duAction and not pcall(b.duAction,b,...) then
		print("DunningUI: /dmin check")
	end
end
-- Tint existing button faces without allocating extra highlight textures.
local function hover(b)
 U.accent(b,b.duOn,true)
 if b.duTip and U.showTip then U.showTip(b) end
end
local function leave(b)
 U.accent(b,b.duOn)
 if b.duTip and GameTooltip and (not GameTooltip.IsOwned or GameTooltip:IsOwned(b)) then GameTooltip:Hide() end
end
function U.release(f)
	if not f or C.host~=f then return end
	C.host=nil
 if f.duClear then f.duClear() end
 U.swatch=nil
	stage:Hide()

	if C.releaseRows then C.releaseRows(f) end

	for i=1,nb do
		local b=buttons[i]
		if b.duDual then b:RegisterForClicks("LeftButtonUp");b.duDual=nil end
		if b.action then b.action=nil end
  if b.caption then b.caption=nil end
  if b.lang then b.lang=nil end
  if b.duKey then b.duKey=nil end
  if b.duFace then b.duOn,b.duPaint=nil,nil end

  b.duAction=nil;b:Hide();b:ClearAllPoints()
		if b.duTip then if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(b) then GameTooltip:Hide() end;b.duTip=nil;if not b.duFace then b:SetScript("OnEnter",nil);b:SetScript("OnLeave",nil) end end

  b:SetText("")
	end
	for i=1,nl do
		local l=labels[i];l:Hide();l:SetText("");l:ClearAllPoints()
	end
	for i=1,ni do
		-- Clear every borrowed editor before changing its text.
		local e=inputs[i];e:SetScript("OnTextChanged",nil);e:SetScript("OnEnterPressed",nil);e:SetScript("OnEscapePressed",nil)
		e:ClearFocus();e:Hide();e:SetText("");e:ClearAllPoints()
  if e.SetCursorPosition then e:SetCursorPosition(0) end
	end
	nb,nl,ni=0,0,0
end
-- One owner for transient control references. Never retain the last screen's map.
local function createStage(parent)
 local f=assert(A.frame("Frame",nil,parent))
 f:Hide()
 bg=f:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints()
 edge=f:CreateTexture(nil,"BORDER");edge:SetPoint("TOPLEFT");edge:SetPoint("TOPRIGHT");edge:SetHeight(2)
 stage=f
end
function U.mount(f,bar)
	if C.host then
		local old=C.host
		if old~=f and old:IsShown() then old:Hide() end
		U.release(old)
	end
	local parent=f
	if not stage then createStage(parent);createStage=nil end
 stage:ClearAllPoints()
	if stage.SetParent then stage:SetParent(parent) end
	if stage.SetFrameLevel and parent.GetFrameLevel then stage:SetFrameLevel(parent:GetFrameLevel()+1) end
	stage:EnableMouse(not not bar)
 if bar then
  stage:SetSize(636,303)
  stage:SetPoint(f.low and "BOTTOM" or "TOP",0,f.low and 10 or -10)
  f.bar=stage
 else
  if stage.SetScale then stage:SetScale(1) end
  stage:SetAllPoints(parent)
 end
	C.host=f;U.repaint();stage:Show()
end
-- One set of native WoW regions per pooled button.
function U.accent(b,on,over)
	if not b.duFace then return end
	local p=U.palette[U.swatch or C.themeName():lower()]
 if not over and b.duOn==on and b.duPaint==p then return end
 b.duPaint,b.duOn=not over and p or nil,on
 if on then
		b.duFace:SetColorTexture(p[5],p[6],p[7],over and .82 or 1)
		b.duText:SetTextColor(.04,.06,.07)
	else
		if over then b.duFace:SetColorTexture(.10,.24,.23,1) else b.duFace:SetColorTexture(p[1]+.045,p[2]+.055,p[3]+.064,1) end
		b.duText:SetTextColor(.96,.97,.98)
	end
end
function U.button(x,y,w,label,fn,anchor,h)
	local i=nb+1
	local b=buttons[i]
	if not b then
		b=A.frame("Button",nil,stage)
		if b.SetFontString then
	local tx=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
	tx:SetPoint("CENTER");b:SetFontString(tx)
	b.duText=tx
	local face=b:CreateTexture(nil,"BORDER")
	face:SetAllPoints()
	b.duFace=face
	b:SetScript("OnEnter",hover);b:SetScript("OnLeave",leave)
		end
		b:SetScript("OnClick",clicked);buttons[i]=b
	end
	nb=i
	if b.Enable then b:Enable() end
	b:SetSize(w,h or 27);b:SetPoint(anchor or "TOPLEFT",x,y)
	U.accent(b,false)
	if b.duText then b.duText:SetWidth(w-6) end
	b:SetText(label or "");b.duAction=fn;b:Show()
	return b
end
function U.label(x,y,text,font,anchor)
	local i=nl+1
	local a=labels[i]
	font=font or "GameFontHighlight"
	if not a then a=stage:CreateFontString(nil,"OVERLAY",font);labels[i]=a end
	nl=i
	if a.SetFontObject then a:SetFontObject(font);a:SetWidth(0);a:SetHeight(0);a:SetJustifyH("LEFT") end
	if a.SetJustifyV then a:SetJustifyV("MIDDLE") end
	a:SetPoint(anchor or "TOPLEFT",x,y);a:SetText(text or "");a:Show()
	return a
end
-- Reports and the second profile field are mutually exclusive.
function U.copyInput(parent,handler)
 if not copy then copy=A.frame("EditBox",nil,parent,"InputBoxTemplate") end
 copy:Hide();copy:ClearAllPoints()
 if copy.SetParent then copy:SetParent(parent) end
 if copy.SetFrameLevel and parent.GetFrameLevel then copy:SetFrameLevel(parent:GetFrameLevel()+2) end
 if parent==stage then copy:SetFrameStrata("DIALOG") end
 copy:SetScript("OnEscapePressed",handler);copy:SetScript("OnEnterPressed",handler)
 return copy
end
function U.input(x,y,w,max)
	local i=ni+1
	local e=inputs[i]
	if i==2 then e=U.copyInput(stage,U.blur) elseif not e then e=A.frame("EditBox",nil,stage,"InputBoxTemplate") end
 inputs[i]=e
	ni=i
	e:SetPoint(y>0 and "BOTTOMLEFT" or "TOPLEFT",x,y)
	e:SetSize(w,27);e:SetAutoFocus(false)
	if e.SetMaxLetters then e:SetMaxLetters(max or 64) end
	e:Show();return e
end
local palette={
 modern={.043,.059,.071,.99,.345,.949,.812,"|cff58f2cf","Modern"},
 heritage={.11,.061,.035,.99,1,.72,.28,"|cffffb847","Heritage"},
 minimal={.02,.02,.025,.83,.86,.87,.89,"|cffdddddf","Minimal"}
}

U.palette=palette
function U.repaint()
	if not bg then return end

	local p=palette[U.swatch or C.themeName():lower()]
	edge:SetColorTexture(p[5],p[6],p[7],1)
 bg:SetColorTexture(p[1],p[2],p[3],p[4])

end
function U.escape(name)
	if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,name) end
end
local attempts={}
function U.dialog(id,w,h)
 local n=(attempts[id] or 0)+1
 if n>3 then error("reload required") end
 attempts[id]=n
 if n>1 or id=="DunningGamePanel" then id=id..n end
	local f=A.frame("Frame",id,UIParent)
	f:Hide();f:SetSize(w,h);f:SetPoint("CENTER")
	f:SetFrameStrata("DIALOG");f:EnableMouse(true);U.escape(id)
	return f
end
function U.fit(f,w,h)
	local p=UIParent
	if f.SetScale and p.GetWidth and p.GetHeight then f:SetScale(math.min(1,p:GetWidth()/w,p:GetHeight()/h)) end
end
function U.leaveEditors()
 C.close();C.closeDashboard();C.closeExport();C.cancelStudio()
end
function U.blur(self) self:ClearFocus() end

local function drag(b,p,place)
 if A.combat() or p.lock then b:SetScript("OnUpdate",nil);return end
 local x,y=GetCursorPosition()
 local u,v=Minimap:GetCenter()
 local s=Minimap:GetEffectiveScale()
 if not u or not v or not s or s<=0 then return end
 x,y=x/s-u,y/s-v
 if x*x+y*y<4 then return end
 local angle=math.atan2 and math.atan2(y,x) or math.atan(y/(x==0 and .001 or x))+(x<0 and math.pi or 0)
 if angle~=p.angle then p.angle=angle;place() end
end
function U.dragIcon(b,p,place)
 if not pcall(drag,b,p,place) then b:SetScript("OnUpdate",nil);C.note("ERROR") end
end
function U.changeLoad(arg)
 local enabled=C.autoEnabled()
	if arg=="status" then print("DunningUI",C.autoStatus());return end
	if C.api.combat() then print(C.t("전투 종료 후 변경하세요.|Change after combat."));return end
	if arg=="" then enabled=not enabled
	elseif arg=="on" or arg=="off" then enabled=arg=="on"
	else print("/dmin optimize [on|off|status]");return end
	C.resetLoad(enabled)
	if not enabled then C.game.stop() end
	local p=DunningMinimalT1Prefs
	if type(p)=="table" and p.version==1 then p.optimize=enabled end
	if C.loadButton then C.loadButton() end
	print("DunningUI",C.autoStatus())
end
function U.sample(id)
 U.swatch=id;U.repaint()
 for i=1,nb do U.accent(buttons[i],buttons[i].duOn) end
end
function C.setTheme(id)
 local theme=C.themeName():lower()
 if id=="classic" then id="heritage" end
	if A.combat() then return end
	id=id or (theme=="modern" and "heritage" or theme=="heritage" and "minimal" or "modern")
	if not C.chooseTheme(id) then return end
	U.sample(U.swatch)
	pcall(C.hudView,true)
	if C.menuTheme then C.menuTheme() end
end

function U.poolStats() return string.format("pool buttons=%d labels=%d inputs=%d",#buttons,#labels,#inputs) end

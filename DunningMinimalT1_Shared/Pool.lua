local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
-- One movable content layer. Only our non-protected dialogs borrow these widgets.
local stage,bg
local copy
local buttons,labels,inputs={},{},{}
local nb,nl,ni=0,0,0
local function clicked(b,...)
	if not A.combat() and b.duAction and not pcall(b.duAction,b,...) then
		print("DunningUI: /dmin check")
	end
end
function C.release(f)
	if not f or C.host~=f then return end
	C.host=nil
	stage:Hide()
	if C.releaseRows then C.releaseRows(f) end
	for i=1,nb do
		local b=buttons[i]
		if b.duDual then b:RegisterForClicks("LeftButtonUp");b.duDual=nil end
		b.duKey=nil;b.duAction=nil;b:Hide();b:ClearAllPoints()
		if b.duTip then b:SetScript("OnEnter",nil);b:SetScript("OnLeave",nil);b.duTip=nil end
		b:SetText("")
	end
	for i=1,nl do
		local l=labels[i];l:Hide();l:SetText("");l:ClearAllPoints()
	end
	for i=1,ni do
		-- Only the first input has screen-specific callbacks. Others only blur.
		local e=inputs[i];if i==1 then e:SetScript("OnTextChanged",nil);e:SetScript("OnEnterPressed",nil);e:SetScript("OnEscapePressed",nil) end
		e:ClearFocus();e:Hide();e:SetText("");e:ClearAllPoints()
	end
	nb,nl,ni=0,0,0
end
function C.mount(f,parent,width)
	if C.host then
		local old=C.host
		if old~=f and old:IsShown() then old:Hide() end
		C.release(old)
	end
	parent=parent or f
	if not stage then
		stage=A.frame("Frame",nil,parent);stage:Hide()
		bg=stage:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints()

		C.repaint()
	end
	stage:ClearAllPoints()
	if stage.SetParent then stage:SetParent(parent) end
	if stage.SetFrameLevel and parent.GetFrameLevel then stage:SetFrameLevel(parent:GetFrameLevel()+1) end
	stage:SetAllPoints(parent)
	C.host=f;stage:Show()
end
-- One set of native WoW regions per pooled button.
function C.accent(b,on)
	if not b.duFace then return end
	if on then
		local p=C.palette[C.themeName():lower()]
		b.duFace:SetColorTexture(p[5],p[6],p[7],1)
		b.duText:SetTextColor(.04,.06,.07)
	else
		b.duFace:SetColorTexture(.082,.110,.129,1)
		b.duText:SetTextColor(.96,.97,.98)
	end
end
function C.button(x,y,w,label,fn,anchor,h)
	local i=nb+1
	local b=buttons[i]
	if not b then
		b=A.frame("Button",nil,stage)
		if b.SetFontString then
	local tx=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
	tx:SetPoint("CENTER");b:SetFontString(tx)
	b.duText=tx
	local edge=b:CreateTexture(nil,"BACKGROUND")
	edge:SetAllPoints();edge:SetColorTexture(.31,.37,.42,1)
	local face=b:CreateTexture(nil,"BORDER")
	face:SetPoint("TOPLEFT",1,-1);face:SetPoint("BOTTOMRIGHT",-1,1)
	b.duFace=face
	local hover=b:CreateTexture(nil,"HIGHLIGHT")
	hover:SetAllPoints();hover:SetColorTexture(.345,.949,.812,.16)
		end
		b:SetScript("OnClick",clicked);buttons[i]=b
	end
	nb=i
	if b.Enable then b:Enable() end
	b:SetSize(w,h or 27);b:SetPoint(anchor or "TOPLEFT",x,y)
	C.accent(b,false)
	if b.duText then b.duText:SetWidth(w-6) end
	b:SetText(label or "");b.duAction=fn;b:Show()
	return b
end
function C.label(x,y,text,font,anchor)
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
function C.copyInput(parent,handler)
 if not copy then copy=A.frame("EditBox",nil,parent,"InputBoxTemplate") end
 copy:Hide();copy:ClearAllPoints()
 if copy.SetParent then copy:SetParent(parent) end
 if copy.SetFrameLevel and parent.GetFrameLevel then copy:SetFrameLevel(parent:GetFrameLevel()+2) end
 if parent==stage then copy:SetFrameStrata("DIALOG") end
 copy:SetScript("OnEscapePressed",handler);copy:SetScript("OnEnterPressed",handler)
 return copy
end
function C.input(x,y,w,max)
	local i=ni+1
	local e=inputs[i]
	if i==2 then e=C.copyInput(stage,C.blur) elseif not e then e=A.frame("EditBox",nil,stage,"InputBoxTemplate") end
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

C.palette=palette
function C.repaint()
	if not bg then return end
	local p=palette[C.themeName():lower()]
	bg:SetColorTexture(p[1],p[2],p[3],p[4])

end
function C.dialog(id,w,h)
	local f=A.frame("Frame",id,UIParent)
	f:Hide();f:SetSize(w,h);f:SetPoint("CENTER")
	f:SetFrameStrata("DIALOG");f:EnableMouse(true);A.escape(id)
	return f
end
function C.fit(f,w,h)
	local p=UIParent
	if f.SetScale and p.GetWidth and p.GetHeight then f:SetScale(math.min(1,p:GetWidth()/w,p:GetHeight()/h)) end
end
function C.blur(self) self:ClearFocus() end

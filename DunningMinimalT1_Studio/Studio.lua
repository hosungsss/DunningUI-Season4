local C=DunningMinimalT133Bridge
if not C then return end
local A,t=C.api,C.t
local targets=C.layout[11]
local names={"HUD",t("미니맵|Minimap"),t("세계 지도|World map")}
local undo,redo={},{}
local panel,grid,handle,readout,sample,snapButton
local draft,index,key,drag
local snap=true
local spacing,spacingButton=8
local lockButton,details,compareButton
local buttons={}
local locked,comparing,baseline={}
local starts=0
local links,finite,limit,dim,resolution,copy,profiles,current,bounds,apply=unpack(C.layout)
local function endDrag()
	drag=nil
	if handle then pcall(handle.SetScript,handle,"OnUpdate",nil) end
end
function C.cancelStudio()
	if not draft then return end
	C.previewLayout=nil;draft=nil;undo={};redo={};baseline=nil;comparing=false;locked={}
	endDrag()
	if panel then pcall(panel.Hide,panel) end
	if not A.combat() then pcall(apply,current()) end
end
-- Reuse the oldest private snapshot once the edit window is full.
local function branch()
	local slot=#undo>=20 and table.remove(undo,1) or {}
	for _,name in ipairs(targets) do
		local v=draft[name]
		if v then
			local dst=slot[name] or {}
			dst.x,dst.y,dst.size,dst.alpha=v.x,v.y,v.size,v.alpha
			slot[name]=dst
		else slot[name]=nil end
	end
	undo[#undo+1]=slot
	if #redo>0 then redo={} end
end
local defaultPreview={y=0,size=100,alpha=100}
local function selected()
	local v=draft[targets[index]]
	if v then return {x=v.x,y=v.y,size=v.size,alpha=v.alpha} end
	return {x=index==1 and (C.state().right and 1 or 0) or .5,y=0,size=100,alpha=100}
end
local function viewSize()
	if index==1 then return dim(UIParent) end
	local link=links[targets[index]]
	if link then return dim(link.parent) end
	if index==2 then return 180,180 end
	return 800,540
end
local hx,hy,shownIndex,shownAlpha,shownSize,lastUndo,lastRedo
local lastX,lastY,lastSize,lastAlpha
local function preview(changed)
	local name=targets[index]
	local src=comparing and baseline or draft
	local v=src[name]
	if not v then
		defaultPreview.x=index==1 and (C.state().right and 1 or 0) or .5
		v=defaultPreview
	end
	local w,h=viewSize()
	local x,y=bounds(name,w,h,v)
	local pw,ph=dim(UIParent)
	local px,py=limit(x/w*pw,85,pw-85),limit(y/h*ph,22,ph-22)
	if hx~=px or hy~=py then
		handle:ClearAllPoints();handle:SetPoint("CENTER",panel,"BOTTOMLEFT",px,py)
		hx,hy=px,py
	end
	if sample.SetAlpha and shownAlpha~=v.alpha then sample:SetAlpha(v.alpha/100);shownAlpha=v.alpha end
	if sample.SetScale and shownSize~=v.size then sample:SetScale(v.size/100);shownSize=v.size end
	if shownIndex~=index then shownIndex=index;sample:SetText(names[index].."   "..(index==1 and "90 FPS" or "42.5, 63.1")) end
	if not changed or x~=lastX or y~=lastY or lastSize~=v.size or lastAlpha~=v.alpha then
	lastX,lastY,lastSize,lastAlpha=x,y,v.size,v.alpha
	readout:SetText(string.format("%s   X %.0f   Y %.0f    |    %.0f%%    /    %.0f%%",names[index],x,y,v.size,v.alpha))
	end
	if not changed then
	spacingButton:SetText(t("간격 |Step ")..spacing)
	snapButton:SetText(snap and t("정렬 ON|Snap ON") or t("정렬 OFF|Snap OFF"))
	for i,b in ipairs(buttons) do b:SetText(names[i]);C.accent(b,i==index) end
	C.accent(snapButton,snap);C.accent(lockButton,locked[index]);C.accent(compareButton,comparing)
	lockButton:SetText(locked[index] and t("잠금 해제|Unlock") or t("잠금|Lock"))
	compareButton:SetText(comparing and t("편집 복귀|Edit") or t("원본 보기|Compare"))
	end
	if #undo~=lastUndo or #redo~=lastRedo then
	lastUndo,lastRedo=#undo,#redo
	details:SetText(key.."   /   "..#undo.." · "..#redo.."   /   "..t("방향키  Shift ×10  휠|Arrows  Shift ×10  Wheel"))
	end
	C.previewLayout=src;apply(src,changed and name)
end
local function change(v)
	local old=draft[targets[index]]
	if old==v or (old and v and old.x==v.x and old.y==v.y and old.alpha==v.alpha and old.size==v.size) then return end
	branch()
	draft[targets[index]]=v
	preview(true)
end
local function align(a,b)
	if math.abs(a-.5)*b<=spacing then return .5 end
	return math.floor(a*b/spacing+.5)*spacing/b
end
local function update(x,y,dx,dy)
	local name=targets[index]
	local v=draft[name] or selected()
	local w,h=viewSize()
	if x then
		if snap then
			x,y=align(x,w),align(y,h)
		end
		v.x,v.y=limit(x,0,1),limit(y,0,1)
	else
		local a,b=bounds(name,w,h,v)
		v.x,v.y=limit((a+dx)/w,0,1),limit((b+dy)/h,0,1)
	end
	draft[name]=v
end
-- Older 2.4 layouts are retained until explicitly archived by the user.
local function track(id)
	local d=DunningMinimalT1Layouts
	if type(d.pins)~="table" then d.pins={} end
	local recent=type(d.recent)=="table" and d.recent or {}
	local keep={}
	if not d.pins[id] then keep[1]=id end
	for _,k in ipairs(recent) do
		if type(k)=="string" and k~=id and d.views[k] and not d.pins[k] then
			if #keep<10 then keep[#keep+1]=k else d.views[k]=nil end
		end
	end
	d.recent=keep
end
function C.layoutManage(action)
	local views=profiles()
	local id=resolution()
	if draft or A.combat() or not views then print("/dmin studio");return end
	local d=DunningMinimalT1Layouts
	if action=="recover" and type(d.archive)=="table" then
		for k,v in pairs(d.archive) do if not views[k] then views[k]=copy(v) end end
		d.archive=nil
	elseif not views[id] then print("/dmin studio");return
	elseif action=="pin" or action=="unpin" then
		if type(d.pins)~="table" then d.pins={} end
		d.pins[id]=action=="pin" or nil
		track(id)
	elseif action=="prune" and not d.archive then
		track(id)
		local keep,archive={},{}
		for _,k in ipairs(d.recent) do keep[k]=true end
		for k,v in pairs(views) do
			if not keep[k] and not d.pins[k] then archive[k]=v;views[k]=nil end
		end
		if next(archive) then d.archive=archive end
	else print("/dmin layout pin / unpin / prune / recover");return end
	print("Studio 4.0",id,action)
end
local function save()
	if not draft or A.combat() or key~=resolution() then C.cancelStudio();return end
	local ok=pcall(apply,draft)
	if not ok then C.note("LAYOUT");C.cancelStudio();return end
	if DunningMinimalT1Layouts~=nil and not profiles() then print("DunningUI: unsupported layout data");return end
	if not DunningMinimalT1Layouts then DunningMinimalT1Layouts={version=1,views={}} end
	local views=profiles()
	local saved=views[key]
	if type(saved)=="table" then
		local same=true
		for _,name in ipairs(targets) do
			local a,b=saved[name],draft[name]
			if a~=b and (type(a)~="table" or not b or a.x~=b.x or a.y~=b.y or a.size~=b.size or a.alpha~=b.alpha) then same=false;break end
		end
		if same then track(key);C.cancelStudio();return end
	end
	DunningMinimalT1Layouts.previous={key=key,value=copy(saved)}
	views[key]=copy(draft);track(key)
	C.cancelStudio()
end
function C.edit(action)
	if not draft or A.combat() then return end
	endDrag()
	if action=="dock" then
		panel.low=not panel.low
		panel.bar:ClearAllPoints();panel.bar:SetPoint(panel.low and "BOTTOM" or "TOP",0,panel.low and 10 or -10)
		return
	end
	if action=="apply" then if not comparing then save() end;return end
	if action=="cancel" then C.cancelStudio();return end
	if action=="compare" then comparing=not comparing;preview();return end
	if comparing then return end
	if action=="lock" then locked[index]=not locked[index] or nil;preview();return end
	if type(action)=="number" then if targets[action] then index=action;preview() end;return end
	if locked[index] and action~="grid" and action~="snap" then return end
	if next(locked) and (action=="previous" or action=="undo" or action=="redo") then
		print(t("먼저 모든 잠금을 해제하세요|Unlock all targets first"));return
	end
	if action=="spacing" then spacing=spacing==16 and 1 or spacing*2;preview();return end
	if action=="spread" then
		if next(locked) then return end
		branch()
		for i,name in ipairs(targets) do
			local v=draft[name] or {size=100,alpha=100}
			v.x=i*.25;v.y=.5;draft[name]=v
		end
		preview();return
	end
	if action=="fit" then
		local v=selected()
		local w,h=viewSize()
		v.x=limit(v.x,.10,.90);v.y=limit(v.y,.08,.92)
		v.size=limit(math.floor(w/(index==1 and 2.68 or .96)),75,v.size)
		change(v);return
	end
	if action=="reset" then change(nil);return end
	if action=="previous" then
		local old=profiles() and DunningMinimalT1Layouts.previous
		if type(old)=="table" and old.key==key then branch();draft=copy(old.value);preview() end
		return
	end
	if action=="undo" or action=="redo" then
		local src,dst=undo,redo
		if action=="redo" then src,dst=redo,undo end
		if #src>0 then dst[#dst+1]=draft;draft=table.remove(src) end
	elseif action=="grid" then grid:SetShown(not grid:IsShown());if panel.xGuide then panel.xGuide:SetShown(grid:IsShown());panel.yGuide:SetShown(grid:IsShown()) end
	elseif action=="snap" then snap=not snap
	elseif action=="center" or action=="lower" then
		local v=selected()
		v.x=.5;v.y=action=="center" and .5 or .12;change(v);return
	else
		local d=action:sub(-1)=="+" and 1 or -1
		local k=action=="s+" or action=="s-"
		if k or action=="a+" or action=="a-" then
			local name=targets[index]
			local v=draft[name] or selected()
			local field=k and "size" or "alpha"
			local nextValue=limit(v[field]+5*d,k and 75 or 30,k and 150 or 100)
			if nextValue~=v[field] then
				branch();v[field]=nextValue;draft[name]=v;preview(true)
			end
			return
		end
		local ok,shift=A.call("shift")
		if ok and not A.restricted(shift) and shift==true then d=d*10 end
		branch()
		if action=="mirror" then local v=selected();v.x=1-v.x;draft[targets[index]]=v
		else update(nil,nil,action:sub(1,1)=="x" and d or 0,action:sub(1,1)=="y" and d or 0) end
		preview(true);return
	end
	preview()
end
function C.inputPosition(msg)
	local x,y=msg:match("^pos%s+(%d+)%s+(%d+)$")
	local w,h=viewSize()
	if not draft or comparing or locked[index] or not x or tonumber(x)>w or tonumber(y)>h then
		print("/dmin studio   /dmin pos X Y")
		return
	end
	endDrag()
	local v=selected()
	v.x,v.y=tonumber(x)/w,tonumber(y)/h
	change(v)
end
local function step()
	if not draft or not drag or A.combat() then endDrag();return end
	local ok,x,y=A.call("cursor")
	if ok and finite(x) and finite(y) then
		if x==drag.lastX and y==drag.lastY then return end
		drag.lastX=x;drag.lastY=y
		update(drag.x+(x-drag.mx)/drag.w,drag.y+(y-drag.my)/drag.h)
		preview(true)
	end
end
local function startDrag()
	if comparing or locked[index] then return end
	if not draft or A.combat() then return end
	local ok,x,y=A.call("cursor")
	local sc=UIParent:GetEffectiveScale()
	if not ok or not finite(x) or not finite(y) or not finite(sc) or sc<=0 then return end
	local w,h=dim(UIParent)
	local v=draft[targets[index]] or selected()
	local vw,vh=viewSize()
	local left,bottom=bounds(targets[index],vw,vh,v)
	branch()
	drag={x=left/vw,y=bottom/vh,mx=x,my=y,w=w*sc,h=h*sc}
	handle:SetScript("OnUpdate",function() if not pcall(step) then C.cancelStudio() end end)
end
local function build()
	local f=panel
	if not f then
	if starts>=3 then error("studio reload required") end
	starts=starts+1
	local id=starts==1 and "DunningStudio2" or "DunningStudio2_"..starts
	f=A.frame("Frame",id,UIParent)
	f:Hide();f:SetAllPoints(UIParent);f:SetFrameStrata("DIALOG")
	f:EnableMouse(true)
	grid=f:CreateTexture(nil,"ARTWORK")
	local lines=grid
	lines:SetAllPoints(f)
	if lines.SetTexture then lines:SetTexture("Interface\\AddOns\\DunningMinimalT1_Studio\\Grid.tga") end
	handle=A.frame("Button",nil,f,"UIPanelButtonTemplate");handle:SetSize(166,38)
	if handle.SetFontString then
		local xGuide=f:CreateTexture(nil,"ARTWORK")
		xGuide:SetPoint("TOP");xGuide:SetPoint("BOTTOM");xGuide:SetWidth(1)
		local yGuide=f:CreateTexture(nil,"ARTWORK")
		yGuide:SetPoint("LEFT");yGuide:SetPoint("RIGHT");yGuide:SetHeight(1)
		xGuide:SetColorTexture(.345,.949,.812,.65);yGuide:SetColorTexture(.345,.949,.812,.65)
		f.xGuide,f.yGuide=xGuide,yGuide
	end
	sample=handle:CreateFontString(nil,"OVERLAY","GameFontHighlight")
	sample:SetPoint("CENTER");handle:RegisterForDrag("LeftButton")
	handle:SetScript("OnDragStart",function() if not pcall(startDrag) then endDrag() end end)
	handle:SetScript("OnDragStop",endDrag)
	local function edit(action)
		if not pcall(C.edit,action) then C.cancelStudio() end
	end
	if handle.EnableMouseWheel then
		handle:EnableMouseWheel(true)
		handle:SetScript("OnMouseWheel",function(_,n)
			if finite(n) and n~=0 then edit(n>0 and "s+" or "s-") end
		end)
	end
	if f.EnableKeyboard and f.SetPropagateKeyboardInput then
		local keys={LEFT="x-",RIGHT="x+",UP="y+",DOWN="y-",ESCAPE="cancel"}
		f:SetPropagateKeyboardInput(true)
		f:EnableKeyboard(true)
		f:SetScript("OnKeyDown",function(self,k)
			if A.combat() or A.restricted(k) then return end
			local action=keys[k]
			if pcall(self.SetPropagateKeyboardInput,self,not action) and action then edit(action) end
		end)
	end
	local bar=A.frame("Frame",nil,f);bar:SetSize(636,303);bar:SetPoint("TOP",0,-10)
	bar:EnableMouse(true);f.bar=bar;A.escape(id);panel=f
	f:SetScript("OnHide",function(self) C.cancelStudio();C.release(self) end)
	end
	C.mount(f,f.bar,636)
	C.label(14,-12,"|TInterface\\AddOns\\DunningMinimalT1\\Icon.tga:20:20|t |cffffffffDUNNING|r|cff00eafaUI|r  /  |cff58f2cfSTUDIO 4.0|r","GameFontNormal")
	readout=C.label(-14,-41,"","GameFontHighlightSmall","TOPRIGHT")
	local function invoke(b,key)
		local op=b.duKey
		if key=="RightButton" then op=op=="s-" and "s+" or op=="a-" and "a+" or op end
		if not pcall(C.edit,op) then C.cancelStudio() end
	end
	local function button(x,y,w,text,action)
		local b=C.button(x,-y-(y>=37 and 32 or 0),w,text,invoke)
		b.duKey=action
		if (action=="s-" or action=="a-") and b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp","RightButtonUp");b.duDual=true end
		return b
	end
	for i,name in ipairs(names) do buttons[i]=button(12+(i-1)*106,37,103,name,i) end
	local native
	for x,y,w,op,label in ([=[
450,4,70,dock,이동|Dock
524,4,98,previous,이전 배치|Previous
330,37,96,grid,모눈|Grid
428,37,96,snap,
526,37,96,mirror,좌우 반전|Mirror
12,147,148,lock,
165,147,148,center,가운데|Center
318,147,148,lower,하단 중앙|Low center
471,147,148,compare,
12,183,148,spacing,
165,183,148,spread,균등 배치|Spread
318,183,148,fit,화면 안쪽|Fit
471,183,148,native,편집 모드|Edit Mode
12,74,74,x-,X -
88,74,74,x+,X +
164,74,74,y-,Y -
240,74,74,y+,Y +
316,74,150,s-,크기 좌− 우+|Size L- R+
468,74,150,a-,투명도 좌− 우+|Alpha L- R+
12,111,119,undo,실행 취소|Undo
134,111,119,redo,다시 실행|Redo
256,111,119,reset,초기 위치|Default
378,111,119,cancel,닫기|Cancel
500,111,119,apply,적용|Apply
]=]):gmatch("(%d+),(%d+),(%d+),([^,]+),([^\n]*)") do
		local b=button(tonumber(x),tonumber(y),tonumber(w),t(label),op)
		if op=="apply" then C.accent(b,true) elseif op=="snap" then snapButton=b elseif op=="compare" then compareButton=b
		elseif op=="lock" then lockButton=b elseif op=="spacing" then spacingButton=b
		elseif op=="native" then native=b end
	end
	native.duAction=function()
		if A.combat() then return end
		C.cancelStudio()
		if not A.restricted(EditModeManagerFrame) and EditModeManagerFrame then A.call("showPanel",EditModeManagerFrame) end
	end
	C.label(0,12,t("제작자  아즈샤라 호드 더닝|Created by Dunning (Azshara Horde)"),"GameFontHighlightSmall","BOTTOM")
	details=C.label(0,35,"","GameFontHighlightSmall","BOTTOM")
end
function C.studio()
	if draft then C.cancelStudio();return end
	local cfg=C.state()
	if cfg.stock or cfg.safe or A.combat() then print("DunningUI: stock / safe");return end
	C.close();C.closeDashboard();C.closeExport()
	if not panel or C.host~=panel then build() end
	local w,h=dim(UIParent)
	panel.bar:SetScale(math.min(1,w/660,h/420))
	key=resolution();index=1;draft=current();baseline=copy(draft)
	hx,hy,lastUndo=nil,nil,nil;panel:Show();preview()
end

C.studioReady=not not (C.studio and C.edit)

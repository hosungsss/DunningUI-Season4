local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local targets={"hud","mini","world"}

local links=A.anchors
local function finite(n)
	return not A.restricted(n) and type(n)=="number" and math.abs(n)<math.huge
end
local function limit(n,lo,hi) return math.min(hi,math.max(lo,n)) end
local function dim(parent)
	local w=parent.GetWidth and parent:GetWidth()
	local h=parent.GetHeight and parent:GetHeight()
	if finite(w) and finite(h) and w>0 and h>0 then return w,h end
	return 1280,720
end
local function resolution()
	local w,h=dim(UIParent)
	return math.floor(w+.5).."x"..math.floor(h+.5)
end
local function copy(src)
	local o={}
	for _,name in ipairs(targets) do
		local v=type(src)=="table" and src[name]
		if type(v)=="table" and finite(v.x) and finite(v.y) and finite(v.size) and finite(v.alpha) then
			o[name]={x=limit(v.x,0,1),y=limit(v.y,0,1),size=limit(v.size,75,150),alpha=limit(v.alpha,30,100)}
		end
	end
	return o
end
local function profiles()
	local d=DunningMinimalT1Layouts
	if type(d)=="table" and d.version==1 and type(d.views)=="table" then return d.views end
end
local function current()
	local views=profiles()
	return copy(views and views[resolution()])
end
local function bounds(name,w,h,v)
	local x=math.min(w*.5,(name=="hud" and 134 or 48)*v.size/100)
	local y=math.min(h*.5,16*v.size/100)
	return limit(w*v.x,x,w-x),limit(h*v.y,y,h-y)
end
local function style(o,base,v)
	if o.SetAlpha then o:SetAlpha(v and v.alpha/100 or 1) end
	if base and base[1] and finite(base[2]) and o.SetFont then
		o:SetFont(base[1],base[2]*(v and v.size or 100)/100,base[3] or "")
	end
end
local function paint(name,v)
	local l=links[name]
	if not l then return end
	local obj,parent=l.obj,l.parent
	if not C.previewLayout or not v or l.size~=v.size or l.alpha~=v.alpha then
		style(obj,l.font,v)
		l.size,l.alpha=v and v.size,v and v.alpha
	end
	if not v then l.px,l.py=nil,nil;obj:ClearAllPoints();obj:SetPoint(l.anchor,parent,l.anchor,l.x,l.y);return end
	local w,h=dim(parent)
	local x,y=bounds(name,w,h,v)
	if x==l.px and y==l.py and C.previewLayout then return end
	obj:ClearAllPoints();obj:SetPoint("CENTER",parent,"BOTTOMLEFT",x,y)
	l.px,l.py=x,y
end
local function apply(src,changed)
	if changed then paint(changed,src[changed]);return end
	local failed=false
	for _,name in ipairs(targets) do if not pcall(paint,name,src[name]) then failed=true end end
	if failed then error("layout") end
end
function C.bind(name,obj,parent,anchor,x,y)
	local old=links[name]
	local font=old and old.obj==obj and old.font or (obj.GetFont and {obj:GetFont()})
	links[name]={obj=obj,parent=parent,anchor=anchor,x=x,y=y,font=font}
	paint(name,(C.previewLayout or current())[name])
end

C.layout={links,finite,limit,dim,resolution,copy,profiles,current,bounds,apply,targets}
local function resize()
	C.cancelStudio()
	if not A.combat() then apply(current()) end
end
for _,event in ipairs({"UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","PLAYER_REGEN_ENABLED"}) do
	C.listen("Studio",event,resize)
end

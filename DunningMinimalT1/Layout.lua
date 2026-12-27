local _,C=...
local links={}
C.api.anchors=links
local function bind(name,obj,parent,anchor,x,y)
	local d=DunningMinimalT1Layouts
	if type(d)=="table" and d.version==1 and type(d.views)=="table" and next(d.views) and C.options("shared") and C.layout and C.bind~=bind then
		return C.bind(name,obj,parent,anchor,x,y)
	end
	links[name]={obj=obj,parent=parent,anchor=anchor,x=x,y=y,font=obj.GetFont and {obj:GetFont()}}
	obj:ClearAllPoints();obj:SetPoint(anchor,parent,anchor,x,y)
end

C.bind=bind

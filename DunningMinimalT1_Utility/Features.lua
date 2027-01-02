local C=DunningMinimalT133Bridge
if not C then return end
local A,groups=C.api,C.api.groups
local function finite(v)
 return not A.restricted(v) and type(v)=="number" and math.abs(v)<math.huge
end
C.windowNumber=finite

local caps,enabled,pending={},false,false
local function valid(o)
	return not A.restricted(o) and o and not (o.IsForbidden and o:IsForbidden())
end
C.regionUsable=valid
local function hide(o)
	if not enabled or A.combat() or not valid(o) or not o.GetAlpha or not o.SetAlpha then return end
	local s=caps[o]
	if not s then
		s={};caps[o]=s
		local function sync()
			if not s.busy and enabled and not A.combat() then pcall(hide,o) end
		end
		A.call("hook",o,"SetAlpha",sync)
		if o.Show then A.call("hook",o,"Show",sync) end
	end
	if s.busy then return end
	local a=o:GetAlpha()
	if not finite(a) or a<=0 then return end
	if not s.old then s.old=a end
	s.busy=true
	local ok=pcall(o.SetAlpha,o,0)
	s.busy=false
	if not ok then error("cap") end
end
local function showCaps()
	enabled=false;pending=true
	if A.combat() then return end
	pending=false
	for o,s in pairs(caps) do
		if s.old then
			local ok,usable=pcall(valid,o)
			local read,current=false,nil
   if ok and usable then read,current=pcall(o.GetAlpha,o) end
   if read and finite(current) and current>=0 and (current~=0 or pcall(o.SetAlpha,o,s.old)) then s.old=nil
			else pending=true end
		end
	end
end
local wanted=false
local function syncCaps()
	if A.combat() then return end
	if not wanted then if pending then showCaps() end;return end
	if (C.hybrid and (C.overlap("gryphon") or A.mode(nil,true)=="READ_ONLY")) or C.conflict("gryphon") then showCaps();return end
	enabled=true;pending=false
	for name in ("MainActionBar MainMenuBar MainMenuBarArtFrame"):gmatch("%S+") do
  local o=_G[name]
  if valid(o) then
   hide(o.LeftEndCap);hide(o.RightEndCap)
   o=o.EndCaps
   if valid(o) then hide(o.LeftEndCap);hide(o.RightEndCap) end
  end
 end
end
local function setCaps(cfg) wanted=cfg and ((C.hybrid and C.hybrid.caps==true) or (not C.hybrid and cfg.gryphon));if wanted then syncCaps() else showCaps() end end
C.register("Gryphons",setCaps,setCaps)
for _,e in ipairs({"ADDON_LOADED","PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","EDIT_MODE_LAYOUTS_UPDATED"}) do C.listen("Gryphons",e,syncCaps) end

local links,last=false,nil
local function setLinks(cfg)
	links=cfg and cfg.url
	if not links then last=nil end
end
C.register("Links",setLinks,setLinks)
local function chat(_,message)
	if not links or A.combat() or A.restricted(message) or type(message)~="string" or C.conflict("url") then return end
	if #message>4096 or message:find("|K",1,true) then return end
	local url=message:match("%f[%w]https?://[%w_%-%.]+[^%s|<>%c]*")
	if url and #url<=1024 then last=url:gsub("[,%.!%)%]]+$","") end
end
for _,e in ipairs({"SAY","YELL","PARTY","PARTY_LEADER","RAID","RAID_LEADER","GUILD","WHISPER","INSTANCE_CHAT","CHANNEL"}) do
	C.listen("Links","CHAT_MSG_"..e,chat)
end
function C.lastURL() return last end
function C.featureCommand(key)
	if key=="links" then
		if last and links and not C.conflict("url") and C.options("diagnostics") then C.tools("links") else print(C.t("복사할 주소가 없습니다.|No URL available.")) end
	elseif key=="positions" then
		if C.resetWindows then C.resetWindows() end
	else
		local count=0
		for name in pairs(groups) do
			local id=C.conflict(name)
			if id then print(name,id);count=count+1 end
		end
		if count==0 then print("DunningUI: OK") end
	end
end
local world,mini,clock,broken
local lastX,lastY,label,miniText,worldText,lastMap
local function clear()
	lastMap=nil
	if world then pcall(world.Hide,world) end
	if mini then pcall(mini.Hide,mini) end
end
local function stop()

	clear()
	if clock then
		local old=clock;clock=nil
		if not pcall(old.Cancel,old) then broken=true;C.note("CANCEL") end
	end
end
local function xy(pos) return pos:GetXY() end
local function drawMap(tick)
	if A.combat() then clear();return end
	local ok,id=A.call("map","player")
	if not ok or not finite(id) or id<0 then clear();return false end
	if tick and C.deferMap() and id==lastMap and mini and valid(Minimap) then
		local m=WorldMapFrame
		if not valid(m) or not m:IsShown() then
			if world then pcall(world.Hide,world) end
			return
		end
	end
	local found,pos=A.call("position",id,"player")
	if not found or A.restricted(pos) or (type(pos)~="table" and type(pos)~="userdata") then clear();return false end
	local read,x,y=pcall(xy,pos)
	if not read then clear();return false end
	if not finite(x) or not finite(y) or x<0 or y<0 or x>1 or y>1 then clear();return false end
	lastMap=id
	if x~=lastX or y~=lastY then
		label=string.format("%.1f, %.1f",x*100,y*100)
		lastX,lastY=x,y
	end
	if valid(Minimap) then
		if not mini then
			mini=Minimap:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
			C.bind("mini",mini,Minimap,"BOTTOM",0,13)
		end
		if miniText~=label then mini:SetText(label);miniText=label end
		mini:Show()
	elseif mini then pcall(mini.Hide,mini)
	end
	local m=WorldMapFrame
	if valid(m) and m:IsShown() and m.GetMapID then
		local current=m:GetMapID()
		if not A.restricted(current) and current==id then
			if not world then
				local holder=m.GetCanvasContainer and m:GetCanvasContainer() or m
				world=holder:CreateFontString(nil,"OVERLAY","GameFontHighlight")
				C.bind("world",world,holder,"BOTTOM",0,14)
			end
			if worldText~=label then world:SetText(label);worldText=label end
			world:Show();return true
		end
	end
	if world then pcall(world.Hide,world) end
	return mini and valid(Minimap) and true or false
end
local request,owner
local function mapApply(cfg,m)
	request,owner=cfg,m
	if not cfg then stop();return end
	m.suspended=not cfg.coords or C.conflict("coords") or nil
	if m.suspended then stop();return end
	if broken then error("clock") end
	drawMap()
	if not clock then

		clock=C.shared("Coordinates",function()
			if clock then
				local ok,valid=C.run("Coordinates",drawMap,true)
				if not ok then C.fail(m) elseif valid~=nil then C.stable(m,valid) end
			end
		end)
	end
end
C.register("Coordinates",mapApply,mapApply)
C.listen("Coordinates","PLAYER_REGEN_DISABLED",clear)
local function checkOverlap()
	if A.combat() or not request or not request.coords then return end
	if C.conflict("coords") then
		owner.suspended=true;if clock then stop() end
	elseif not clock then mapApply(request,owner) end
end
C.listen("Coordinates","ADDON_LOADED",checkOverlap)
C.listen("Coordinates","PLAYER_REGEN_ENABLED",checkOverlap)

function C.restoreCaps()
	if not wanted and pending then showCaps() end
	return not pending
end


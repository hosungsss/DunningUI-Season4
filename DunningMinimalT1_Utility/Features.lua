local C=DunningMinimalT133Bridge
if not C then return end
local A,groups=C.api,C.api.groups
local function numeric(v)
	return not A.restricted(v) and type(v)=="number" and v==v and v>=0 and v<math.huge
end
local function yes(key)
	local ok,v=A.call(key)
	return ok and not A.restricted(v) and v==true
end
local merchant,seen
local function setVendor(cfg) merchant=cfg end
C.register("Vendor",setVendor,setVendor)
C.listen("Vendor","MERCHANT_CLOSED",function() seen=false end)
C.listen("Vendor","MERCHANT_SHOW",function()
	if seen then return end
	seen=true
	if not merchant or not (merchant.sell or merchant.repair) or A.combat() or C.conflict("vendor") then return end
	local ok,shift=A.call("shift")
	if not ok or A.restricted(shift) or shift~=false then return end
	if not MerchantFrame or not MerchantFrame:IsShown() then return end
	if merchant.sell and (not A.resolve("junkOK") or yes("junkOK")) and not A.combat() then
		local sold=A.call("junk")
		if not sold then C.note("Vendor");print("DunningUI: sell unavailable") end
	end
	if merchant.repair and yes("canRepair") and not A.combat() and MerchantFrame:IsShown() then
		local read,cost,can=A.call("cost")
		local cash,balance=A.call("money")
		if read and cash and numeric(cost) and numeric(balance) and not A.restricted(can)
			and cost==math.floor(cost) and balance==math.floor(balance) and can==true and cost>0 and balance>=cost and not A.combat() then
			local done=A.call("repair",false)
			if not done then C.note("Vendor");print("DunningUI: repair unavailable") end
		end
	end
end)

local caps,enabled,pending={},false,false
local function valid(o)
	return not A.restricted(o) and o and not (o.IsForbidden and o:IsForbidden())
end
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
	if not numeric(a) or a==0 then return end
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
			if ok and usable and pcall(o.SetAlpha,o,s.old) then s.old=nil
			else pending=true end
		end
	end
end
local wanted=false
local function syncCaps()
	if A.combat() then return end
	if not wanted then if pending then showCaps() end;return end
	if C.conflict("gryphon") then showCaps();return end
	enabled=true;pending=false
	local function pair(o)
		if valid(o) then hide(o.LeftEndCap);hide(o.RightEndCap) end
	end
	for _,name in ipairs({"MainActionBar","MainMenuBar","MainMenuBarArtFrame"}) do
		local o=_G[name]
		if valid(o) then pair(o);pair(o.EndCaps) end
	end
end
local function setCaps(cfg) wanted=cfg and cfg.gryphon;if wanted then syncCaps() else showCaps() end end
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
	if not ok or not numeric(id) then clear();return false end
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
	if not numeric(x) or not numeric(y) or x>1 or y>1 then clear();return false end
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


